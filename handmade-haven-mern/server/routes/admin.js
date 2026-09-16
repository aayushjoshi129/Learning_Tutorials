const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const Admin = require('../models/Admin');
const Product = require('../models/Product');
const Order = require('../models/Order');
const { requireAdmin } = require('../middleware/auth');

const router = express.Router();

router.post('/login', async (req, res, next) => {
  try {
    const { email, password } = req.body;
    const admin = await Admin.findOne({ email: String(email || '').toLowerCase() });
    if (!admin || !(await bcrypt.compare(password || '', admin.passwordHash))) return res.status(401).json({ message: 'Invalid email or password.' });
    const token = jwt.sign({ id: admin._id.toString(), role: 'admin', email: admin.email }, process.env.JWT_SECRET, { expiresIn: '8h' });
    res.json({ token, admin: { email: admin.email, name: admin.name } });
  } catch (e) { next(e); }
});

router.get('/stats', requireAdmin, async (req, res, next) => {
  try {
    const [products, activeProducts, lowStock, orders, revenue] = await Promise.all([
      Product.countDocuments(), Product.countDocuments({ isActive: true }), Product.countDocuments({ isActive: true, $expr: { $lte: ['$quantityAvailable', '$reorderLevel'] } }),
      Order.countDocuments(), Order.aggregate([{ $match: { paymentStatus: 'paid' } }, { $group: { _id: null, total: { $sum: '$totalAmount' } } }])
    ]);
    res.json({ products, activeProducts, lowStock, orders, revenue: revenue[0]?.total || 0 });
  } catch (e) { next(e); }
});

router.get('/orders', requireAdmin, async (req, res, next) => {
  try { res.json(await Order.find().sort({ createdAt: -1 }).lean()); } catch (e) { next(e); }
});

router.patch('/orders/:id/status', requireAdmin, async (req, res, next) => {
  try {
    const allowed = ['pending_payment', 'confirmed', 'packed', 'shipped', 'delivered', 'cancelled'];
    if (!allowed.includes(req.body.orderStatus)) return res.status(400).json({ message: 'Invalid order status.' });
    const order = await Order.findByIdAndUpdate(req.params.id, { orderStatus: req.body.orderStatus }, { new: true });
    if (!order) return res.status(404).json({ message: 'Order not found.' });
    res.json(order);
  } catch (e) { next(e); }
});

module.exports = router;
