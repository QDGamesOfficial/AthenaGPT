@echo off
cd /d "%~dp0"
chcp 65001 >nul
setlocal
title Установка AthenaGPT v1.2 (QDGames)

echo ============================================
echo   Установка AthenaGPT v1.2 (QDGames)
echo   [Сборка в разработке - возможны баги]
echo ============================================
echo.

REM --- 1. Проверка и автоустановка Python ---
echo [1/4] Проверяю Python...
python --version >nul 2>&1
if errorlevel 1 (
    echo       Python не найден. Пробую установить автоматически через winget...
    winget install -e --id Python.Python.3.12 --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [ОШИБКА] Не удалось поставить Python автоматически!
        echo Скачай вручную с https://python.org
        echo При установке ОБЯЗАТЕЛЬНО поставь галочку "Add Python to PATH".
        pause
        exit /b 1
    )
    echo       Python установлен! Перезапусти install.bat, чтобы обновился PATH.
    pause
    exit /b 0
)
for /f "tokens=2" %%v in ('python --version 2^>^&1') do set PYVER=%%v
echo       Найден Python %PYVER%

REM --- 2. Проверка и автоустановка Ollama ---
echo [2/4] Проверяю Ollama...
ollama --version >nul 2>&1
if errorlevel 1 (
    echo       Ollama не найден. Пробую установить автоматически через winget...
    winget install -e --id Ollama.Ollama --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [ОШИБКА] Не удалось поставить Ollama автоматически!
        echo Скачай установщик вручную с https://ollama.com
        pause
        exit /b 1
    )
    echo       Ollama установлена! Перезапусти install.bat после завершения установки.
    pause
    exit /b 0
)
for /f "tokens=*" %%v in ('ollama --version 2^>^&1') do echo       %%v

REM --- Проверка, запущен ли фоновый сервер Ollama ---
tasklist /FI "IMAGENAME eq ollama.exe" 2>NUL | find /I /N "ollama.exe">NUL
if errorlevel 1 (
    echo       Запускаю фоновую службу Ollama...
    start "" /B ollama serve >nul 2>&1
    timeout /t 3 /nobreak >nul
)

REM --- 3. Установка библиотек ---
echo [3/4] Устанавливаю библиотеки Python...
python -m pip install --upgrade pip --quiet
python -m pip install customtkinter ollama pillow ddgs pystray keyboard pypdf python-docx psutil tkinterdnd2
if errorlevel 1 (
    echo [ОШИБКА] Не удалось установить библиотеки. Проверь подключение к интернету.
    pause
    exit /b 1
)
echo       Библиотеки установлены.

REM --- 4. Базовая модель (опционально) ---
echo.
echo [4/4] Загрузка базовой модели:
echo   В AthenaGPT v1.2 появился встроенный каталог "Модели" прямо в окне программы!
echo   Можешь скачать стартовую модель сейчас или пропустить и выбрать любую в интерфейсе.
echo.
echo   [1] Пропустить (скачаю сам через интерфейс "Модели") [по умолчанию]
echo   [2] Скачать стартовую AthenaLite (gemma3:4b, ~3.3 ГБ — для чата, зрения и Alt+Q)
echo.
set /p MODEL_CHOICE="Введи цифру (1 или 2) и нажми Enter [по умолчанию 1]: "
if "%MODEL_CHOICE%"=="" set MODEL_CHOICE=1

if "%MODEL_CHOICE%"=="2" (
    echo.
    echo       Скачиваю AthenaLite (gemma3:4b)...
    ollama pull gemma3:4b
    if errorlevel 1 (
        echo [ПРЕДУПРЕЖДЕНИЕ] Не удалось скачать модель сейчас — сможешь скачать её в самой программе.
    )
)

echo.
echo ============================================
echo   Установка успешно завершена!
echo   Не забудь скачать нужные модели во вкладке "Модели" внутри программы.
echo ============================================
set /p RUNNOW="Запустить AthenaGPT прямо сейчас? (Y/N): "
if /I "%RUNNOW%"=="Y" goto run_app
if /I "%RUNNOW%"=="Д" goto run_app
exit /b 0

:run_app
if exist "AthenaGPT.exe" (
    start "" "AthenaGPT.exe"
) else (
    start "" pythonw ai.pyw
)