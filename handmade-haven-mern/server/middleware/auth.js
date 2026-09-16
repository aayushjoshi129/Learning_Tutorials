const jwt = require('jsonwebtoken');

function requireAdmin(req, res, next) {
  try {
    const token = (req.headers.authorization || '').replace(/^Bearer\s+/i, '');
    if (!token) return res.status(401).json({ message: 'Admin login required.' });
    const payload = jwt.verify(token, process.env.JWT_SECRET);
    if (payload.role !== 'admin') return res.status(403).json({ message: 'Admin access required.' });
    req.admin = payload;
    next();
  } catch {
    res.status(401).json({ message: 'Invalid or expired admin token.' });
  }
}

module.exports = { requireAdmin };
