# Library Management System

A Java desktop application for a university library. Staff and students sign in, search the catalog, and record which books are borrowed or returned. Book, user, and borrowing data is stored in MySQL, so it remains after the application is closed.

## Main features

- Sign in as an administrator or a library user. Passwords are stored as PBKDF2 hashes.
- Administrators add, edit, delete, and search books, and they create, edit, delete, and search user accounts (first and last name, email, username, phone, role).
- A username is suggested from the first and last name (`yousef.khamis`, then `yousef.khamis2` if taken) and can be edited.
- Administrators can create more administrator accounts and reset a user's password as a separate action.
- Anyone who is signed in can search books by title, author, or Book ID and check availability.
- A library user can borrow an available book and later return it. An unavailable book cannot be borrowed.
- Administrators assign a book to a user and can mark it returned.
- Borrowing and returning update the book and the borrowing record in one database transaction.
- The dashboard shows catalog totals and the latest borrowing records.

## Technologies

- Java 17 or newer (compiled with `--release 17`)
- Java Swing
- MySQL 8
- JDBC (`mysql-connector-j` 9.3.0)
- Maven (optional)

## Project structure

```
Library Management System/
├── database.sql
├── pom.xml
├── run.bat
├── README.md
├── PROJECT_DOCUMENTATION.md
├── lib/mysql-connector-j-9.3.0.jar
└── src/main/
    ├── java/com/library/
    │   ├── Main.java                 Application entry point
    │   ├── LibraryException.java     Messages shown to the user
    │   ├── model/                    Book, User, BorrowRecord, DashboardStats
    │   ├── dao/                      SQL for BOOKS, USERS, and BORROWING
    │   ├── db/                       Connection settings, schema bootstrap, sample data
    │   ├── service/                  Validation and borrowing rules
    │   ├── util/                     Password hashing and field checks
    │   └── ui/                       Swing screens
    └── resources/database.properties
```

## Installation requirements

1. **JDK 17 or newer** — confirm with `java -version` and `javac -version`.
2. **MySQL Server 8** — running on `localhost` port `3306`.
3. **Apache Maven** is optional. This folder already includes the JDBC driver and `run.bat`.

### Installing MySQL on Windows (required before login)

MySQL is not bundled with the project. Install it once on the demonstration PC:

1. Download MySQL Installer for Windows from https://dev.mysql.com/downloads/installer/
2. Install **MySQL Server 8**. During setup:
   - Port: `3306`
   - Authentication: MySQL native password is easiest for this project
   - Remember the root password
3. Start the MySQL Windows service (it usually starts automatically).
4. Edit `src/main/resources/database.properties` if the root password is not empty.

XAMPP or WAMP also work if MySQL/MariaDB listens on port `3306`.

## Database setup

You can use either method.

### Option A — Let the application create the schema

Start MySQL, then run the program and click **Log in**. The first successful connection creates `library_db`, the three tables, and the demo accounts.

### Option B — Run the SQL script

```bat
mysql -u root -p < database.sql
```

If `mysql` is not on your PATH, open MySQL Workbench, connect to the server, and execute `database.sql`.

The script creates the database `library_db` and the tables `BOOKS`, `USERS`, and `BORROWING`. Running it again does not delete existing data.

Demo accounts (inserted when `USERS` is empty):

| Role | Username | Password |
| --- | --- | --- |
| Administrator | `admin` | `Admin@123` |
| Library user | `student` | `Student@123` |

## Database connection

Edit `src/main/resources/database.properties` to match your own MySQL account. `src/main/resources/database.properties.example` shows the format. Do not share the real file or paste its password into documents:

```properties
db.host=localhost
db.port=3306
db.name=library_db
db.user=root
db.password=
```

