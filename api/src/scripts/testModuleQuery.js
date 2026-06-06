/**
 * Test script to verify module query works
 * Run with: node src/scripts/testModuleQuery.js
 */

const mongoose = require('mongoose');
require('dotenv').config();

const Module = require('../models/moduleSchema');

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

const testQuery = async () => {
  await connectDB();

  const skillPathId = '6934143d08d1d81a67edd98f';
  
  console.log('Testing module query for skillPathId:', skillPathId);
  console.log('='.repeat(60));
  console.log();

  try {
    // Test 1: Query with ObjectId
    console.log('Test 1: Query with ObjectId');
    const objectId = new mongoose.Types.ObjectId(skillPathId);
    const result1 = await Module.find({ skillPathId: objectId }).lean();
    console.log(`Result: ${result1.length} modules found`);
    if (result1.length > 0) {
      result1.forEach(m => console.log(`  - ${m.title} (skillPathId type: ${typeof m.skillPathId})`));
    }
    console.log();

    // Test 2: Query with string
    console.log('Test 2: Query with string');
    const result2 = await Module.find({ skillPathId: skillPathId }).lean();
    console.log(`Result: ${result2.length} modules found`);
    if (result2.length > 0) {
      result2.forEach(m => console.log(`  - ${m.title} (skillPathId type: ${typeof m.skillPathId})`));
    }
    console.log();

    // Test 3: Query with $or (both ObjectId and string)
    console.log('Test 3: Query with $or (ObjectId OR string)');
    const filter = {
      $or: [
        { skillPathId: objectId },
        { skillPathId: skillPathId }
      ]
    };
    const result3 = await Module.find(filter).lean();
    console.log(`Result: ${result3.length} modules found`);
    if (result3.length > 0) {
      result3.forEach(m => {
        console.log(`  - ${m.title}`);
        console.log(`    skillPathId: ${m.skillPathId}`);
        console.log(`    skillPathId type: ${typeof m.skillPathId}`);
        console.log(`    skillPathId instanceof ObjectId: ${m.skillPathId instanceof mongoose.Types.ObjectId}`);
      });
    }
    console.log();

    // Test 4: Check actual data type in database
    console.log('Test 4: Check actual data in database');
    const allModules = await Module.find({}).lean();
    console.log(`All modules in database:`);
    allModules.forEach(m => {
      console.log(`  - ${m.title} (${m._id})`);
      console.log(`    skillPathId: ${m.skillPathId}`);
      console.log(`    skillPathId type: ${typeof m.skillPathId}`);
      console.log(`    skillPathId constructor: ${m.skillPathId?.constructor?.name}`);
      if (typeof m.skillPathId === 'string') {
        console.log(`    ⚠️  Stored as STRING - needs conversion!`);
      } else if (m.skillPathId instanceof mongoose.Types.ObjectId) {
        console.log(`    ✅ Stored as ObjectId - correct!`);
      }
      console.log();
    });

    // Test 5: Try $type query
    console.log('Test 5: Find modules with string skillPathId');
    const stringModules = await Module.find({ skillPathId: { $type: 'string' } }).lean();
    console.log(`Found ${stringModules.length} modules with string skillPathId`);
    console.log();

    // Test 6: Try $type ObjectId query
    console.log('Test 6: Find modules with ObjectId skillPathId');
    const objectIdModules = await Module.find({ skillPathId: { $type: 'objectId' } }).lean();
    console.log(`Found ${objectIdModules.length} modules with ObjectId skillPathId`);
    console.log();

  } catch (error) {
    console.error('❌ Error:', error);
  } finally {
    await mongoose.connection.close();
    console.log('✅ Database connection closed');
  }
};

testQuery().catch(console.error);

