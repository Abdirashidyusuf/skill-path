const express = require('express');
const activityLogController = require('../controllers/activityLogController');

const router = express.Router();

// POST /api/activity-logs
// Create a new activity log
router.post('/', activityLogController.createActivityLog);

// GET /api/activity-logs
// Get all activity logs (with optional filtering by userId, eventType, date range)
router.get('/', activityLogController.fetchActivityLogs);

// GET /api/activity-logs/:id
// Get a single activity log by id
router.get('/:id', activityLogController.fetchActivityLog);

// PATCH /api/activity-logs/:id
// Update an activity log
router.patch('/:id', activityLogController.updateActivityLog);

// DELETE /api/activity-logs/:id
// Delete an activity log
router.delete('/:id', activityLogController.deleteActivityLog);

// Export the router so it can be mounted in app.js
module.exports = router;