Copy the file to `target\classes\` after you change it, or run `run.bat` again so the copy is updated.

## How to run

Maven is not required. From this project folder:

```bat
run.bat
```

Or double-click `run.bat`. A JDK must be installed (`javac -version`).

If Maven is installed:

```bat
mvn compile exec:java
```

Sign in with `admin` / `Admin@123` or `student` / `Student@123`.

The login button connects to MySQL. Start the MySQL service first. If the connection fails, the login window stays open and shows the reason.

## Role permissions

| Action | Administrator | Library User |
| --- | --- | --- |
| Search books, check availability | Yes | Yes |
| Add, edit, delete books | Yes | No |
| Open Users screen; add, edit, delete users | Yes | No |
| Assign or change a role; create other administrators | Yes | No |
| Reset another user's password | Yes | No |
| Borrow a book | For any user (Borrowing screen) | For their own account only |
| Return a book | Any open loan | Only their own loans |
| View borrowing history | All records | Only their own records |

These rules are enforced in the service layer, not only by hiding buttons. Every protected call re-reads the signed-in account's role from the database, so a student cannot become an administrator by changing anything on screen, and a demoted administrator loses access immediately. New accounts default to **Library User**.

## User management

- **Add User:** First name, Last name, Email, Username, Phone (optional), Role, Password and Confirm password. Both name fields are required (blank or whitespace-only values are rejected). Email must be valid and unique. The username is unique, 3 to 30 characters of lower-case letters, digits, dots, or underscores. A mismatch shows **"Passwords do not match"**, and nothing is saved until validation passes.
- **Username suggestion:** filled in automatically while you type the names. Once you type your own username the suggestion stops overwriting it; clear the box or press **Suggest** to switch the automatic suggestion back on. Names written only in Arabic (no Latin letters) suggest `user`, `user2`, ... and can be edited.
- **Phone:** the country code (`+20`, Egypt) is shown separately from the 10-digit number. Only digits are accepted. It is stored as text in one value such as `+201097438626`. More country codes can be added in `CountryCodes.java`.
- **Password rules:** at least 8 characters with an upper-case letter, a lower-case letter, and a number. Passwords are stored only as salted PBKDF2 hashes. Use **Show passwords** to reveal what you typed.
- **Edit User:** changes names, email, username, phone, and role. It never touches the password. Use **Reset Password** (separate button, with confirmation) to change one.
- Deleting a user who still has borrowing records is refused by the database (the history is preserved).

## Upgrading an existing database

Nothing needs to be done by hand: the first login after upgrading adds the `FirstName`, `LastName`, and `Phone` columns, copies existing names into first and last name (the first word becomes the first name, the rest the last name), and widens `BOOKS.Title` to 500 characters. No rows are deleted or renumbered. The same steps are in `migration_001_user_profile.sql` if you prefer to run them in MySQL Workbench (back up first).

## Why a new user can get ID 4 instead of 3

MySQL InnoDB never hands an `AUTO_INCREMENT` number out twice. A number is used up even when the row is later deleted, when the insert fails (for example a duplicate username or email), or when a transaction is rolled back. If a user was deleted or an earlier "add user" attempt was rejected, the next successful user gets the next unused number, so ID 3 is skipped. This is normal and harmless; IDs are identifiers, not a count, and they are never renumbered. To see what happened in your database run `SELECT UserID, Username FROM USERS;` and `SELECT AUTO_INCREMENT FROM information_schema.TABLES WHERE TABLE_SCHEMA='library_db' AND TABLE_NAME='USERS';`. The application now checks for an existing username or email before inserting, so rejected duplicates no longer use up IDs in normal use.

## Checks that do not need MySQL

```bat
run-tests.bat
```

This compiles the project and runs `LogicTests`, which checks validation, username suggestion, password hashing, role enforcement, and book-title rules against in-memory stand-ins for the database layer. Database SQL, the migration, and borrowing transactions are not covered by it and must be tried against a real MySQL server.

## Running on another Windows computer

1. Install a JDK (17 or newer) and MySQL Server 8, and start the MySQL service.
2. Copy the whole project folder to the new computer.
3. Copy `src\main\resources\database.properties.example` to `database.properties` in the same folder (if it is not already there) and enter that computer's MySQL user and password.
4. Double-click `run.bat`. It compiles the code, copies the settings, and starts the program.
5. Sign in with a demo account below, or create your own administrator from the Users screen.
