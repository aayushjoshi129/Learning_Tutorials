const mongoose = require('mongoose');

const orderItemSchema = new mongoose.Schema({
  productId: { type: mongoose.Schema.Types.ObjectId, ref: 'Product', required: true },
  name: String,
  sku: String,
  imageUrl: String,
  quantity: { type: Number, required: true, min: 1 },
  unitPrice: { type: Number, required: true, min: 0 },
  lineTotal: { type: Number, required: true, min: 0 }
}, { _id: false });

const orderSchema = new mongoose.Schema({
  orderNumber: { type: String, required: true, unique: true },
  customer: {
    name: { type: String, required: true },
    email: { type: String, required: true },
    phone: { type: String, required: true },
    address: { type: String, required: true },
    city: String,
    state: String,
    pincode: String
  },
  items: { type: [orderItemSchema], required: true },
  subtotal: Number,
  shippingFee: { type: Number, default: 0 },
  totalAmount: Number,
  paymentMethod: { type: String, enum: ['COD', 'RAZORPAY'], required: true },
  paymentStatus: { type: String, enum: ['pending', 'paid', 'failed', 'refunded'], default: 'pending' },
  orderStatus: { type: String, enum: ['pending_payment', 'confirmed', 'packed', 'shipped', 'delivered', 'cancelled'], default: 'pending_payment' },
  razorpayOrderId: String,
  razorpayPaymentId: String,
  razorpaySignature: String,
  transaction: {
    provider: String,
    type: String,
    providerTransactionId: String,
    amount: Number,
    status: String,
    metadata: mongoose.Schema.Types.Mixed
  }
}, { timestamps: true });

module.exports = mongoose.model('Order', orderSchema);
