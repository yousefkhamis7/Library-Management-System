# Library Management System

## Project Name

Library Management System

## Project Aim & Services

The aim is a desktop application that organizes library books and makes searching and borrowing easier.

Services:

- Register books with a title, an author, and an availability flag.
- Register library users with a first name, last name, email, optional phone number, username, and role so they can sign in.
- Search the catalog and check whether a book is available.
- Record a borrowing with the book, the user, the borrow date, and the return date.
- Return a book and mark it available again.
- Keep administrator actions separate from library-user actions.

## Brief Overview

The program is a Java Swing application. `Main` opens the login window. After a correct username and password, `MainFrame` shows the dashboard and the screens that match the signed-in role.

Each screen calls a service class. The service checks the input, then a DAO class runs a prepared SQL statement through JDBC. MySQL stores the rows. Closing the window does not erase them.

Borrowing and returning use one database transaction. The borrowing row and the book's availability are updated together. If either step fails, both are rolled back.

## Database Diagram

`USERS` and `BOOKS` each connect to many `BORROWING` rows. A borrowing row cannot exist without both a book and a user. A book or user that still appears in `BORROWING` cannot be deleted.

```mermaid
erDiagram
    USERS ||--o{ BORROWING : "UserID"
    BOOKS ||--o{ BORROWING : "BookID"

    USERS {
        int UserID PK
        string Name "full name"
        string FirstName
        string LastName
        string Email "unique"
        string Username "unique"
        string Phone "VARCHAR, e.g. +201097438626"
        string PasswordHash "PBKDF2"
        string Role "ADMIN or USER"
    }

    BOOKS {
        int BookID PK
        string Title
        string Author
        boolean Availability
    }

    BORROWING {
        int BorrowID PK
        int BookID FK
        int UserID FK
        date BorrowDate
        date ReturnDate
    }
```

Relationship summary:

| From | To | Relationship |
| --- | --- | --- |
| USERS.UserID | BORROWING.UserID | One user, many borrowing records |
| BOOKS.BookID | BORROWING.BookID | One book, many borrowing records over time |

`ReturnDate` is empty while the book is still out. `Availability` on `BOOKS` is false for that same period.

The assignment's three columns for a user are `UserID`, `Name`, and `Email`. The table also stores `FirstName`, `LastName`, `Phone`, `Username`, `PasswordHash`, and `Role`. `Name` is kept as "FirstName LastName" so the borrowing screens and older queries keep working. `Phone` is text, never a number, so a leading zero or a `+` is not lost.

## Additional Elements

- Login screen with administrator and library-user roles.
- Password hashing with PBKDF2 and a random salt.
- Confirmation before a book, user, borrow, or return is committed or deleted.
- Validation for required fields, names, email addresses, unique usernames and emails, 10-digit phone numbers, password strength and confirmation, and positive IDs.
- Automatic username suggestion that never overwrites a username the administrator typed.
- Service-level role checks that re-read the account's role from the database on every protected call.
- Automatic, repeatable database migration (`migration_001_user_profile.sql` has the same steps) that keeps all existing rows.
- Sample books and the two demo accounts, inserted only when `USERS` is empty.
- Automatic creation of `library_db` and the three tables on first login if they are missing.
- Clear messages when MySQL is stopped, the database is missing, or a duplicate email or username is saved.

## Explanation of the main application components

| Package | Responsibility |
| --- | --- |
| `com.library` | Starts the application and defines `LibraryException`. |
| `com.library.model` | `Book`, `User`, `BorrowRecord`, and `DashboardStats`. These classes hold data. They do not talk to MySQL. |
| `com.library.dao` | `BookDao`, `UserDao`, and `BorrowDao`. Each one runs SQL for one table. |
| `com.library.db` | Reads `database.properties`, opens a JDBC connection, creates the schema if needed, translates SQL errors, and seeds demo data. |
| `com.library.service` | Login, book rules, user rules, borrowing transactions, and dashboard counts. |
| `com.library.util` | `PasswordUtil` hashes passwords. `Validators` checks fields before a save. |
| `com.library.ui` | Swing screens: login, dashboard, books, add/edit book, users, borrowing, search, and borrowing history. |

