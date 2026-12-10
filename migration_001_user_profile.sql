-- Migration 001: user profile fields and longer book titles.
--
-- Safe to run more than once. It only ADDS columns, copies existing names into the new
-- columns, and widens BOOKS.Title. It never drops tables, deletes rows, renumbers IDs,
-- or resets AUTO_INCREMENT. The Java application runs the same steps automatically at login.
--
-- Back up first if the data matters:  mysqldump -u root -p library_db > backup.sql
-- Run with:                           mysql -u root -p < migration_001_user_profile.sql

USE library_db;

-- 1. USERS.FirstName
SET @sql = IF((SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'USERS' AND COLUMN_NAME = 'FirstName') = 0,
              'ALTER TABLE USERS ADD COLUMN FirstName VARCHAR(50) NOT NULL DEFAULT \'\' AFTER Name',
              'SELECT 1');
PREPARE step FROM @sql; EXECUTE step; DEALLOCATE PREPARE step;

-- 2. USERS.LastName
SET @sql = IF((SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'USERS' AND COLUMN_NAME = 'LastName') = 0,
              'ALTER TABLE USERS ADD COLUMN LastName VARCHAR(50) NOT NULL DEFAULT \'\' AFTER FirstName',
              'SELECT 1');
PREPARE step FROM @sql; EXECUTE step; DEALLOCATE PREPARE step;

-- 3. USERS.Phone (VARCHAR so leading zeros and the + sign are kept)
SET @sql = IF((SELECT COUNT(*) FROM INFORMATION_SCHEMA.COLUMNS
               WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'USERS' AND COLUMN_NAME = 'Phone') = 0,
              'ALTER TABLE USERS ADD COLUMN Phone VARCHAR(20) NULL AFTER Username',
              'SELECT 1');
PREPARE step FROM @sql; EXECUTE step; DEALLOCATE PREPARE step;

-- 4. Split the existing single Name value. Only rows that have not been split yet are touched.
--    "Sara Ahmed" -> Sara / Ahmed.  "Mary Jane Smith" -> Mary / Jane Smith.
--    A one-word name keeps an empty LastName; an administrator completes it in Edit User.
--    The Name column is not changed.
UPDATE USERS
SET FirstName = LEFT(SUBSTRING_INDEX(TRIM(Name), ' ', 1), 50),
    LastName  = LEFT(IF(LOCATE(' ', TRIM(Name)) = 0, '',
                        TRIM(SUBSTRING(TRIM(Name), LOCATE(' ', TRIM(Name)) + 1))), 50)
WHERE FirstName = '';

-- 5. Allow long book titles (widening only; no data is changed).
ALTER TABLE BOOKS MODIFY COLUMN Title VARCHAR(500) NOT NULL;

-- Check the result:
-- SELECT UserID, Name, FirstName, LastName, Email, Username, Phone, Role FROM USERS;
