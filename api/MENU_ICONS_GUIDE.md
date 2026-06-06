# Guide: Storing Menu Items with Icons in MongoDB Compass

## Understanding the Menu Schema

The `menuSchema.js` defines the following structure:
- **title**: Display name (e.g., "Home", "Courses", "Users", "Settings")
- **path**: Route path (e.g., "/admin/dashboard", "/admin/courses")
- **icon**: Icon identifier/name (stored as String) - This is the Material Icon name
- **parentId**: Reference to parent menu (for sub-menus, null for top-level)
- **displayOrder**: Order in which items appear
- **isActive**: Whether the menu item is active/enabled

## How Icons Work

The `icon` field stores the **Material Icon name** as a string. In Flutter, these names map to Material Icons:
- `"dashboard"` → `Icons.dashboard`
- `"school"` → `Icons.school`
- `"people"` → `Icons.people`
- `"settings"` → `Icons.settings`
- `"home"` → `Icons.home`
- `"explore"` → `Icons.explore`
- `"book"` → `Icons.book`
- `"person"` → `Icons.person`

## Inserting Menu Items in MongoDB Compass

### Method 1: Using MongoDB Compass UI

1. **Open MongoDB Compass** and connect to your database
2. **Navigate to your database** (e.g., `skillpath` or your database name)
3. **Select or create the `menus` collection**
4. **Click "INSERT DOCUMENT"**
5. **Use the following JSON documents** (one at a time or as an array):

#### Admin Navigation Menu Items

```json
[
  {
    "title": "Home",
    "path": "/admin/dashboard",
    "icon": "dashboard",
    "parentId": null,
    "displayOrder": 1,
    "isActive": true
  },
  {
    "title": "Courses",
    "path": "/admin/courses",
    "icon": "school",
    "parentId": null,
    "displayOrder": 2,
    "isActive": true
  },
  {
    "title": "Users",
    "path": "/admin/users",
    "icon": "people",
    "parentId": null,
    "displayOrder": 3,
    "isActive": true
  },
  {
    "title": "Settings",
    "path": "/admin/settings",
    "icon": "settings",
    "parentId": null,
    "displayOrder": 4,
    "isActive": true
  }
]
```

#### Student Navigation Menu Items

```json
[
  {
    "title": "Home",
    "path": "/home",
    "icon": "home",
    "parentId": null,
    "displayOrder": 1,
    "isActive": true
  },
  {
    "title": "Explore",
    "path": "/explore",
    "icon": "explore",
    "parentId": null,
    "displayOrder": 2,
    "isActive": true
  },
  {
    "title": "My Learning",
    "path": "/my-learning",
    "icon": "book",
    "parentId": null,
    "displayOrder": 3,
    "isActive": true
  },
  {
    "title": "Profile",
    "path": "/profile",
    "icon": "person",
    "parentId": null,
    "displayOrder": 4,
    "isActive": true
  }
]
```

### Method 2: Using MongoDB Shell (mongosh)

1. **Open MongoDB Shell** or use MongoDB Compass's built-in shell
2. **Connect to your database**:
   ```javascript
   use skillpath  // Replace with your database name
   ```

3. **Insert menu items**:
   ```javascript
   db.menus.insertMany([
     {
       title: "Home",
       path: "/admin/dashboard",
       icon: "dashboard",
       parentId: null,
       displayOrder: 1,
       isActive: true
     },
     {
       title: "Courses",
       path: "/admin/courses",
       icon: "school",
       parentId: null,
       displayOrder: 2,
       isActive: true
     },
     {
       title: "Users",
       path: "/admin/users",
       icon: "people",
       parentId: null,
       displayOrder: 3,
       isActive: true
     },
     {
       title: "Settings",
       path: "/admin/settings",
       icon: "settings",
       parentId: null,
       displayOrder: 4,
       isActive: true
     }
   ])
   ```

### Method 3: Using API Endpoint (if you have a menu controller)

If you have a menu API endpoint, you can use Postman or curl:

```bash
POST http://localhost:5000/api/menus
Content-Type: application/json

{
  "title": "Home",
  "path": "/admin/dashboard",
  "icon": "dashboard",
  "displayOrder": 1,
  "isActive": true
}
```

## Common Material Icons for Menus

Here are commonly used Material Icon names you can store in the `icon` field:

| Icon Name | Flutter Icon | Description |
|-----------|--------------|-------------|
| `dashboard` | `Icons.dashboard` | Grid icon for dashboard/home |
| `home` | `Icons.home` | Home icon |
| `school` | `Icons.school` | Graduation cap for courses |
| `people` | `Icons.people` | Multiple users icon |
| `person` | `Icons.person` | Single user/profile icon |
| `settings` | `Icons.settings` | Gear/settings icon |
| `explore` | `Icons.explore` | Explore/discover icon |
| `book` | `Icons.book` | Book icon for learning |
| `menu` | `Icons.menu` | Hamburger menu icon |
| `notifications` | `Icons.notifications` | Bell icon |
| `search` | `Icons.search` | Search icon |
| `favorite` | `Icons.favorite` | Heart/favorite icon |
| `history` | `Icons.history` | History icon |
| `star` | `Icons.star` | Star icon |
| `folder` | `Icons.folder` | Folder icon |

## Example: Complete Menu Structure

### Admin Menu Structure
```json
{
  "_id": ObjectId("..."),
  "title": "Home",
  "path": "/admin/dashboard",
  "icon": "dashboard",
  "parentId": null,
  "displayOrder": 1,
  "isActive": true,
  "createdAt": ISODate("2024-01-01T00:00:00.000Z"),
  "updatedAt": ISODate("2024-01-01T00:00:00.000Z")
}
```

### Menu with Sub-items (Example)
```json
{
  "_id": ObjectId("..."),
  "title": "Settings",
  "path": "/admin/settings",
  "icon": "settings",
  "parentId": null,
  "displayOrder": 4,
  "isActive": true
}
```

Sub-menu example:
```json
{
  "_id": ObjectId("..."),
  "title": "Account Settings",
  "path": "/admin/settings/account",
  "icon": "person",
  "parentId": ObjectId("..."), // Reference to Settings menu _id
  "displayOrder": 1,
  "isActive": true
}
```

## Verifying Your Data

After inserting, verify in MongoDB Compass:

1. **Check the collection**: Navigate to `menus` collection
2. **View documents**: You should see your menu items
3. **Verify fields**: Ensure `icon` field contains valid Material Icon names
4. **Check displayOrder**: Items should be ordered correctly (1, 2, 3, 4)

## Querying Menu Items

To fetch menu items in your API:

```javascript
// Get all active top-level menus, sorted by displayOrder
const menus = await Menu.find({ 
  isActive: true, 
  parentId: null 
}).sort({ displayOrder: 1 });

// Get menus for a specific role/path
const adminMenus = await Menu.find({ 
  path: { $regex: '^/admin' },
  isActive: true 
}).sort({ displayOrder: 1 });
```

## Notes

- **Icon names are case-sensitive**: Use lowercase (e.g., `"dashboard"` not `"Dashboard"`)
- **Material Icons**: The icon names must match Flutter Material Icons
- **Timestamps**: `createdAt` and `updatedAt` are automatically added by Mongoose
- **ObjectId**: `parentId` should be `null` for top-level menus, or an ObjectId reference for sub-menus

