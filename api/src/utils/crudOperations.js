/**
 * Generic CRUD operations that work with any Mongoose model
 * These functions can be used dynamically in controllers
 */

/**
 * Create a new document
 * @param {Model} Model - Mongoose model
 * @param {Object} data - Data to create
 * @param {Object} options - Optional configuration
 * @param {String} options.uniqueField - Field to check for uniqueness (e.g., 'email', 'slug')
 * @param {String} options.notFoundMessage - Custom error message when not found
 * @param {String} options.existsMessage - Custom error message when already exists
 * @returns {Promise<Object>} Created document
 */
const create = async (Model, data, options = {}) => {
  const {
    uniqueField,
    existsMessage,
    notFoundMessage = `${Model.modelName} not found`
  } = options;

  // Check for unique field if specified
  if (uniqueField && data[uniqueField]) {
    const existing = await Model.findOne({ [uniqueField]: data[uniqueField] });
    if (existing) {
      const error = new Error(
        existsMessage || `${Model.modelName} with this ${uniqueField} already exists`
      );
      error.statusCode = 409;
      throw error;
    }
  }

  const created = await Model.create(data);
  return created;
};

/**
 * List documents with optional filtering, pagination, and sorting
 * @param {Model} Model - Mongoose model
 * @param {Object} filter - MongoDB query filter
 * @param {Object} options - Query options
 * @param {Number} options.skip - Number of documents to skip
 * @param {Number} options.limit - Maximum number of documents to return
 * @param {Object} options.sort - Sort criteria (default: { createdAt: -1 })
 * @param {String|Array} options.populate - Fields to populate (for references)
 * @returns {Promise<Array>} Array of documents
 */
const list = async (Model, filter = {}, options = {}) => {
  const {
    skip = 0,
    limit = 100,
    sort = { createdAt: -1 },
    populate = null
  } = options;

  let query = Model.find(filter).sort(sort).skip(skip).limit(limit);

  if (populate) {
    query = query.populate(populate);
  }

  return query.exec();
};

/**
 * Get a single document by ID
 * @param {Model} Model - Mongoose model
 * @param {String} id - Document ID
 * @param {Object} options - Optional configuration
 * @param {String|Array} options.populate - Fields to populate (for references)
 * @param {String} options.notFoundMessage - Custom error message when not found
 * @returns {Promise<Object>} Document
 */
const getById = async (Model, id, options = {}) => {
  const {
    populate = null,
    notFoundMessage = `${Model.modelName} not found`
  } = options;

  let query = Model.findById(id);

  if (populate) {
    query = query.populate(populate);
  }

  const document = await query;

  if (!document) {
    const error = new Error(notFoundMessage);
    error.statusCode = 404;
    throw error;
  }

  return document;
};

/**
 * Update a document by ID
 * @param {Model} Model - Mongoose model
 * @param {String} id - Document ID
 * @param {Object} updates - Fields to update
 * @param {Object} options - Optional configuration
 * @param {String} options.notFoundMessage - Custom error message when not found
 * @param {Object} options.updateOptions - Additional options for findByIdAndUpdate
 * @returns {Promise<Object>} Updated document
 */
const updateById = async (Model, id, updates, options = {}) => {
  const {
    notFoundMessage = `${Model.modelName} not found`,
    updateOptions = { new: true, runValidators: true }
  } = options;

  const updated = await Model.findByIdAndUpdate(id, updates, updateOptions);

  if (!updated) {
    const error = new Error(notFoundMessage);
    error.statusCode = 404;
    throw error;
  }

  return updated;
};

/**
 * Delete a document by ID
 * @param {Model} Model - Mongoose model
 * @param {String} id - Document ID
 * @param {Object} options - Optional configuration
 * @param {String} options.notFoundMessage - Custom error message when not found
 * @returns {Promise<Object>} Deleted document
 */
const deleteById = async (Model, id, options = {}) => {
  const { notFoundMessage = `${Model.modelName} not found` } = options;

  const deleted = await Model.findByIdAndDelete(id);

  if (!deleted) {
    const error = new Error(notFoundMessage);
    error.statusCode = 404;
    throw error;
  }

  return deleted;
};

/**
 * Count documents matching a filter
 * @param {Model} Model - Mongoose model
 * @param {Object} filter - MongoDB query filter
 * @returns {Promise<Number>} Count of documents
 */
const count = async (Model, filter = {}) => {
  return Model.countDocuments(filter);
};

module.exports = {
  create,
  list,
  getById,
  updateById,
  deleteById,
  count
};
