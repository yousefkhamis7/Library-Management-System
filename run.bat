@echo off
setlocal
cd /d "%~dp0"
if not exist "target\classes" mkdir "target\classes"

rem Relative paths are required because this project folder name contains spaces.
javac --release 17 -encoding UTF-8 -cp "lib\mysql-connector-j-9.3.0.jar" -d "target\classes" ^
  src\main\java\com\library\*.java ^
  src\main\java\com\library\model\*.java ^
  src\main\java\com\library\dao\*.java ^
  src\main\java\com\library\db\*.java ^
  src\main\java\com\library\service\*.java ^
  src\main\java\com\library\util\*.java ^
  src\main\java\com\library\ui\*.java
if errorlevel 1 (
  echo Compilation failed.
  exit /b 1
)
copy /Y "src\main\resources\database.properties" "target\classes\" >nul
java -cp "target\classes;lib\mysql-connector-j-9.3.0.jar" com.library.Main
