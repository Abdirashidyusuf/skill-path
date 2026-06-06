const crudOperations = require('../utils/crudOperations');
const UserResourceStatus = require('../models/userResourceStatusSchema');
const UserSkillEnrollment = require('../models/userSkillEnrollmentSchema');
const Resource = require('../models/resourceSchema');
const Module = require('../models/moduleSchema');

// Controller: create a new user resource status
const createUserResourceStatus = async (req, res, next) => {
  try {
    // Check if status already exists for this user and resource
    const existing = await UserResourceStatus.findOne({
      userId: req.body.userId,
      resourceId: req.body.resourceId
    });

    if (existing) {
      const error = new Error('User resource status already exists');
      error.statusCode = 409;
      throw error;
    }

    // Set completedAt if status is completed
    const statusData = { ...req.body };
    if (statusData.status === 'completed' && !statusData.completedAt) {
      statusData.completedAt = new Date();
    }
    statusData.lastUpdated = new Date();

    const userResourceStatus = await crudOperations.create(
      UserResourceStatus,
      statusData
    );
    res.status(201).json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: get all user resource statuses
const fetchUserResourceStatuses = async (req, res, next) => {
  try {
    const filter = {};
    if (req.query.userId) filter.userId = req.query.userId;
    if (req.query.resourceId) filter.resourceId = req.query.resourceId;
    if (req.query.status) filter.status = req.query.status;

    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { lastUpdated: -1, createdAt: -1 };

    const userResourceStatuses = await crudOperations.list(
      UserResourceStatus,
      filter,
      {
        skip,
        limit,
        sort,
        populate: ['userId', 'resourceId']
      }
    );
    res.json({ data: userResourceStatuses });
  } catch (error) {
    next(error);
  }
};

// Controller: get one user resource status by id
const fetchUserResourceStatus = async (req, res, next) => {
  try {
    const userResourceStatus = await crudOperations.getById(
      UserResourceStatus,
      req.params.id,
      {
        populate: ['userId', 'resourceId']
      }
    );
    res.json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: update a user resource status
const updateUserResourceStatus = async (req, res, next) => {
  try {
    const updates = { ...req.body };

    // Update lastUpdated timestamp
    updates.lastUpdated = new Date();

    // Set completedAt if status is being changed to completed
    if (updates.status === 'completed' && !updates.completedAt) {
      updates.completedAt = new Date();
    }

    // Clear completedAt if status is changed from completed
    if (updates.status && updates.status !== 'completed') {
      updates.completedAt = null;
    }

    const userResourceStatus = await crudOperations.updateById(
      UserResourceStatus,
      req.params.id,
      updates
    );
    res.json({ data: userResourceStatus });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a user resource status
const deleteUserResourceStatus = async (req, res, next) => {
  try {
    await crudOperations.deleteById(UserResourceStatus, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

// Controller: mark resource as done and update skill path progress
const markResourceDone = async (req, res, next) => {
  try {
    const { userId, resourceId } = req.body;

    if (!userId || !resourceId) {
      const error = new Error('userId and resourceId are required');
      error.statusCode = 400;
      throw error;
    }

    // Find or create user resource status
    let userResourceStatus = await UserResourceStatus.findOne({
      userId,
      resourceId
    });

    if (userResourceStatus) {
      // Update existing status to completed
      userResourceStatus.status = 'completed';
      userResourceStatus.completedAt = new Date();
      userResourceStatus.lastUpdated = new Date();
      await userResourceStatus.save();
    } else {
      // Create new status as completed
      userResourceStatus = await UserResourceStatus.create({
        userId,
        resourceId,
        status: 'completed',
        completedAt: new Date(),
        lastUpdated: new Date()
      });
    }

    // Get the resource to find its module and skill path
    const resource = await Resource.findById(resourceId).populate('moduleId');
    if (!resource || !resource.moduleId) {
      const error = new Error('Resource or module not found');
      error.statusCode = 404;
      throw error;
    }

    const module = resource.moduleId;
    const skillPathId = module.skillPathId;

    // Get all resources for this skill path
    // Handle both ObjectId and string skillPathId
    const mongoose = require('mongoose');
    let moduleQuery = {};
    if (mongoose.Types.ObjectId.isValid(skillPathId)) {
      const objectId = new mongoose.Types.ObjectId(skillPathId);
      moduleQuery = {
        $or: [
          { skillPathId: objectId },
          { $expr: { $eq: [{ $toString: "$skillPathId" }, skillPathId.toString()] } }
        ]
      };
    } else {
      moduleQuery = { skillPathId: skillPathId };
    }
    
    const allModules = await Module.find(moduleQuery).lean();
    const moduleIds = allModules.map(m => m._id);
    const allResources = await Resource.find({ moduleId: { $in: moduleIds } }).lean();

    // Get all completed resources for this user in this skill path
    const completedStatuses = await UserResourceStatus.find({
      userId,
      resourceId: { $in: allResources.map(r => r._id) },
      status: 'completed'
    }).lean();

    const completedResourceIds = new Set(
      completedStatuses.map(s => s.resourceId.toString())
    );

    // Calculate progress percentage
    const totalResources = allResources.length;
    const completedResources = completedResourceIds.size;
    const progressPercent = totalResources > 0
      ? Math.round((completedResources / totalResources) * 100)
      : 0;

    // Update or create user skill enrollment
    // Handle both ObjectId and string skillPathId
    let enrollmentQuery = {};
    if (mongoose.Types.ObjectId.isValid(skillPathId)) {
      const objectId = new mongoose.Types.ObjectId(skillPathId);
      enrollmentQuery = {
        userId,
        $or: [
          { skillPathId: objectId },
          { $expr: { $eq: [{ $toString: "$skillPathId" }, skillPathId.toString()] } }
        ]
      };
    } else {
      enrollmentQuery = { userId, skillPathId: skillPathId };
    }
    
    let enrollment = await UserSkillEnrollment.findOne(enrollmentQuery);

    if (enrollment) {
      enrollment.progressPercent = progressPercent;
      enrollment.updatedAt = new Date();
      
      // Mark as completed if progress is 100%
      if (progressPercent === 100 && enrollment.status !== 'completed') {
        enrollment.status = 'completed';
        enrollment.completedAt = new Date();
      }
      
      await enrollment.save();
    } else {
      // Create new enrollment
      // Convert skillPathId to ObjectId if it's a string
      const enrollmentSkillPathId = mongoose.Types.ObjectId.isValid(skillPathId)
        ? new mongoose.Types.ObjectId(skillPathId)
        : skillPathId;
      
      enrollment = await UserSkillEnrollment.create({
        userId,
        skillPathId: enrollmentSkillPathId,
        status: progressPercent === 100 ? 'completed' : 'active',
        progressPercent,
        startedAt: new Date(),
        completedAt: progressPercent === 100 ? new Date() : null
      });
    }

    res.json({
      data: {
        userResourceStatus,
        enrollment: {
          progressPercent: enrollment.progressPercent,
          status: enrollment.status
        }
      }
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createUserResourceStatus,
  fetchUserResourceStatuses,
  fetchUserResourceStatus,
  updateUserResourceStatus,
  deleteUserResourceStatus,
  markResourceDone
};