Screen map:

1. Login — `LoginFrame`
2. Main dashboard — `MainFrame` and `DashboardPanel`
3. Books management — `BookManagementPanel` (administrator)
4. Add/Edit book — `BookFormDialog`
5. Users management — `UserManagementPanel` (administrator)
6. Borrowing management — `BorrowManagementPanel` (administrator)
7. Book search — `BookSearchPanel`
8. Borrowing history — `BorrowHistoryPanel`

A library user can search books, check availability, borrow an available book, view their own history, and return a book they borrowed. The Books, Users, and Borrowing administration screens are not placed in that user's sidebar. The service methods reject the same actions if they are called without an administrator.

## Feature checklist (assignment)

| Requirement | Where it is implemented |
| --- | --- |
| Add new books | Books → Add (`BookService.add`) |
| Display all registered books | Books / Search → Show All |
| Search books by ID | Books and Search (field Book ID) |
| Update book information | Books → Edit |
| Delete books | Books → Delete (blocked if borrowing rows exist) |
| Check book availability | Check Availability button; Availability column |
| Manage library users | Users screen (administrator) |
| Borrow available books | Search (library user) or Borrowing (administrator) |
| Return borrowed books | My Borrowing (library user) or Borrowing (administrator) |
| Record borrow and return dates | `BORROWING.BorrowDate` and `ReturnDate` |
| Prevent borrowing unavailable books | `BorrowService.borrow` |
| Login with username and password | `LoginFrame` / `AuthService` |
| Administrator and library-user roles | `USERS.Role` |
| Role-based permissions | Sidebar + service `requireAdmin` checks |

## Installation

1. Install JDK 17 or newer.
2. Install MySQL Server 8 and start the service on port `3306`.
3. Set `db.user` and `db.password` in `src/main/resources/database.properties`.
4. Optional: run `database.sql` in MySQL Workbench.
5. Run `run.bat` from the project folder.

Maven is optional. The JDBC driver is already in `lib/mysql-connector-j-9.3.0.jar`.

## How to run

```bat
run.bat
```

Sign in with the demo accounts (checked in `DatabaseInitializer`, which creates them when `USERS` is empty):

- Administrator: `admin` / `Admin@123`
- Library user: `student` / `Student@123` (shown as Sara Ahmed)

The login screen also displays these two demo accounts. Remove the demo hint and change both passwords before using the system outside a classroom.

If MySQL is not running, login shows an error and the window stays open.

## Project structure

```
src/main/java/com/library/
  Main.java
  model, dao, db, service, util, ui
src/main/resources/database.properties
database.sql
pom.xml
run.bat
```

## Permissions

| Capability | Administrator | Library User |
| --- | --- | --- |
| Search and check availability | Yes | Yes |
| Manage books | Yes | No |
| Manage users, assign roles, reset passwords | Yes | No |
| Borrow | For any user | Own account only |
| Return | Any loan | Own loans only |
| Borrowing history | All | Own only |

Enforcement lives in `UserService`, `BookService`, and `BorrowService` through `Authorization`, which re-reads the caller's role from the database. The screens only hide what the caller may not use.

## Security notes

- Passwords: PBKDF2-HMAC-SHA256, random 16-byte salt, 65,536 iterations. BCrypt was not added because it needs an extra library; the existing format is a recognised secure hash and keeps the demo accounts working.
- All SQL uses `PreparedStatement`. Database error text shown to users is generic; technical detail goes only to the console.
- `database.properties` holds the MySQL password. Keep it private; `database.properties.example` is the shareable template and `.gitignore` excludes the real file.

## Testing

`run-tests.bat` runs `LogicTests` (no database needed). It covers validators, username suggestion, hashing, user add/edit/reset, role enforcement, and book-title handling. Borrow/return transactions, SQL statements, and the migration require a MySQL server and must be checked against a real MySQL server by running the application.
