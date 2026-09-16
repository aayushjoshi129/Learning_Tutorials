require('dotenv').config();
const express = require('express');
const path = require('path');
const fs = require('fs');
const connectDB = require('./db');
const products = require('./routes/products');
const admin = require('./routes/admin');
const orders = require('./routes/orders');

const app = express();
const PORT = Number(process.env.PORT || 8080);
app.use(express.json({ limit: '2mb' }));
app.use(express.urlencoded({ extended: true }));
app.use('/uploads', express.static(path.join(process.cwd(), 'server', 'uploads')));
app.use('/img', express.static(path.join(process.cwd(), 'client', 'public', 'img')));
app.use('/api/products', products);
app.use('/api/admin', admin);
app.use('/api/orders', orders);
app.get('/health', async (req, res) => res.json({ ok: true, database: 'mongodb', connected: true }));

const distPath = path.join(process.cwd(), 'client', 'dist');
if (fs.existsSync(distPath)) {
  app.use(express.static(distPath));
  app.get('/{*splat}', (req, res, next) => {
    if (req.path.startsWith('/api/')) return next();
    res.sendFile(path.join(distPath, 'index.html'));
  });
}

app.use((err, req, res, next) => {
  console.error(err);
  if (err.code === 11000) return res.status(409).json({ message: `Duplicate value: ${Object.keys(err.keyPattern || {}).join(', ')}` });
  res.status(err.status || 500).json({ message: err.message || 'Unexpected server error.' });
});

connectDB().then(() => app.listen(PORT, () => console.log(`Handmade Haven server: http://localhost:${PORT}`))).catch(err => { console.error('MongoDB connection failed:', err.message); process.exit(1); });
