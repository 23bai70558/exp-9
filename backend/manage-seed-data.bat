@echo off
REM User Seed Data Management Script for Windows
REM This script helps manage user seed data

setlocal enabledelayedexpansion

set "SCRIPT_DIR=%~dp0"
set "SEED_FILE=%SCRIPT_DIR%src\main\resources\seed-data\users.json"
set "BACKUP_DIR=%SCRIPT_DIR%.seed-backups"

if not exist "%BACKUP_DIR%" mkdir "%BACKUP_DIR%"

:menu
cls
echo.
echo ========================================
echo   RBAC User Seed Data Manager
echo ========================================
echo.
echo 1. View current seed users
echo 2. Add new seed user
echo 3. Reset to default seed data
echo 4. Backup seed data
echo 5. Restore from backup
echo 6. Edit seed file manually
echo 7. Exit
echo.
set /p choice="Enter your choice (1-7): "

if "%choice%"=="1" goto view
if "%choice%"=="2" goto add
if "%choice%"=="3" goto reset
if "%choice%"=="4" goto backup
if "%choice%"=="5" goto restore
if "%choice%"=="6" goto edit
if "%choice%"=="7" goto exit

echo Invalid choice. Please try again.
timeout /t 2 /nobreak
goto menu

:view
cls
echo.
echo Current Seed Users:
echo =====================================
if exist "%SEED_FILE%" (
    type "%SEED_FILE%"
) else (
    echo Seed file not found!
)
echo.
pause
goto menu

:add
cls
echo.
echo Add New Seed User
echo =====================================
set /p username="Enter username: "
set /p password="Enter password: "
set /p roles="Enter roles (comma-separated, e.g., ROLE_USER,ROLE_ADMIN): "

echo.
echo Username: %username%
echo Password: %password%
echo Roles: %roles%
set /p confirm="Is this correct? (y/n): "

if /i "%confirm%"=="y" (
    echo.
    echo User entry template:
    echo {
    echo   "username": "%username%",
    echo   "password": "%password%",
    echo   "roles": ["%roles:,=", "%"]
    echo }
    echo.
    echo Please manually add this to %SEED_FILE% in the JSON array.
    start notepad "%SEED_FILE%"
)
goto menu

:reset
cls
echo.
echo Reset to Default Seed Data
echo =====================================
set /p confirm="Are you sure? This will overwrite current seed data (y/n): "

if /i "%confirm%"=="y" (
    call :backup_seed_file
    (
        echo [
        echo   {
        echo     "username": "admin",
        echo     "password": "admin123",
        echo     "roles": ["ROLE_ADMIN", "ROLE_USER"]
        echo   },
        echo   {
        echo     "username": "john",
        echo     "password": "password123",
        echo     "roles": ["ROLE_USER"]
        echo   },
        echo   {
        echo     "username": "jane",
        echo     "password": "jane123",
        echo     "roles": ["ROLE_USER"]
        echo   },
        echo   {
        echo     "username": "manager",
        echo     "password": "manager123",
        echo     "roles": ["ROLE_MANAGER", "ROLE_USER"]
        echo   },
        echo   {
        echo     "username": "testuser",
        echo     "password": "test123",
        echo     "roles": ["ROLE_USER"]
        echo   }
        echo ]
    ) > "%SEED_FILE%"
    echo.
    echo Seed data reset to defaults!
    echo.
)
pause
goto menu

:backup
cls
echo.
echo Backup Seed Data
echo =====================================
if exist "%SEED_FILE%" (
    for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c%%a%%b)
    for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a%%b)
    set backup_file=%BACKUP_DIR%\users_!mydate!_!mytime!.json
    copy "%SEED_FILE%" "!backup_file!"
    echo Backup created: !backup_file!
) else (
    echo Seed file not found!
)
echo.
pause
goto menu

:restore
cls
echo.
echo Restore from Backup
echo =====================================
echo Available backups:
echo.
if exist "%BACKUP_DIR%" (
    dir /b "%BACKUP_DIR%\*.json"
    echo.
    set /p backup_name="Enter backup filename to restore: "
    if exist "%BACKUP_DIR%\!backup_name!" (
        copy "%BACKUP_DIR%\!backup_name!" "%SEED_FILE%"
        echo Restored from: !backup_name!
    ) else (
        echo Backup file not found!
    )
) else (
    echo No backups found!
)
echo.
pause
goto menu

:edit
cls
echo.
echo Edit Seed File
echo =====================================
echo Opening seed file in notepad...
echo.
if exist "%SEED_FILE%" (
    start notepad "%SEED_FILE%"
) else (
    echo Seed file not found! Creating new file...
    mkdir "%SEED_FILE%\.." 2>nul
    start notepad "%SEED_FILE%"
)
timeout /t 2 /nobreak
goto menu

:backup_seed_file
if exist "%SEED_FILE%" (
    for /f "tokens=2-4 delims=/ " %%a in ('date /t') do (set mydate=%%c%%a%%b)
    for /f "tokens=1-2 delims=/:" %%a in ('time /t') do (set mytime=%%a%%b)
    copy "%SEED_FILE%" "%BACKUP_DIR%\users_!mydate!_!mytime!_auto.json"
)
exit /b

:exit
echo.
echo Goodbye!
echo.
