const express = require('express');
const multer = require('multer');
const path = require('path');
const fs = require('fs');
const Product = require('../models/Product');
const { requireAdmin } = require('../middleware/auth');

const router = express.Router();
const uploadDir = path.join(process.cwd(), 'server', 'uploads');
fs.mkdirSync(uploadDir, { recursive: true });
const storage = multer.diskStorage({
  destination: uploadDir,
  filename: (req, file, cb) => {
    const safe = file.originalname.toLowerCase().replace(/[^a-z0-9.]+/g, '-');
    cb(null, `${Date.now()}-${safe}`);
  }
});
const upload = multer({ storage, limits: { fileSize: 5 * 1024 * 1024 }, fileFilter: (req, file, cb) => {
  cb(null, /^image\/(jpeg|png|webp|gif)$/.test(file.mimetype));
} });

router.get('/', async (req, res, next) => {
  try {
    const filter = req.query.admin === 'true' ? {} : { isActive: true };
    const products = await Product.find(filter).sort({ createdAt: -1 }).lean();
    res.json(products);
  } catch (e) { next(e); }
});

router.post('/', requireAdmin, upload.single('image'), async (req, res, next) => {
  try {
    const { name, description, sku, price, costPrice, quantityAvailable, reorderLevel, category, imageUrl } = req.body;
    if (!name || price === undefined || price === '') return res.status(400).json({ message: 'Product name and price are required.' });
    const image = req.file ? `/uploads/${req.file.filename}` : (imageUrl || '');
    const product = await Product.create({ name, description, sku, price: Number(price), costPrice: Number(costPrice || 0), quantityAvailable: Number(quantityAvailable || 0), reorderLevel: Number(reorderLevel || 0), category: category || 'Other', imageUrl: image });
    res.status(201).json(product);
  } catch (e) { next(e); }
});

router.put('/:id', requireAdmin, upload.single('image'), async (req, res, next) => {
  try {
    const product = await Product.findById(req.params.id);
    if (!product) return res.status(404).json({ message: 'Product not found.' });
    const fields = ['name', 'description', 'sku', 'category'];
    fields.forEach(k => { if (req.body[k] !== undefined) product[k] = req.body[k]; });
    ['price', 'costPrice', 'quantityAvailable', 'reorderLevel'].forEach(k => { if (req.body[k] !== undefined && req.body[k] !== '') product[k] = Number(req.body[k]); });
    if (req.body.isActive !== undefined) product.isActive = req.body.isActive === 'true' || req.body.isActive === true;
    if (req.file) product.imageUrl = `/uploads/${req.file.filename}`;
    else if (req.body.imageUrl !== undefined) product.imageUrl = req.body.imageUrl;
    await product.save();
    res.json(product);
  } catch (e) { next(e); }
});

router.delete('/:id', requireAdmin, async (req, res, next) => {
  try {
    const product = await Product.findByIdAndUpdate(req.params.id, { isActive: false }, { new: true });
    if (!product) return res.status(404).json({ message: 'Product not found.' });
    res.json({ message: 'Product removed from storefront.', product });
  } catch (e) { next(e); }
});

module.exports = router;
