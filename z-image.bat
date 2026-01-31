@echo off
setlocal
chcp 65001 >nul
color 0F

echo ===============================================================
echo  STATION: AB HASH DLOADER
echo ===============================================================

:: 1. Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] ERROR: Python not found. Please install Python and add it to PATH.
    pause
    exit /b
)

:: 2. Install 'requests' library if missing
echo [!] Checking dependencies...
pip show requests >nul 2>&1
if %errorlevel% neq 0 (
    echo [!] Installing requests library...
    pip install requests
)

:: 3. Run the Python script
echo [!] Launching Multi-Stream Engine...
python download.py

echo.
echo ===============================================================
echo  PROCESS FINISHED.
echo ===============================================================
pause