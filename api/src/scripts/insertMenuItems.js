/**
 * Script to insert menu items with icons into MongoDB
 * 
 * Usage:
 * 1. Make sure MongoDB is running
 * 2. Run: node src/scripts/insertMenuItems.js
 * 
 * Or use in MongoDB Compass:
 * 1. Open MongoDB Compass
 * 2. Connect to your database
 * 3. Go to the menus collection
 * 4. Click "INSERT DOCUMENT"
 * 5. Copy and paste the JSON documents from this file
 */

const mongoose = require('mongoose');
const Menu = require('../models/menuSchema');

// MongoDB connection string - adjust as needed
// Note: Database name is case-sensitive! Use 'skillPath' (capital P) not 'skillpath'
const MONGODB_URI = process.env.MONGO_URI || process.env.MONGODB_URI || 'mongodb://localhost:27017/skillPath';

async function insertMenuItems() {
  try {
    // Connect to MongoDB
    await mongoose.connect(MONGODB_URI);
    console.log('✅ Connected to MongoDB');

    // Check if menus already exist
    const existingMenus = await Menu.find();
    if (existingMenus.length > 0) {
      console.log(`⚠️  Found ${existingMenus.length} existing menu items.`);
      console.log('   To insert new items, delete existing ones first or modify this script.');
      console.log('   Existing menus:', existingMenus.map(m => m.title).join(', '));
      await mongoose.disconnect();
      return;
    }

    // Admin navigation menu items
    const adminMenus = [
      {
        title: 'Home',
        path: '/admin/dashboard',
        icon: 'dashboard',
        parentId: null,
        displayOrder: 1,
        isActive: true
      },
      {
        title: 'Courses',
        path: '/admin/courses',
        icon: 'school',
        parentId: null,
        displayOrder: 2,
        isActive: true
      },
      {
        title: 'Users',
        path: '/admin/users',
        icon: 'people',
        parentId: null,
        displayOrder: 3,
        isActive: true
      },
      {
        title: 'Settings',
        path: '/admin/settings',
        icon: 'settings',
        parentId: null,
        displayOrder: 4,
        isActive: true
      }
    ];

    // Student navigation menu items
    const studentMenus = [
      {
        title: 'Home',
        path: '/home',
        icon: 'home',
        parentId: null,
        displayOrder: 1,
        isActive: true
      },
      {
        title: 'Explore',
        path: '/explore',
        icon: 'explore',
        parentId: null,
        displayOrder: 2,
        isActive: true
      },
      {
        title: 'My Learning',
        path: '/my-learning',
        icon: 'book',
        parentId: null,
        displayOrder: 3,
        isActive: true
      },
      {
        title: 'Profile',
        path: '/profile',
        icon: 'person',
        parentId: null,
        displayOrder: 4,
        isActive: true
      }
    ];

    // Insert admin menus
    const insertedAdminMenus = await Menu.insertMany(adminMenus);
    console.log(`✅ Inserted ${insertedAdminMenus.length} admin menu items`);

    // Insert student menus
    const insertedStudentMenus = await Menu.insertMany(studentMenus);
    console.log(`✅ Inserted ${insertedStudentMenus.length} student menu items`);

    console.log('\n📋 Menu Items Summary:');
    console.log('Admin Menus:');
    insertedAdminMenus.forEach(menu => {
      console.log(`  - ${menu.title} (${menu.icon}) -> ${menu.path}`);
    });
    console.log('\nStudent Menus:');
    insertedStudentMenus.forEach(menu => {
      console.log(`  - ${menu.title} (${menu.icon}) -> ${menu.path}`);
    });

    // Disconnect
    await mongoose.disconnect();
    console.log('\n✅ Disconnected from MongoDB');
    console.log('✅ Menu items inserted successfully!');

  } catch (error) {
    console.error('❌ Error inserting menu items:', error);
    await mongoose.disconnect();
    process.exit(1);
  }
}

// Run the script
if (require.main === module) {
  insertMenuItems();
}

module.exports = { insertMenuItems };

