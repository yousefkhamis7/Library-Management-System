-- Library Management System
-- MySQL 8 schema for the BOOKS, USERS, and BORROWING tables.
--
-- How to run:
--   mysql -u root -p < database.sql
-- or open this file in MySQL Workbench and execute it.
--
-- Running this script again is safe: existing tables are left in place.
-- It does NOT change tables that already exist. If your library_db was created by an
-- older version (USERS without FirstName, LastName, Phone), run
-- migration_001_user_profile.sql once. The Java application also applies the same
-- migration automatically at login, so running either one is enough.
-- To start over, drop the database first:
--   DROP DATABASE library_db;

CREATE DATABASE IF NOT EXISTS library_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE library_db;

-- Library members and staff who can log in.
-- Username, PasswordHash, and Role support the login requirement.
-- Passwords are never stored as plain text. The application stores a PBKDF2 hash (random salt, 65,536 iterations).
CREATE TABLE IF NOT EXISTS USERS (
  UserID INT NOT NULL AUTO_INCREMENT,
  Name VARCHAR(100) NOT NULL,                 -- full name, kept as "FirstName LastName"
  FirstName VARCHAR(50) NOT NULL DEFAULT '',
  LastName VARCHAR(50) NOT NULL DEFAULT '',
  Email VARCHAR(150) NOT NULL,
  Username VARCHAR(50) NOT NULL,
  Phone VARCHAR(20) NULL,                     -- text, e.g. '+201097438626' (never a number)
  PasswordHash VARCHAR(255) NOT NULL,
  Role VARCHAR(20) NOT NULL DEFAULT 'USER',
  PRIMARY KEY (UserID),
  CONSTRAINT uk_users_email UNIQUE (Email),
  CONSTRAINT uk_users_username UNIQUE (Username),
  CONSTRAINT chk_users_role CHECK (Role IN ('ADMIN', 'USER'))
) ENGINE=InnoDB;

-- Books that can be searched and borrowed.
-- Availability is TRUE when the book is on the shelf and FALSE while it is borrowed.
CREATE TABLE IF NOT EXISTS BOOKS (
  BookID INT NOT NULL AUTO_INCREMENT,
  Title VARCHAR(500) NOT NULL,
  Author VARCHAR(150) NOT NULL,
  Availability BOOLEAN NOT NULL DEFAULT TRUE,
  PRIMARY KEY (BookID),
  INDEX idx_books_title (Title),
  INDEX idx_books_author (Author)
) ENGINE=InnoDB;

-- One row is one lending of one book to one user.
-- ReturnDate stays NULL until the book comes back.
-- A book or user cannot be deleted while a borrowing row still points to it.
CREATE TABLE IF NOT EXISTS BORROWING (
  BorrowID INT NOT NULL AUTO_INCREMENT,
  BookID INT NOT NULL,
  UserID INT NOT NULL,
  BorrowDate DATE NOT NULL,
  ReturnDate DATE NULL,
  PRIMARY KEY (BorrowID),
  INDEX idx_borrowing_book (BookID),
  INDEX idx_borrowing_user (UserID),
  CONSTRAINT fk_borrowing_book
    FOREIGN KEY (BookID) REFERENCES BOOKS (BookID)
    ON UPDATE CASCADE
    ON DELETE RESTRICT,
  CONSTRAINT fk_borrowing_user
    FOREIGN KEY (UserID) REFERENCES USERS (UserID)
    ON UPDATE CASCADE
    ON DELETE RESTRICT
) ENGINE=InnoDB;

-- Demo accounts and sample books are inserted by the application
-- the first time it connects to an empty USERS table.
--   Administrator : admin   / Admin@123
--   Library user  : student / Student@123
--
-- The Java application also creates this database and these tables
-- on first login if they are missing. Keep this script for MySQL Workbench
-- and for anyone who prefers to set up the schema before running the program.
