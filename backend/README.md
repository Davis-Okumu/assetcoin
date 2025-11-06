# Node.js Backend Architecture

This project follows a **layered architecture** (MVC + Service + Repository pattern) designed for maintainability, scalability, and clean separation of concerns.
---
## **Folder Structure**

### **1. config/**
Stores application configuration and environment variables.
- Database connection setup
- App constants
- Environment-specific settings

**Example files:** `env.js`, `database.js`, `config.json`

### **2. controllers/**
Handles incoming HTTP requests and sends responses.
- Does **not contain business logic**
- Calls services to perform actions

**Example:** `user.controller.js`, `asset.controller.js`

### **3. middlewares/**
Functions executed **before controllers**.
- Authentication / Authorization
- Request validation
- Logging
- Error handling

### **4. migrations/**
Database schema migration scripts.
- Create, modify, or delete tables
- Add indexes
- Run using Sequelize CLI

### **5. models/**
Sequelize models representing database tables.
- Define table structure and relationships
- Used by repositories for DB operations

**Example:** `User.js`, `Asset.js`, `Token.js`

### **6. repositories/**
Handles direct **CRUD operations** on the database.
- Uses models
- No business logic
- Ensures single source of truth for DB queries

**Example:** `asset.repo.js`, `user.repo.js`

### **7. services/**
Contains **business logic** of the application.
- Validations, rules, and workflows
- Calls repositories
- Orchestrates actions across multiple layers

**Example:** `asset.service.js`, `token.service.js`

### **8. routes/**
Defines **API endpoints** and maps them to controllers.
- Organizes all HTTP routes in one place
- Can apply middleware per route

**Example:** `asset.routes.js`, `user.routes.js`

### **9. utils/**
Reusable helper functions.
- Password hashing
- JWT token generation
- File handling helpers
- Formatting functions

**Example:** `password.js`, `jwt.js`

### **10. tests/**
Automated tests for the application.
- Unit tests (services, utils)
- Integration tests (routes/controllers)
- Tools: Jest, Mocha, Supertest

### **11. uploads/**
Temporary storage for uploaded files.
- Asset images
- Valuation documents
- Can be replaced later with cloud storage (S3, Cloudinary)

## **Request Flow**

**Explanation:**
1. Client sends HTTP request
2. Route checks endpoint
3. Middleware validates/authenticates request
4. Controller handles the request
5. Service applies business logic
6. Repository performs database operations
7. Controller sends the response back to the client

## **Key Benefits**
- Clear separation of concerns
- Scalable and maintainable architecture
- Easy testing and debugging
- Modular and reusable components

## **Getting Started** Setup environment variables in .env

Run migrations:
1. Install dependencies:
```bash
npm install

Setup environment variables in .env

3. Run migrations:
npx sequelize-cli db:migrate

4. Start the server
npm run dev

