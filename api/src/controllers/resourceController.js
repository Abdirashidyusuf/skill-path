const crudOperations = require('../utils/crudOperations');
const Resource = require('../models/resourceSchema');

// Controller: create a new resource
const createResource = async (req, res, next) => {
  try {
    const resource = await crudOperations.create(Resource, req.body);
    res.status(201).json({ data: resource });
  } catch (error) {
    next(error);
  }
};

// Controller: get all resources
const fetchResources = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.moduleId) filter.moduleId = req.query.moduleId;
    if (req.query.resourceType) filter.resourceType = req.query.resourceType;
    
    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { displayOrder: 1, createdAt: 1 };
    
    const resources = await crudOperations.list(Resource, filter, {
      skip,
      limit,
      sort,
      populate: 'moduleId'
    });
    res.json({ data: resources });
  } catch (error) {
    next(error);
  }
};

// Controller: get one resource by id
const fetchResource = async (req, res, next) => {
  try {
    const resource = await crudOperations.getById(Resource, req.params.id, {
      populate: 'moduleId'
    });
    res.json({ data: resource });
  } catch (error) {
    next(error);
  }
};

// Controller: update a resource
const updateResource = async (req, res, next) => {
  try {
    const resource = await crudOperations.updateById(
      Resource,
      req.params.id,
      req.body
    );
    res.json({ data: resource });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a resource
const deleteResource = async (req, res, next) => {
  try {
    await crudOperations.deleteById(Resource, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createResource,
  fetchResources,
  fetchResource,
  updateResource,
  deleteResource
};
