-- Library Management System Database
-- Created by: Database Administrator
-- Date: 2025-09-23

-- Create the database
CREATE DATABASE IF NOT EXISTS library_management_system;
USE library_management_system;

-- Members table: Stores library member information
CREATE TABLE members (
    member_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    address TEXT,
    membership_type ENUM('Student', 'Faculty', 'Public') NOT NULL DEFAULT 'Public',
    membership_status ENUM('Active', 'Suspended', 'Expired') NOT NULL DEFAULT 'Active',
    date_joined DATE NOT NULL,
    expiry_date DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Authors table: Stores author information
CREATE TABLE authors (
    author_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    nationality VARCHAR(50),
    birth_year YEAR,
    biography TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Publishers table: Stores publisher information
CREATE TABLE publishers (
    publisher_id INT AUTO_INCREMENT PRIMARY KEY,
    publisher_name VARCHAR(100) UNIQUE NOT NULL,
    contact_email VARCHAR(100),
    phone VARCHAR(20),
    address TEXT,
    website VARCHAR(200),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Categories table: Stores book categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(50) UNIQUE NOT NULL,
    description TEXT,
    parent_category_id INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (parent_category_id) REFERENCES categories(category_id) ON DELETE SET NULL
);

-- Books table: Stores book information
CREATE TABLE books (
    book_id INT AUTO_INCREMENT PRIMARY KEY,
    isbn VARCHAR(20) UNIQUE NOT NULL,
    title VARCHAR(200) NOT NULL,
    edition VARCHAR(20),
    publication_year YEAR,
    publisher_id INT NOT NULL,
    category_id INT NOT NULL,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    language VARCHAR(30) DEFAULT 'English',
    page_count INT,
    description TEXT,
    location VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id) ON DELETE RESTRICT,
    FOREIGN KEY (category_id) REFERENCES categories(category_id) ON DELETE RESTRICT
);

-- Book-Authors junction table: Many-to-Many relationship between books and authors
CREATE TABLE book_authors (
    book_id INT NOT NULL,
    author_id INT NOT NULL,
    PRIMARY KEY (book_id, author_id),
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (author_id) REFERENCES authors(author_id) ON DELETE CASCADE
);

-- Loans table: Tracks book borrowing transactions
CREATE TABLE loans (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    loan_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    status ENUM('Active', 'Returned', 'Overdue') NOT NULL DEFAULT 'Active',
    renewal_count INT DEFAULT 0,
    fine_amount DECIMAL(8,2) DEFAULT 0.00,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE RESTRICT,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE RESTRICT,
    INDEX idx_member_status (member_id, status),
    INDEX idx_due_date (due_date)
);

-- Reservations table: Tracks book reservations
CREATE TABLE reservations (
    reservation_id INT AUTO_INCREMENT PRIMARY KEY,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    reservation_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status ENUM('Pending', 'Fulfilled', 'Cancelled') NOT NULL DEFAULT 'Pending',
    expiry_date DATE NOT NULL,
    notification_sent BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (book_id) REFERENCES books(book_id) ON DELETE CASCADE,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    UNIQUE KEY unique_active_reservation (book_id, member_id, status)
);

-- Fines table: Tracks financial penalties
CREATE TABLE fines (
    fine_id INT AUTO_INCREMENT PRIMARY KEY,
    member_id INT NOT NULL,
    loan_id INT NULL,
    amount DECIMAL(8,2) NOT NULL,
    reason ENUM('Overdue', 'Damage', 'Lost') NOT NULL,
    status ENUM('Pending', 'Paid', 'Waived') NOT NULL DEFAULT 'Pending',
    issue_date DATE NOT NULL,
    paid_date DATE NULL,
    description TEXT,
    FOREIGN KEY (member_id) REFERENCES members(member_id) ON DELETE CASCADE,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id) ON DELETE SET NULL
);

-- Staff table: Library staff members
CREATE TABLE staff (
    staff_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(20),
    role ENUM('Librarian', 'Assistant', 'Admin') NOT NULL DEFAULT 'Assistant',
    department VARCHAR(50),
    hire_date DATE NOT NULL,
    status ENUM('Active', 'Inactive') NOT NULL DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Audit_log table: Tracks important system events
CREATE TABLE audit_log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    action_type ENUM('INSERT', 'UPDATE', 'DELETE') NOT NULL,
    table_name VARCHAR(50) NOT NULL,
    record_id INT NOT NULL,
    old_values JSON,
    new_values JSON,
    staff_id INT NULL,
    action_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id) ON DELETE SET NULL
);

