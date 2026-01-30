const express = require('express');
const router = express.Router();
const optionController = require('../controllers/option.controller');
const authMiddleware = require('../middleware/auth');
const roleCheck = require('../middleware/roleCheck');
const uploadOptions = require('../config/upload_options');

// All routes are admin-only
router.get('/admin/voting/:votingId/options', authMiddleware, roleCheck(['admin']), optionController.getOptions);
router.post('/admin/voting/:votingId/options', authMiddleware, roleCheck(['admin']), optionController.createOption);
// Upload option with image file
router.post('/admin/voting/:votingId/options/upload', authMiddleware, roleCheck(['admin']), uploadOptions.single('image'), optionController.uploadOption);
router.put('/admin/options/:id', authMiddleware, roleCheck(['admin']), optionController.updateOption);
router.delete('/admin/options/:id', authMiddleware, roleCheck(['admin']), optionController.deleteOption);

module.exports = router;
