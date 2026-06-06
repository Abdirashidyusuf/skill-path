const express = require('express');
const moduleController = require('../controllers/moduleController');

const router = express.Router();

// POST /api/modules
router.post('/', moduleController.createModule);

// GET /api/modules
router.get('/', moduleController.fetchModules);

// GET /api/modules/:id
router.get('/:id', moduleController.fetchModule);

// PATCH /api/modules/:id
router.patch('/:id', moduleController.updateModule);

// DELETE /api/modules/:id
router.delete('/:id', moduleController.deleteModule);

module.exports = router;
