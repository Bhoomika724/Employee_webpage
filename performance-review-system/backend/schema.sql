-- Create database
CREATE DATABASE IF NOT EXISTS performance_review;
USE performance_review;

-- Employees table
CREATE TABLE IF NOT EXISTS employees (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(255) NOT NULL,
  email VARCHAR(255) UNIQUE NOT NULL,
  role ENUM('admin', 'employee') DEFAULT 'employee',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Performance reviews table
CREATE TABLE IF NOT EXISTS reviews (
  id INT AUTO_INCREMENT PRIMARY KEY,
  employee_id INT NOT NULL,
  title VARCHAR(255) NOT NULL,
  period VARCHAR(100) NOT NULL,
  status ENUM('pending', 'in_progress', 'completed') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (employee_id) REFERENCES employees(id) ON DELETE CASCADE
);

-- Review assignments table
CREATE TABLE IF NOT EXISTS review_assignments (
  id INT AUTO_INCREMENT PRIMARY KEY,
  review_id INT NOT NULL,
  reviewer_id INT NOT NULL,
  status ENUM('pending', 'completed') DEFAULT 'pending',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (review_id) REFERENCES reviews(id) ON DELETE CASCADE,
  FOREIGN KEY (reviewer_id) REFERENCES employees(id) ON DELETE CASCADE,
  UNIQUE KEY unique_assignment (review_id, reviewer_id)
);

-- Feedback table
CREATE TABLE IF NOT EXISTS feedback (
  id INT AUTO_INCREMENT PRIMARY KEY,
  assignment_id INT NOT NULL,
  content TEXT NOT NULL,
  rating INT CHECK (rating BETWEEN 1 AND 5),
  submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (assignment_id) REFERENCES review_assignments(id) ON DELETE CASCADE
);

-- Insert sample data
INSERT INTO employees (name, email, role) VALUES
('Admin User', 'admin@company.com', 'admin'),
('John Doe', 'john@company.com', 'employee'),
('Jane Smith', 'jane@company.com', 'employee'),
('Bob Johnson', 'bob@company.com', 'employee');

INSERT INTO reviews (employee_id, title, period, status) VALUES
(2, 'Q4 2024 Performance Review', '2024-Q4', 'in_progress'),
(3, 'Annual Review 2024', '2024-Annual', 'pending'),
(4, 'Q4 2024 Performance Review', '2024-Q4', 'pending');

INSERT INTO review_assignments (review_id, reviewer_id, status) VALUES
(1, 3, 'pending'),
(1, 4, 'pending'),
(2, 2, 'pending'),
(3, 2, 'pending');