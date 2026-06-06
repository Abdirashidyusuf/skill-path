const express = require('express');
const userResourceStatusController = require('../controllers/userResourceStatusController');

const router = express.Router();

// POST /api/user-resource-statuses
// Create a new user resource status
router.post('/', userResourceStatusController.createUserResourceStatus);

// GET /api/user-resource-statuses
// Get all user resource statuses (with optional filtering by userId, resourceId, status)
router.get('/', userResourceStatusController.fetchUserResourceStatuses);

// GET /api/user-resource-statuses/:id
// Get a single user resource status by id
router.get('/:id', userResourceStatusController.fetchUserResourceStatus);

// PATCH /api/user-resource-statuses/:id
// Update a user resource status
router.patch('/:id', userResourceStatusController.updateUserResourceStatus);

// DELETE /api/user-resource-statuses/:id
// Delete a user resource status
router.delete('/:id', userResourceStatusController.deleteUserResourceStatus);

// POST /api/user-resource-statuses/mark-done
// Mark a resource as done and automatically update skill path progress
router.post('/mark-done', userResourceStatusController.markResourceDone);

// Export the router so it can be mounted in app.js
module.exports = router;
