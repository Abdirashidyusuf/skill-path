const crudOperations = require('../utils/crudOperations');
const SkillPath = require('../models/skillPathModel');
const Module = require('../models/moduleSchema');
const Resource = require('../models/resourceSchema');
const UserResourceStatus = require('../models/userResourceStatusSchema');
const UserSkillEnrollment = require('../models/userSkillEnrollmentSchema');

// Controller: create a new skill path
const createSkillPath = async (req, res, next) => {
  try {
    const skillPath = await crudOperations.create(SkillPath, req.body, {
      uniqueField: 'slug',
      existsMessage: 'SkillPath slug already exists'
    });
    res.status(201).json({ data: skillPath });
  } catch (error) {
    next(error);
  }
};

// Controller: get all skill paths
const fetchSkillPaths = async (req, res, next) => {
  try {
    const filter = {};
    const skip = parseInt(req.query.skip || '0', 10);
    const limit = parseInt(req.query.limit || '100', 10);
    const sort = { createdAt: -1 };
    
    const skillPaths = await crudOperations.list(SkillPath, filter, {
      skip,
      limit,
      sort
    });
    res.json({ data: skillPaths });
  } catch (error) {
    next(error);
  }
};

// Controller: get one skill path by id
const fetchSkillPath = async (req, res, next) => {
  try {
    const skillPath = await crudOperations.getById(SkillPath, req.params.id);
    res.json({ data: skillPath });
  } catch (error) {
    next(error);
  }
};

// Controller: update a skill path
const updateSkillPath = async (req, res, next) => {
  try {
    const skillPath = await crudOperations.updateById(
      SkillPath,
      req.params.id,
      req.body
    );
    res.json({ data: skillPath });
  } catch (error) {
    next(error);
  }
};

// Controller: delete a skill path
const deleteSkillPath = async (req, res, next) => {
  try {
    await crudOperations.deleteById(SkillPath, req.params.id);
    res.status(204).send();
  } catch (error) {
    next(error);
  }
};

// Controller: get skill path details with modules, resources, and user progress
const fetchSkillPathDetails = async (req, res, next) => {
  try {
    const { id } = req.params;
    const { userId } = req.query;

    // Get skill path
    const skillPath = await crudOperations.getById(SkillPath, id);

    // Get user enrollment for overall progress
    let enrollment = null;
    let overallProgress = 0;
    if (userId) {
      enrollment = await UserSkillEnrollment.findOne({
        userId,
        skillPathId: id
      });
      if (enrollment) {
        overallProgress = enrollment.progressPercent || 0;
      }
    }

    // Get all modules for this skill path
    const modules = await crudOperations.list(Module, { skillPathId: id }, {
      sort: { displayOrder: 1 }
    });

    // Get all resource IDs for these modules
    const moduleIds = modules.map(m => m._id);

    // Get all resources for these modules
    const resources = await crudOperations.list(Resource, {
      moduleId: { $in: moduleIds }
    }, {
      sort: { displayOrder: 1 }
    });

    // Get user resource statuses if userId provided
    let userResourceStatuses = [];
    if (userId) {
      const resourceIds = resources.map(r => r._id);
      userResourceStatuses = await UserResourceStatus.find({
        userId,
        resourceId: { $in: resourceIds }
      });
    }

    // Create a map of resource statuses for quick lookup
    const statusMap = {};
    userResourceStatuses.forEach(status => {
      statusMap[status.resourceId.toString()] = {
        status: status.status,
        completedAt: status.completedAt,
        lastUpdated: status.lastUpdated,
        isBookmarked: status.status === 'completed' // Bookmark = completed status
      };
    });

    // Organize resources by module
    const modulesWithResources = modules.map(module => {
      const moduleResources = resources
        .filter(resource => resource.moduleId.toString() === module._id.toString())
        .map(resource => {
          const resourceStatus = statusMap[resource._id.toString()] || {
            status: 'not_started',
            isBookmarked: false
          };

          return {
            _id: resource._id,
            title: resource.title,
            description: resource.description,
            resourceType: resource.resourceType,
            url: resource.url,
            displayOrder: resource.displayOrder,
            estimatedMinutes: resource.estimatedMinutes,
            status: resourceStatus.status,
            isBookmarked: resourceStatus.isBookmarked,
            completedAt: resourceStatus.completedAt,
            lastUpdated: resourceStatus.lastUpdated
          };
        })
        .sort((a, b) => a.displayOrder - b.displayOrder);

      return {
        _id: module._id,
        title: module.title,
        description: module.description,
        displayOrder: module.displayOrder,
        resources: moduleResources
      };
    });

    // Calculate module-level progress
    const modulesWithProgress = modulesWithResources.map(module => {
      if (module.resources.length === 0) {
        return {
          ...module,
          progress: 0,
          completedResources: 0,
          totalResources: 0
        };
      }

      const completedCount = module.resources.filter(
        r => r.status === 'completed'
      ).length;
      const progress = Math.round(
        (completedCount / module.resources.length) * 100
      );

      return {
        ...module,
        progress,
        completedResources: completedCount,
        totalResources: module.resources.length
      };
    });

    // Response structure
    const response = {
      skillPath: {
        _id: skillPath._id,
        name: skillPath.name,
        slug: skillPath.slug,
        description: skillPath.description,
        iconName: skillPath.iconName,
        isActive: skillPath.isActive
      },
      overallProgress,
      enrollment: enrollment ? {
        status: enrollment.status,
        progressPercent: enrollment.progressPercent,
        startedAt: enrollment.startedAt,
        completedAt: enrollment.completedAt
      } : null,
      modules: modulesWithProgress
    };

    res.json({ data: response });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  createSkillPath,
  fetchSkillPaths,
  fetchSkillPath,
  updateSkillPath,
  deleteSkillPath,
  fetchSkillPathDetails
};


