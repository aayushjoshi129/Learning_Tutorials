require('dotenv').config();
const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');
const connectDB = require('../db');
const Product = require('../models/Product');
const Admin = require('../models/Admin');

const products = [
  ['Pink Beaded Heart Keychain', 'Handmade beaded heart keychain, perfect for bags and gifts.', 'HH-KC-001', 229, 'Keychains', '/img/products/pink-beaded-heart-keychain.jpg', 25, 5],
  ['Mini Handmade Flower Pots', 'Cute handmade flower pots for desks, shelves and gifting.', 'HH-FL-001', 499, 'Flowers & Decor', '/img/products/handmade-flower-pots.jpg', 15, 3],
  ['Rainbow Cloud Keychain', 'Colorful handmade rainbow and cloud charm keychain.', 'HH-KC-002', 199, 'Keychains', '/img/products/rainbow-cloud-keychain.jpg', 25, 5],
  ['Handmade Red Tulip Pot', 'Handcrafted red tulip arrangement in a decorative pot.', 'HH-FL-002', 699, 'Flowers & Decor', '/img/products/tulip-pot.jpg', 10, 2],
  ['Pink Bow Keychain', 'Soft pink bow-inspired handmade keychain.', 'HH-KC-003', 179, 'Keychains', '/img/products/pink-bow-keychain.jpg', 25, 5],
  ['Blue Heart Pearl Keychain', 'Blue heart charm with pearl-style handmade detailing.', 'HH-KC-004', 229, 'Keychains', '/img/products/blue-heart-pearl-keychain.jpg', 25, 5],
  ['Blue & Lime Handmade Charm', 'Playful blue and lime handmade charm for bags and keys.', 'HH-KC-005', 219, 'Keychains', '/img/products/blue-lime-flower-keychain.jpg', 25, 5]
];

(async () => {
  await connectDB();
  const email = (process.env.ADMIN_EMAIL || 'admin@handmadehaven.local').toLowerCase();
  const password = process.env.ADMIN_PASSWORD || 'ChangeMe123!';
  const passwordHash = await bcrypt.hash(password, 12);
  await Admin.findOneAndUpdate({ email }, { email, passwordHash, name: 'Handmade Haven Admin' }, { upsert: true, new: true, setDefaultsOnInsert: true });
  for (const p of products) {
    const [name, description, sku, price, category, imageUrl, quantityAvailable, reorderLevel] = p;
    await Product.findOneAndUpdate({ sku }, { name, description, sku, price, category, imageUrl, quantityAvailable, reorderLevel, isActive: true }, { upsert: true, new: true, setDefaultsOnInsert: true });
  }
  console.log(`Seeded ${products.length} products and admin ${email}`);
  await mongoose.disconnect();
})().catch(err => { console.error(err); process.exit(1); });
