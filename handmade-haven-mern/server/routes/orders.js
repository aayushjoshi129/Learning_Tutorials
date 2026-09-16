const express = require('express');
const crypto = require('crypto');
const mongoose = require('mongoose');
const Product = require('../models/Product');
const Order = require('../models/Order');
const Razorpay = require('razorpay');

const router = express.Router();
const razorpay = process.env.RAZORPAY_KEY_ID && process.env.RAZORPAY_KEY_SECRET ? new Razorpay({ key_id: process.env.RAZORPAY_KEY_ID, key_secret: process.env.RAZORPAY_KEY_SECRET }) : null;

function orderNumber() { return `HH-${Date.now()}-${Math.floor(1000 + Math.random() * 9000)}`; }

async function createPendingOrder(payload) {
  const session = await mongoose.startSession();
  session.startTransaction();
  try {
    const ids = payload.items.map(x => x.productId);
    const products = await Product.find({ _id: { $in: ids }, isActive: true }).session(session);
    const map = new Map(products.map(p => [p._id.toString(), p]));
    let subtotal = 0;
    const items = [];
    for (const requested of payload.items) {
      const p = map.get(String(requested.productId));
      const qty = Number(requested.quantity);
      if (!p || !Number.isInteger(qty) || qty < 1) throw Object.assign(new Error('Invalid product or quantity.'), { status: 400 });
      if (p.quantityAvailable < qty) throw Object.assign(new Error(`${p.name} has only ${p.quantityAvailable} item(s) available.`), { status: 409 });
      p.quantityAvailable -= qty;
      await p.save({ session });
      const lineTotal = p.price * qty;
      subtotal += lineTotal;
      items.push({ productId: p._id, name: p.name, sku: p.sku, imageUrl: p.imageUrl, quantity: qty, unitPrice: p.price, lineTotal });
    }
    const shippingFee = subtotal >= 999 ? 0 : 79;
    const totalAmount = subtotal + shippingFee;
    const order = await Order.create([{
      orderNumber: orderNumber(), customer: payload.customer, items, subtotal, shippingFee, totalAmount,
      paymentMethod: payload.paymentMethod, paymentStatus: 'pending', orderStatus: payload.paymentMethod === 'COD' ? 'confirmed' : 'pending_payment'
    }], { session });
    await session.commitTransaction();
    return order[0];
  } catch (e) { await session.abortTransaction(); throw e; } finally { session.endSession(); }
}

router.post('/', async (req, res, next) => {
  try {
    const { customer, items, paymentMethod } = req.body;
    if (!customer?.name || !customer?.email || !customer?.phone || !customer?.address || !Array.isArray(items) || !items.length) return res.status(400).json({ message: 'Customer details and cart items are required.' });
    if (!['COD', 'RAZORPAY'].includes(paymentMethod)) return res.status(400).json({ message: 'Choose a valid payment method.' });
    if (paymentMethod === 'RAZORPAY' && !razorpay) return res.status(503).json({ message: 'Razorpay is not configured. Use COD or add Razorpay test keys to .env.' });
    const order = await createPendingOrder({ customer, items, paymentMethod });
    if (paymentMethod === 'COD') {
      order.paymentStatus = 'pending';
      order.transaction = { provider: 'COD', type: 'COD', amount: order.totalAmount, status: 'pending' };
      await order.save();
      return res.status(201).json({ order });
    }
    const rpOrder = await razorpay.orders.create({ amount: Math.round(order.totalAmount * 100), currency: 'INR', receipt: order.orderNumber, notes: { orderId: order._id.toString() } });
    order.razorpayOrderId = rpOrder.id;
    order.transaction = { provider: 'Razorpay', type: 'ORDER', providerTransactionId: rpOrder.id, amount: order.totalAmount, status: 'created' };
    await order.save();
    res.status(201).json({ order, razorpay: { orderId: rpOrder.id, amount: rpOrder.amount, currency: rpOrder.currency, keyId: process.env.RAZORPAY_KEY_ID } });
  } catch (e) { e.status && res.status(e.status); next(e); }
});

router.post('/verify-payment', async (req, res, next) => {
  try {
    const { orderId, razorpay_order_id, razorpay_payment_id, razorpay_signature } = req.body;
    const order = await Order.findById(orderId);
    if (!order) return res.status(404).json({ message: 'Order not found.' });
    const expected = crypto.createHmac('sha256', process.env.RAZORPAY_KEY_SECRET).update(`${razorpay_order_id}|${razorpay_payment_id}`).digest('hex');
    if (expected !== razorpay_signature || order.razorpayOrderId !== razorpay_order_id) return res.status(400).json({ message: 'Payment signature verification failed.' });
    order.razorpayPaymentId = razorpay_payment_id; order.razorpaySignature = razorpay_signature; order.paymentStatus = 'paid'; order.orderStatus = 'confirmed';
    order.transaction = { provider: 'Razorpay', type: 'PAYMENT', providerTransactionId: razorpay_payment_id, amount: order.totalAmount, status: 'paid' };
    await order.save();
    res.json({ success: true, order });
  } catch (e) { next(e); }
});

router.post('/cancel-payment', async (req, res, next) => {
  try {
    const order = await Order.findById(req.body.orderId);
    if (!order || order.paymentStatus === 'paid' || order.orderStatus === 'cancelled') return res.json({ success: true });
    for (const item of order.items) await Product.findByIdAndUpdate(item.productId, { $inc: { quantityAvailable: item.quantity } });
    order.paymentStatus = 'failed'; order.orderStatus = 'cancelled';
    if (order.transaction) order.transaction.status = 'failed';
    await order.save(); res.json({ success: true });
  } catch (e) { next(e); }
});

module.exports = router;
