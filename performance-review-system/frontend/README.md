# 🎯 Employee Performance Review System

A comprehensive full-stack web application for managing employee performance reviews with role-based access control, feedback submission, and administrative management capabilities.

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Flutter](https://img.shields.io/badge/Flutter-3.0+-blue.svg)](https://flutter.dev/)
[![Node.js](https://img.shields.io/badge/Node.js-18+-green.svg)](https://nodejs.org/)
[![MySQL](https://img.shields.io/badge/MySQL-8.0+-orange.svg)](https://www.mysql.com/)

---

## 📋 Table of Contents

- [Features](#-features)
- [Tech Stack](#-tech-stack)
- [Architecture](#-architecture)
- [Prerequisites](#-prerequisites)
- [Installation](#-installation)
- [Usage](#-usage)
- [API Endpoints](#-api-endpoints)
- [Database Schema](#-database-schema)
- [Project Structure](#-project-structure)
- [Screenshots](#-screenshots)
- [Contributing](#-contributing)
- [License](#-license)

---

## ✨ Features

### 👨‍💼 Admin Dashboard
- ✅ **Employee Management**: Add, update, delete, and view employees
- ✅ **Performance Review Creation**: Create and manage performance reviews
- ✅ **Reviewer Assignment**: Assign employees to review other employees
- ✅ **Status Tracking**: Monitor review completion status
- ✅ **Analytics Dashboard**: View key metrics and statistics

### 👥 Employee Portal
- ✅ **Review Assignments**: View all assigned performance reviews
- ✅ **Feedback Submission**: Submit detailed feedback with star ratings (1-5)
- ✅ **Progress Tracking**: Track completed vs pending reviews
- ✅ **Intuitive Interface**: Simple and easy-to-use dashboard

---

## 🛠️ Tech Stack

### Frontend
- **Flutter Web** - Cross-platform UI framework
- **Dart** - Programming language
- **Material Design 3** - Modern UI components
- **HTTP Package** - REST API communication

### Backend
- **Node.js** - JavaScript runtime
- **Express.js** - Web application framework
- **MySQL2** - MySQL database driver
- **CORS** - Cross-origin resource sharing
- **Body-Parser** - Request body parsing middleware

### Database
- **MySQL 8.0+** - Relational database management system

---

## 🏗️ Architecture

```
┌─────────────────┐      REST API      ┌─────────────────┐      SQL      ┌──────────────┐
│   Flutter Web   │ ◄─────────────────► │   Node.js +     │ ◄────────────► │    MySQL     │
│    (Dart)       │   JSON over HTTP    │   Express       │   Connection   │   Database   │
└─────────────────┘                     └─────────────────┘      Pool      └──────────────┘
```

**Three-Tier Architecture:**
1. **Presentation Layer**: Flutter Web application
2. **Business Logic Layer**: Node.js REST API
3. **Data Layer**: MySQL database

---

## 📦 Prerequisites

Before you begin, ensure you have the following installed:

- **MySQL 8.0 or higher** - [Download](https://dev.mysql.com/downloads/mysql/)
- **Node.js 18 or higher** - [Download](https://nodejs.org/)
- **Flutter 3.0 or higher** - [Download](https://docs.flutter.dev/get-started/install)
- **VS Code** (recommended) - [Download](https://code.visualstudio.com/)

### Verify Installation

```bash
# Check MySQL
mysql --version

# Check Node.js
node --version
npm --version

# Check Flutter
flutter --version
flutter doctor
```

---

## 🚀 Installation

### 1. Clone the Repository

```bash
git clone https://github.com/yourusername/performance-review-system.git
cd performance-review-system
```

### 2. Setup Database

#### Start MySQL Service
- **Windows**: Services → MySQL80 → Start
- **Mac**: `brew services start mysql`
- **Linux**: `sudo systemctl start mysql`

#### Create Database and Tables
```bash
mysql -u root -p < backend/schema.sql
```

Or using MySQL Workbench:
1. Open MySQL Workbench
2. Connect to your local MySQL server
3. Open `backend/schema.sql`
4. Execute the script (⚡ icon)

#### Verify Database
```sql
USE performance_review;
SHOW TABLES;
SELECT * FROM employees;
-- Should show 4 demo employees
```

### 3. Setup Backend

```bash
cd backend

# Install dependencies
npm install

# Configure database connection
# Edit server.js line 15:
# password: 'your_mysql_password'

# Start server
npm start
```

**✅ Success**: You should see `Server running on http://localhost:3000`

### 4. Setup Frontend

Open a **new terminal** (keep backend running):

```bash
cd frontend

# Install dependencies
flutter pub get

# Run application
flutter run -d chrome
```

**✅ Success**: Chrome opens automatically with the login page

---

## 💻 Usage

### Demo Accounts

| Email | Role | Access Level |
|-------|------|--------------|
| `admin@company.com` | Admin | Full access to all features |
| `john@company.com` | Employee | View and submit reviews |
| `jane@company.com` | Employee | View and submit reviews |
| `bob@company.com` | Employee | View and submit reviews |

### Admin Workflow

1. **Login** with `admin@company.com`
2. **Overview Tab**: View system statistics
3. **Employees Tab**: 
   - Click "Add Employee" to create new employee
   - View all employees in the list
4. **Reviews Tab**: 
   - Click "Create Review" to start a new performance review
   - Select employee and enter details
   - Assign reviewers

### Employee Workflow

1. **Login** with employee email (e.g., `john@company.com`)
2. **View Assignments**: See all reviews you need to complete
3. **Submit Feedback**: 
   - Click "Submit Feedback" button
   - Write detailed feedback
   - Select rating (1-5 stars)
   - Submit

---

## 🔌 API Endpoints

### Employee Management

```http
GET    /api/employees           # List all employees
POST   /api/employees           # Create new employee
PUT    /api/employees/:id       # Update employee
DELETE /api/employees/:id       # Delete employee
```

### Review Management

```http
GET    /api/reviews             # List all reviews
GET    /api/reviews/:id         # Get review details
POST   /api/reviews             # Create new review
PUT    /api/reviews/:id         # Update review
POST   /api/reviews/:id/assign  # Assign reviewer to review
```

### Feedback & Assignments

```http
GET    /api/assignments/reviewer/:reviewerId  # Get assignments for reviewer
POST   /api/reviews/:id/feedback              # Submit feedback
GET    /api/reviews/:id/feedback              # Get feedback for review
```

### Health Check

```http
GET    /api/health              # Server health check
```

**Base URL**: `http://localhost:3000/api`

---

## 💾 Database Schema

### Tables

#### employees
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- name (VARCHAR(255), NOT NULL)
- email (VARCHAR(255), UNIQUE, NOT NULL)
- role (ENUM: 'admin', 'employee')
- created_at (TIMESTAMP)
```

#### reviews
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- employee_id (INT, FOREIGN KEY → employees.id)
- title (VARCHAR(255), NOT NULL)
- period (VARCHAR(100), NOT NULL)
- status (ENUM: 'pending', 'in_progress', 'completed')
- created_at (TIMESTAMP)
```

#### review_assignments
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- review_id (INT, FOREIGN KEY → reviews.id)
- reviewer_id (INT, FOREIGN KEY → employees.id)
- status (ENUM: 'pending', 'completed')
- created_at (TIMESTAMP)
- UNIQUE(review_id, reviewer_id)
```

#### feedback
```sql
- id (INT, PRIMARY KEY, AUTO_INCREMENT)
- assignment_id (INT, FOREIGN KEY → review_assignments.id)
- content (TEXT, NOT NULL)
- rating (INT, CHECK: 1-5)
- submitted_at (TIMESTAMP)
```

### Relationships

```
employees (1) ──── (N) reviews
employees (1) ──── (N) review_assignments
reviews (1) ──── (N) review_assignments
review_assignments (1) ──── (N) feedback
```

---

## 📁 Project Structure

```
performance-review-system/
│
├── backend/
│   ├── node_modules/              # Dependencies (auto-generated)
│   ├── package.json               # Node.js dependencies
│   ├── package-lock.json          # Dependency lock file
│   ├── server.js                  # Express server (12 endpoints)
│   └── schema.sql                 # Database schema + seed data
│
├── frontend/
│   ├── .dart_tool/                # Flutter tools (auto-generated)
│   ├── build/                     # Build output (auto-generated)
│   ├── lib/
│   │   ├── main.dart              # App entry point
│   │   ├── services/
│   │   │   └── api_service.dart   # HTTP client for API calls
│   │   └── screens/
│   │       ├── login_screen.dart         # Login UI
│   │       ├── admin_dashboard.dart      # Admin interface
│   │       └── employee_dashboard.dart   # Employee interface
│   ├── web/                       # Web assets (auto-generated)
│   ├── pubspec.yaml               # Flutter dependencies
│   └── pubspec.lock               # Dependency lock file
│
├── README.md                      # This file
├── SETUP_INSTRUCTIONS.md          # Detailed setup guide
└── QUICK_REFERENCE.md             # Quick reference guide
```

**Total Files Created**: 9 files
**Total Lines of Code**: ~1,500 lines

---

## 📸 Screenshots

### Login Screen
```
┌──────────────────────────────────┐
│      Performance Review          │
│           System                 │
│                                  │
│  ┌────────────────────────────┐ │
│  │  Email                     │ │
│  │  [input field]             │ │
│  └────────────────────────────┘ │
│                                  │
│  ┌────────────────────────────┐ │
│  │       [Login Button]       │ │
│  └────────────────────────────┘ │
│                                  │
│  Demo accounts:                  │
│  admin@company.com (Admin)       │
│  john@company.com (Employee)     │
└──────────────────────────────────┘
```

### Admin Dashboard
```
┌─────┬────────────────────────────────────────┐
│ >   │  Total Employees    Total Reviews     │
│Over │      [4]                [3]            │
│view │                                        │
│     │  Pending Reviews                       │
│Empl │      [2]                               │
│oyee │                                        │
│s    │  [Recent Activity List]                │
│     │                                        │
│Revi │                                        │
│ews  │                                        │
└─────┴────────────────────────────────────────┘
```

### Employee Dashboard
```
┌──────────────────────────────────────────────┐
│  My Review Assignments         [User] [⊗]   │
├──────────────────────────────────────────────┤
│  ┌────────────────────────────────────────┐ │
│  │ Q4 2024 Review         [Pending]       │ │
│  │ Employee: John Doe                     │ │
│  │ Period: 2024-Q4                        │ │
│  │ [Submit Feedback]                      │ │
│  └────────────────────────────────────────┘ │
│  ┌────────────────────────────────────────┐ │
│  │ Annual Review          [Completed]     │ │
│  │ Employee: Jane Smith                   │ │
│  │ Period: 2024-Annual                    │ │
│  └────────────────────────────────────────┘ │
└──────────────────────────────────────────────┘
```

---

## 🧪 Testing

### Backend API Tests

```bash
# Health check
curl http://localhost:3000/api/health

# Get employees
curl http://localhost:3000/api/employees

# Create employee
curl -X POST http://localhost:3000/api/employees \
  -H "Content-Type: application/json" \
  -d '{"name":"Test User","email":"test@company.com","role":"employee"}'
```

### Frontend Tests

1. Login as admin
2. Add a new employee
3. Create a review for that employee
4. Login as another employee
5. Submit feedback
6. Verify data in database

---

## 🐛 Troubleshooting

### Backend Issues

**Problem**: Backend won't start
```bash
# Solution: Check MySQL is running
mysql -u root -p

# Verify password in server.js line 15
# Restart: npm start
```

**Problem**: Database connection error
```sql
-- Solution: Update authentication method
ALTER USER 'root'@'localhost' 
IDENTIFIED WITH mysql_native_password 
BY 'your_password';
FLUSH PRIVILEGES;
```

### Frontend Issues

**Problem**: Blank screen in Chrome
```bash
# Solution: Check backend is running
curl http://localhost:3000/api/health

# Clear Flutter cache
flutter clean
flutter pub get
flutter run -d chrome
```

**Problem**: CORS error
```bash
# Solution: Ensure CORS is enabled in backend
# Check server.js has: app.use(cors());
# Restart backend: npm start
```

### Common Errors

| Error | Cause | Solution |
|-------|-------|----------|
| `ECONNREFUSED` | MySQL not running | Start MySQL service |
| `Port 3000 in use` | Another process using port | Kill process: `lsof -ti:3000 \| xargs kill -9` |
| `ER_BAD_DB_ERROR` | Database not created | Run schema.sql again |
| `404 Not Found` | Wrong API endpoint | Check API base URL |

---

## 🚀 Deployment

### Backend Deployment

**Recommended**: Heroku, AWS EC2, DigitalOcean

```bash
# Environment variables needed:
DB_HOST=your_mysql_host
DB_USER=your_mysql_user
DB_PASSWORD=your_mysql_password
DB_NAME=performance_review
PORT=3000
```

### Frontend Deployment

**Recommended**: Firebase Hosting, Netlify, Vercel

```bash
# Build for production
flutter build web

# Deploy build/ folder to hosting service
```

### Database Deployment

**Recommended**: AWS RDS, Google Cloud SQL, PlanetScale

---

## 🔒 Security Considerations

**⚠️ This is a demonstration project. For production use:**

- [ ] Implement JWT authentication
- [ ] Add password hashing (bcrypt)
- [ ] Use environment variables for secrets
- [ ] Implement rate limiting
- [ ] Add input validation & sanitization
- [ ] Enable HTTPS/TLS
- [ ] Implement CSRF protection
- [ ] Add XSS protection headers
- [ ] Set up database backups
- [ ] Implement logging and monitoring

---

## 🤝 Contributing

Contributions are welcome! Please follow these steps:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

### Code Style

- **Backend**: Follow [Airbnb JavaScript Style Guide](https://github.com/airbnb/javascript)
- **Frontend**: Follow [Effective Dart](https://dart.dev/guides/language/effective-dart)

---

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

```
MIT License

Copyright (c) 2024

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 👥 Authors

**Your Name**
- GitHub: [@yourusername](https://github.com/yourusername)
- LinkedIn: [Your Profile](https://linkedin.com/in/yourprofile)
- Email: your.email@example.com

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- Express.js community for the web framework
- MySQL for the reliable database
- Material Design for the beautiful UI components

---

## 📞 Support

For support, email your.email@example.com or open an issue in the GitHub repository.

---

## 🗺️ Roadmap

### Version 2.0 (Planned)
- [ ] Multi-language support
- [ ] Email notifications
- [ ] Advanced analytics dashboard
- [ ] Export reports (PDF/Excel)
- [ ] Mobile app versions (iOS/Android)
- [ ] Real-time updates (WebSocket)
- [ ] File attachment support
- [ ] Review templates
- [ ] Goal setting and tracking
- [ ] Performance improvement plans

---

## 📊 Project Stats

- **Lines of Code**: ~1,500
- **API Endpoints**: 12
- **Database Tables**: 4
- **Frontend Screens**: 3
- **Development Time**: 15-20 minutes (with all code provided)
- **Supported Platforms**: Web (Chrome, Firefox, Safari, Edge)

---

## 🎓 Learning Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Express.js Guide](https://expressjs.com/en/guide/routing.html)
- [MySQL Documentation](https://dev.mysql.com/doc/)
- [REST API Best Practices](https://restfulapi.net/)
- [Material Design Guidelines](https://material.io/design)

---

## 

---


---

## 📈 Version History

- **v1.0.0** (2024-12-02)
  - Initial release
  - Basic employee management
  - Performance review creation
  - Feedback submission system
  - Admin and employee dashboards

---

