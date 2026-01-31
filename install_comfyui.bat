@echo off
:: Force UTF-8 encoding to prevent crashes from ASCII art
chcp 65001 >nul
setlocal enabledelayedexpansion

:: =========================================================================
:: WELCOME ART
:: =========================================================================
echo.
echo    COMFYUI INSTALLER
echo.
echo    .o88b.  .d88b.  .88b  d88. d88888b db    db db    db d888888b 
echo   d8P  Y8 .8P  Y8. 88'YbdP^`88 88'     ^`8b  d8' 88    88   ^`88'   
echo   8P      88    88 88  88  88 88ooo    ^`8bd8'  88    88    88    
echo   8b      88    88 88  88  88 88~~~      88    88    88    88    
echo   Y8b  d8 ^`8b  d8' 88  88  88 88         88    88b  d88   .88.   
echo    ^`Y88P'  ^`Y88P'  YP  YP  YP YP         YP    ~Y8888P' Y888888P 
echo.
echo   AB HASH IS HERE FOR YOU
echo ===============================================================
echo.

:: 1. Check for Git (Fixed Persistence)
where git >nul 2>nul
if %errorlevel% neq 0 (
    echo [!] Git not found. Installing via Winget...
    winget install -e --id Git.Git
    echo [!] Git installation triggered. 
    echo [!] YOU MUST CLOSE THIS WINDOW AND RE-RUN THE SCRIPT NOW.
    pause && exit
) else (
    echo [V] Git detected.
)

:: 2. Check for Python (Fixed Persistence)
where python >nul 2>nul
if %errorlevel% neq 0 (
    echo [!] Python not found. Select version to install:
    echo [1] 3.10  [2] 3.11  [3] 3.12
    set /p py_choice="Choice: "
    if "!py_choice!"=="1" set "pyver=Python.Python.3.10"
    if "!py_choice!"=="2" set "pyver=Python.Python.3.11"
    if "!py_choice!"=="3" set "pyver=Python.Python.3.12"
    winget install -e --id !pyver!
    echo [!] Python installation triggered.
    echo [!] YOU MUST CLOSE THIS WINDOW AND RE-RUN THE SCRIPT NOW.
    pause && exit
) else (
    echo [V] Python detected.
)

:: 3. VRAM Check
echo [!] Checking VRAM...
for /f "tokens=1" %%a in ('nvidia-smi --query-gpu^=memory.total --format^=csv^,noheader^,unit^=mb 2^>nul') do set vram=%%a
if defined vram (
    echo [V] Detected VRAM: !vram! MB
)

:: 4. User Configuration
echo.
echo Select PyTorch Build:
echo [1] Torch 2.10 + CUDA 13.0 (Stable)
echo [2] Torch Nightly + CUDA 13.0
echo [3] Torch Nightly + CUDA 13.1
set /p torch_choice="Choice (1-3): "

if "!torch_choice!"=="1" set "torch_cmd=torch torchvision torchaudio --index-url https://download.pytorch.org/whl/cu130"
if "!torch_choice!"=="2" set "torch_cmd=--pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu130"
if "!torch_choice!"=="3" set "torch_cmd=--pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu131"

echo.
echo [1] Install Triton + SageAttention (Enables --use-sage-attention)
echo [2] Skip Extras
set /p extra_choice="Choice (1-2): "

:: 5. Setup ComfyUI
if not exist "ComfyUI\" (
    echo [!] Cloning ComfyUI...
    git clone https://github.com/comfyanonymous/ComfyUI.git
)
cd ComfyUI

if not exist "venv\" (
    echo [!] Creating Virtual Environment...
    python -m venv venv
)
call venv\Scripts\activate

:: 6. Installation
echo [!] Updating pip and installing Torch...
python -m pip install --upgrade pip
pip install !torch_cmd!

set "launch_args=--auto-launch"
if "!extra_choice!"=="1" (
    echo [!] Installing Triton and SageAttention...
    pip install triton-windows sageattention
    set "launch_args=--auto-launch --use-sage-attention"
)

echo [!] Installing ComfyUI dependencies...
pip install -r requirements.txt

:: 7. Create Permanent Launcher
echo @echo off > ..\Start_ComfyUI.bat
echo chcp 65001 ^>nul >> ..\Start_ComfyUI.bat
echo cd /d "%%~dp0ComfyUI" >> ..\Start_ComfyUI.bat
echo call venv\Scripts\activate >> ..\Start_ComfyUI.bat
echo python main.py !launch_args! >> ..\Start_ComfyUI.bat
echo pause >> ..\Start_ComfyUI.bat

echo.
echo ===============================================================
echo DONE! Use 'Start_ComfyUI.bat' to launch.
echo ===============================================================
pause