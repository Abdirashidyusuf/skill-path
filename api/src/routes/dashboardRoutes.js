const express = require('express');
const dashboardController = require('../controllers/dashboardController');

const router = express.Router();

// GET /api/dashboard/stats
// Get dashboard statistics
router.get('/stats', dashboardController.getDashboardStats);

// GET /api/dashboard/learner-progress
// Get learner progress list with optional filter
router.get('/learner-progress', dashboardController.getLearnerProgress);

module.exports = router;

