const express = require('express');
const router = express.Router();
const votingController = require('../controllers/voting.controller');
const authMiddleware = require('../middleware/auth');
const roleCheck = require('../middleware/roleCheck');

// Admin routes
router.get('/admin/voting', authMiddleware, roleCheck(['admin']), votingController.getAllVoting);
router.post('/admin/voting', authMiddleware, roleCheck(['admin']), votingController.createVoting);
router.put('/admin/voting/:id', authMiddleware, roleCheck(['admin']), votingController.updateVoting);
router.delete('/admin/voting/:id', authMiddleware, roleCheck(['admin']), votingController.deleteVoting);
router.patch('/admin/voting/:id/status', authMiddleware, roleCheck(['admin']), votingController.updateVotingStatus);

// User routes
router.get('/voting', authMiddleware, votingController.getAvailableVoting);
router.get('/voting/:id', authMiddleware, votingController.getVotingById);
router.post('/voting/:id/vote', authMiddleware, roleCheck(['user']), votingController.submitVote);

// Results (both admin and user can access)
router.get('/voting/:id/results', authMiddleware, votingController.getResults);

module.exports = router;