-- Create indexes for better performance
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_books_isbn ON books(isbn);
CREATE INDEX idx_members_email ON members(email);
CREATE INDEX idx_loans_dates ON loans(loan_date, due_date, return_date);
CREATE INDEX idx_fines_status ON fines(status);
CREATE INDEX idx_reservations_status ON reservations(status);

-- Insert sample data

-- Insert sample publishers
INSERT INTO publishers (publisher_name, contact_email, phone, address, website) VALUES
('Penguin Random House', 'contact@penguinrandomhouse.com', '+1-555-0101', '1745 Broadway, New York, NY 10019', 'https://www.penguinrandomhouse.com'),
('HarperCollins', 'info@harpercollins.com', '+1-555-0102', '195 Broadway, New York, NY 10007', 'https://www.harpercollins.com'),
('Simon & Schuster', 'contact@simonandschuster.com', '+1-555-0103', '1230 Avenue of the Americas, New York, NY 10020', 'https://www.simonandschuster.com');

-- Insert sample categories
INSERT INTO categories (category_name, description, parent_category_id) VALUES
('Fiction', 'Imaginative literature', NULL),
('Non-Fiction', 'Factual literature', NULL),
('Science Fiction', 'Fiction based on imagined future scientific or technological advances', 1),
('Fantasy', 'Fiction involving magical or supernatural elements', 1),
('Biography', 'Accounts of peoples lives', 2),
('Technology', 'Books about technology and computing', 2);

-- Insert sample authors
INSERT INTO authors (first_name, last_name, nationality, birth_year) VALUES
('George', 'Orwell', 'British', 1903),
('J.K.', 'Rowling', 'British', 1965),
('Isaac', 'Asimov', 'American', 1920),
('Walter', 'Isaacson', 'American', 1952),
('Andy', 'Weir', 'American', 1972);

-- Insert sample books
INSERT INTO books (isbn, title, edition, publication_year, publisher_id, category_id, total_copies, available_copies, language, page_count, description) VALUES
('978-0451524935', '1984', '1st', 1949, 1, 1, 5, 5, 'English', 328, 'A dystopian social science fiction novel'),
('978-0439554930', 'Harry Potter and the Sorcerer''s Stone', '1st', 1997, 2, 4, 3, 3, 'English', 309, 'The first novel in the Harry Potter series'),
('978-0553293357', 'Foundation', '1st', 1951, 1, 3, 4, 4, 'English', 255, 'First book in the Foundation series'),
('978-1501127625', 'Steve Jobs', '1st', 2011, 3, 5, 2, 2, 'English', 656, 'Biography of Steve Jobs'),
('978-0553418026', 'The Martian', '1st', 2014, 2, 3, 3, 3, 'English', 369, 'Science fiction novel about an astronaut stranded on Mars');

-- Link books to authors
INSERT INTO book_authors (book_id, author_id) VALUES
(1, 1),
(2, 2),
(3, 3),
(4, 4),
(5, 5);

-- Insert sample members
INSERT INTO members (first_name, last_name, email, phone, address, membership_type, membership_status, date_joined, expiry_date) VALUES
('John', 'Smith', 'john.smith@email.com', '+1-555-1001', '123 Main St, Anytown, USA', 'Student', 'Active', '2023-01-15', '2024-12-31'),
('Sarah', 'Johnson', 'sarah.johnson@email.com', '+1-555-1002', '456 Oak Ave, Somewhere, USA', 'Faculty', 'Active', '2022-06-20', '2024-12-31'),
('Michael', 'Brown', 'michael.brown@email.com', '+1-555-1003', '789 Pine Rd, Nowhere, USA', 'Public', 'Active', '2023-03-10', '2024-12-31');

-- Insert sample staff
INSERT INTO staff (first_name, last_name, email, phone, role, department, hire_date, status) VALUES
('Alice', 'Wilson', 'alice.wilson@library.edu', '+1-555-2001', 'Librarian', 'Circulation', '2020-01-15', 'Active'),
('Bob', 'Davis', 'bob.davis@library.edu', '+1-555-2002', 'Assistant', 'Technical Services', '2021-03-20', 'Active');

-- Display confirmation message
SELECT 'Library Management System database created successfully!' AS message;