@echo off
setlocal
cd /d "%~dp0"
rem Compiles the project and runs the logic checks. No MySQL server is needed for these checks.
if not exist "target\classes" mkdir "target\classes"
if not exist "target\test-classes" mkdir "target\test-classes"
javac --release 17 -encoding UTF-8 -cp "lib\mysql-connector-j-9.3.0.jar" -d "target\classes" ^
  src\main\java\com\library\*.java src\main\java\com\library\model\*.java src\main\java\com\library\dao\*.java ^
  src\main\java\com\library\db\*.java src\main\java\com\library\service\*.java src\main\java\com\library\util\*.java ^
  src\main\java\com\library\ui\*.java
if errorlevel 1 exit /b 1
javac --release 17 -encoding UTF-8 -cp "target\classes" -d "target\test-classes" src\test\java\com\library\LogicTests.java
if errorlevel 1 exit /b 1
java -cp "target\classes;target\test-classes;lib\mysql-connector-j-9.3.0.jar" com.library.LogicTests
