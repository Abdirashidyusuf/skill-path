const crudOperations = require('../utils/crudOperations');
const Module = require('../models/moduleSchema');

// Controller: create a new module
const createModule = async (req, res, next) => {
  try {
    const created = await crudOperations.create(Module, req.body);
    res.status(201).json({ data: created });
  } catch (error) {
    next(error);
  }
};

// Controller: list modules
const fetchModules = async (req, res, next) => {
  try {
    const mongoose = require('mongoose');
    let filter = {};
    
    if (req.query.skillPathId) {
      const skillPathId = req.query.skillPathId;
      console.log(`🔍 Fetching modules for skillPathId: ${skillPathId}`);
      
      // Handle both ObjectId and string skillPathId in database
      // Mongoose tries to cast to ObjectId, but DB has strings
      // Use $expr to compare as strings, bypassing Mongoose casting
      if (mongoose.Types.ObjectId.isValid(skillPathId)) {
        const objectId = new mongoose.Types.ObjectId(skillPathId);
        
        // Use $expr to convert skillPathId to string for comparison
        // This bypasses Mongoose's ObjectId type casting
        filter = {
          $or: [
            // Try ObjectId match (for properly stored data)
            { skillPathId: objectId },
            // Use $expr to compare as strings (for string-stored data)
            { $expr: { $eq: [{ $toString: "$skillPathId" }, skillPathId] } }
          ]
        };
        
        console.log(`🔍 Query filter: { $or: [ { skillPathId: ObjectId("${skillPathId}") }, { $expr: { $eq: [{ $toString: "$skillPathId" }, "${skillPathId}"] } } ] }`);
      } else {
        // For non-ObjectId strings, use $expr
        filter = {
          $expr: { $eq: [{ $toString: "$skillPathId" }, skillPathId] }
        };
        console.log(`🔍 Query filter: { $expr: { $eq: [{ $toString: "$skillPathId" }, "${skillPathId}"] } }`);
      }
    }
    
    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { displayOrder: 1 };
    
    // Use Model.find directly to ensure $or works correctly
    let query = Module.find(filter).sort(sort).skip(skip).limit(limit);
    
    // Populate skillPathId if it's a reference
    query = query.populate('skillPathId');
    
    const items = await query.exec();
    
    console.log(`📦 Found ${items.length} modules`);
    
    if (items.length === 0 && req.query.skillPathId) {
      console.log(`⚠️ Warning: No modules found for skillPathId: ${req.query.skillPathId}`);
      
      // Debug: Check what's actually in the database
      const allModules = await Module.find({}).limit(5).lean();
      console.log(`💡 Sample modules in database:`);
      allModules.forEach(m => {
        console.log(`   - ${m.title}: skillPathId = ${m.skillPathId} (type: ${typeof m.skillPathId})`);
      });
      
      console.log(`💡 Try converting string skillPathId to ObjectId in database`);
    }
    
    res.json({ data: items });
  } catch (error) {
    console.error('❌ Error fetching modules:', error);
    console.error('❌ Error stack:', error.stack);
    next(error);
  }
};

// Controller: get one module
const fetchModule = async (req, res, next) => {
  try {
    const item = await crudOperations.getById(Module, req.params.id, {
      populate: 'skillPathId'
    });
    res.json({ data: item });
  } catch (error) {
    next(error);
  }
};

// Controller: update a module
const updateModule = async (req, res, next) => {
  try {
    const updated = await crudOperations.updateById(Module, req.params.id, req.body);
    res.json({ data: updated });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a module
const deleteModule = async (req, res, next) => {
  try {
    await crudOperations.deleteById(Module, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createModule,
  fetchModules,
  fetchModule,
  updateModule,
  deleteModule
};
