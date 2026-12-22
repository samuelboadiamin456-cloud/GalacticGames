const express = require('express');
const router = express();
const multer = require('multer');
const path = require('path');
const { db } = require('../db/db');
const { authenticate } = require('../middleware/auth');

const uploadDir = path.join(__dirname, '../..', 'uploads');
require('fs').mkdirSync(uploadDir, { recursive: true });

const storage = multer.diskStorage({
  destination: (req, file, cb) => cb(null, uploadDir),
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1e9);
    const ext = path.extname(file.originalname).toLowerCase();
    cb(null, `${uniqueSuffix}${ext}`);
  }
});

const limits = {
  fileSize: 5 * 1024 * 1024, // 5MB max
  files: 1 // single file upload
};

const fileFilter = (req, file, cb) => {
  const allowedMimeTypes = ['image/jpeg', 'image/png', 'image/gif', 'image/webp'];
  if (allowedMimeTypes.includes(file.mimeType)) {
    cb(null, true);
  } else {
    cb(new Error('Invalid file type. Only JPEG, PNG, GIF, WebP are allowed.'), false);
  }
};

const upload = multer({ storage, limits, fileFilter });

router.post('/', authenticate, upload.single('evidence'), async (req, res) => {
  try {
    if (!req.file) {
      return res.status(400).json({ error: 'No file uploaded' });
    }

    const userId = req.user.sub;

    // Get the latest result or match context - we'll associate with the most recent
    // For simplicity, store evidence without a specific result_id initially
    const original_name = req.file.originalname;
    const stored_name = req.file.filename;
    const mime_type = req.file.mimeType;
    const size_bytes = req.file.size;

    // Compute SHA256 of the stored file
    const crypto = require('crypto');
    const sha256 = crypto.createHash('sha256').update(require('fs').readFileSync(req.file.path)).digest('hex');

    const result = await db.query(`
      INSERT INTO evidence (result_id, match_id, uploaded_by_user_id, original_name, stored_name, mime_type, size_bytes, sha256, created_at)
      VALUES ($1, $2, $3, $4, $5, $6, $7, $8, $9) RETURNING id
    `, [null, null, userId, original_name, stored_name, mime_type, size_bytes, sha256, new Date().toISOString()]);

    // Move to final location and clean up temp
    const finalPath = path.join(uploadDir, stored_name);
    require('fs').renameSync(req.file.path, finalPath);

    return res.json({
      id: Number(result.rows[0].id),
      stored_name,
      mime_type,
      size_bytes,
      sha256,
      original_name,
      message: 'Upload successful - reference stored, not exposed'
    });
  } catch (err) {
    console.error('upload error:', err);
    if (req.file) {
      const tempPath = req.file.path;
      if (require('fs').existsSync(tempPath)) require('fs').unlinkSync(tempPath);
    }
    return res.status(500).json({ error: 'Failed to upload evidence' });
  }
});

module.exports = router;