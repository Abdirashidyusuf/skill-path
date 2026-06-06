const express = require('express');
const resourceController = require('../controllers/resourceController');

const router = express.Router();

// POST /api/resources
// Create a new resource
router.post('/', resourceController.createResource);

// GET /api/resources
// Get all resources (with optional filtering by moduleId, resourceType)
router.get('/', resourceController.fetchResources);

// GET /api/resources/:id
// Get a single resource by id
router.get('/:id', resourceController.fetchResource);

// PATCH /api/resources/:id
// Update a resource
router.patch('/:id', resourceController.updateResource);

// DELETE /api/resources/:id
// Delete a resource
router.delete('/:id', resourceController.deleteResource);

// Export the router so it can be mounted in app.js
module.exports = router;
