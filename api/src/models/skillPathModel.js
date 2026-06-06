const mongoose = require('mongoose');

// SkillPath schema: describes one learning path in the system
const skillPathSchema = new mongoose.Schema(
  {
    // Display name of the skill path (e.g. "Frontend Developer")
    name: { type: String, required: true },

    // URL‑friendly unique identifier (e.g. "frontend-developer")
    slug: { type: String, required: true, unique: true },

    // Optional description text
    description: { type: String },

    // Optional icon name for the UI (e.g. "Code", "Book")
    iconName: { type: String },

    // Used to soft-disable a path without deleting it
    isActive: { type: Boolean, default: true }
  },
  // Automatically adds createdAt and updatedAt timestamps
  { timestamps: true }
);

// Export the model so services/controllers can use it
module.exports = mongoose.model('SkillPath', skillPathSchema);


