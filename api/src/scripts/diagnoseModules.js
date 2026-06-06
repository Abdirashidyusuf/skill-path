/**
 * Diagnostic script to check module and skill path relationships
 * Run with: node src/scripts/diagnoseModules.js
 */

const mongoose = require('mongoose');
require('dotenv').config();

// Import models
const Module = require('../models/moduleSchema');
const SkillPath = require('../models/skillPathModel');

const connectDB = async () => {
  try {
    if (!process.env.MONGO_URI) {
      console.error('❌ MONGO_URI is not set. Check your .env file in the api folder.');
      process.exit(1);
    }
    await mongoose.connect(process.env.MONGO_URI);
    console.log('✅ MongoDB connected\n');
  } catch (err) {
    console.error('❌ MongoDB connection error:', err.message);
    process.exit(1);
  }
};

const diagnose = async () => {
  await connectDB();

  console.log('='.repeat(60));
  console.log('DIAGNOSTIC REPORT: Modules and Skill Paths');
  console.log('='.repeat(60));
  console.log();

  try {
    // 1. Check all skill paths
    console.log('📋 STEP 1: Checking Skill Paths');
    console.log('-'.repeat(60));
    const skillPaths = await SkillPath.find({}).lean();
    console.log(`Found ${skillPaths.length} skill path(s):\n`);
    
    skillPaths.forEach((sp, index) => {
      console.log(`${index + 1}. ID: ${sp._id}`);
      console.log(`   Name: ${sp.name || 'MISSING'}`);
      console.log(`   Slug: ${sp.slug || 'MISSING'}`);
      console.log(`   Has 'title' field: ${sp.title ? 'YES (WRONG - should be "name")' : 'NO (CORRECT)'}`);
      console.log();
    });

    // 2. Check all modules
    console.log('📋 STEP 2: Checking Modules');
    console.log('-'.repeat(60));
    const allModules = await Module.find({}).lean();
    console.log(`Found ${allModules.length} module(s):\n`);

    if (allModules.length === 0) {
      console.log('⚠️  No modules found in database!');
      console.log('   You need to create modules with the correct schema.\n');
    } else {
      allModules.forEach((mod, index) => {
        console.log(`${index + 1}. Module ID: ${mod._id}`);
        console.log(`   Title: ${mod.title || 'MISSING'}`);
        console.log(`   skillPathId: ${mod.skillPathId ? mod.skillPathId : '❌ MISSING!'}`);
        console.log(`   skillPathId type: ${typeof mod.skillPathId}`);
        
        // Check for wrong fields
        const wrongFields = [];
        if (mod.resourceType) wrongFields.push('resourceType');
        if (mod.url) wrongFields.push('url');
        if (mod.estimatedMinutes !== undefined) wrongFields.push('estimatedMinutes');
        if (mod.moduleId) wrongFields.push('moduleId (should use _id)');
        
        if (wrongFields.length > 0) {
          console.log(`   ⚠️  Wrong fields found: ${wrongFields.join(', ')}`);
          console.log(`      These belong in Resource documents, not Module documents`);
        }
        console.log();
      });
    }

    // 3. Check relationships
    console.log('📋 STEP 3: Checking Relationships');
    console.log('-'.repeat(60));
    
    if (skillPaths.length > 0 && allModules.length > 0) {
      skillPaths.forEach((sp) => {
        const matchingModules = allModules.filter(m => {
          if (!m.skillPathId) return false;
          // Compare as strings
          return m.skillPathId.toString() === sp._id.toString();
        });
        
        console.log(`Skill Path: ${sp.name || sp._id}`);
        console.log(`  Modules linked: ${matchingModules.length}`);
        if (matchingModules.length === 0) {
          console.log(`  ❌ No modules linked to this skill path!`);
          console.log(`  💡 Fix: Update modules to add skillPathId: ${sp._id}`);
        } else {
          matchingModules.forEach(m => {
            console.log(`    - ${m.title} (${m._id})`);
          });
        }
        console.log();
      });
    }

    // 4. Check for modules with wrong structure
    console.log('📋 STEP 4: Checking for Common Issues');
    console.log('-'.repeat(60));
    
    const modulesWithoutSkillPathId = allModules.filter(m => !m.skillPathId);
    if (modulesWithoutSkillPathId.length > 0) {
      console.log(`❌ Found ${modulesWithoutSkillPathId.length} module(s) without skillPathId:`);
      modulesWithoutSkillPathId.forEach(m => {
        console.log(`   - ${m.title || m._id} (${m._id})`);
      });
      console.log();
    }

    // Check for skillPathId stored as string instead of ObjectId
    const modulesWithStringSkillPathId = allModules.filter(m => {
      if (!m.skillPathId) return false;
      return typeof m.skillPathId === 'string' && !(m.skillPathId instanceof mongoose.Types.ObjectId);
    });
    if (modulesWithStringSkillPathId.length > 0) {
      console.log(`⚠️  CRITICAL: Found ${modulesWithStringSkillPathId.length} module(s) with skillPathId as STRING (should be ObjectId):`);
      modulesWithStringSkillPathId.forEach(m => {
        console.log(`   - ${m.title || m._id} (${m._id})`);
        console.log(`     Current skillPathId: "${m.skillPathId}" (type: ${typeof m.skillPathId})`);
      });
      console.log();
      console.log('💡 This is why queries fail! MongoDB needs ObjectId type for matching.');
      console.log('   Fix: Convert string skillPathId to ObjectId (see fix commands below)');
      console.log();
    }

    const modulesWithResourceFields = allModules.filter(m => 
      m.resourceType || m.url || m.estimatedMinutes !== undefined
    );
    if (modulesWithResourceFields.length > 0) {
      console.log(`⚠️  Found ${modulesWithResourceFields.length} module(s) with Resource fields:`);
      modulesWithResourceFields.forEach(m => {
        const fields = [];
        if (m.resourceType) fields.push('resourceType');
        if (m.url) fields.push('url');
        if (m.estimatedMinutes !== undefined) fields.push('estimatedMinutes');
        console.log(`   - ${m.title || m._id} (${m._id}) has: ${fields.join(', ')}`);
      });
      console.log();
    }

    // 5. Generate fix commands
    console.log('📋 STEP 5: Suggested Fix Commands');
    console.log('-'.repeat(60));
    
    // Fix for string skillPathId (CRITICAL)
    if (modulesWithStringSkillPathId.length > 0) {
      console.log('🔧 FIX: Convert string skillPathId to ObjectId');
      console.log('Run these MongoDB commands:');
      console.log();
      modulesWithStringSkillPathId.forEach(m => {
        console.log(`// Fix ${m.title || m._id}`);
        console.log(`db.modules.updateOne(`);
        console.log(`  { _id: ObjectId("${m._id}") },`);
        console.log(`  { $set: { skillPathId: ObjectId("${m.skillPathId}") } }`);
        console.log(`);`);
        console.log();
      });
      console.log('Or fix all at once:');
      console.log(`db.modules.find({ skillPathId: { $type: "string" } }).forEach(function(module) {`);
      console.log(`  db.modules.updateOne(`);
      console.log(`    { _id: module._id },`);
      console.log(`    { $set: { skillPathId: ObjectId(module.skillPathId) } }`);
      console.log(`  );`);
      console.log(`});`);
      console.log();
    }
    
    if (modulesWithoutSkillPathId.length > 0 && skillPaths.length > 0) {
      console.log('To fix modules missing skillPathId, run these MongoDB commands:');
      console.log();
      skillPaths.forEach((sp) => {
        const unlinkedModules = allModules.filter(m => 
          !m.skillPathId && 
          // You may need to manually match modules to skill paths
          m.title && m.title.toLowerCase().includes(sp.name?.toLowerCase() || '')
        );
        
        if (unlinkedModules.length > 0) {
          console.log(`// Link modules to "${sp.name}" (${sp._id}):`);
          unlinkedModules.forEach(m => {
            console.log(`db.modules.updateOne(`);
            console.log(`  { _id: ObjectId("${m._id}") },`);
            console.log(`  { $set: { skillPathId: ObjectId("${sp._id}") } }`);
            console.log(`);`);
            console.log();
          });
        }
      });
      
      // Generic fix for all unlinked modules
      const allUnlinked = allModules.filter(m => !m.skillPathId);
      if (allUnlinked.length > 0 && skillPaths.length === 1) {
        console.log(`// Or link all unlinked modules to the first skill path:`);
        allUnlinked.forEach(m => {
          console.log(`db.modules.updateOne(`);
          console.log(`  { _id: ObjectId("${m._id}") },`);
          console.log(`  { $set: { skillPathId: ObjectId("${skillPaths[0]._id}") } }`);
          console.log(`);`);
        });
        console.log();
      }
    }

    // 6. Test API query
    console.log('📋 STEP 6: Testing API Query');
    console.log('-'.repeat(60));
    if (skillPaths.length > 0) {
      const testSkillPathId = skillPaths[0]._id;
      console.log(`Testing: GET /api/modules?skillPathId=${testSkillPathId}`);
      const testModules = await Module.find({ skillPathId: testSkillPathId }).lean();
      console.log(`Result: ${testModules.length} module(s) found`);
      if (testModules.length === 0) {
        console.log(`❌ No modules returned - this matches what you're seeing in Flutter`);
        console.log(`💡 Fix the database schema as shown above`);
      } else {
        console.log(`✅ Modules found - API should work after database fix`);
      }
    }

  } catch (error) {
    console.error('❌ Error during diagnosis:', error);
  } finally {
    await mongoose.connection.close();
    console.log('\n✅ Database connection closed');
  }
};

// Run the diagnostic
diagnose().catch(console.error);

