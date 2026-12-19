@echo off
cd /d "%~dp0"
chcp 65001 >nul
setlocal
title Установка AthenaGPT (QDGames)

echo ============================================
echo   Установка AthenaGPT (QDGames)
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
        echo Скачай вручную с https://www.python.org/downloads/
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
        echo Скачай установщик вручную с https://ollama.com/download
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
python -m pip install customtkinter ollama pillow ddgs
if errorlevel 1 (
    echo [ОШИБКА] Не удалось установить библиотеки. Проверь подключение к интернету.
    pause
    exit /b 1
)
echo       Библиотеки установлены.

REM --- 4. Загрузка моделей ---
echo [4/4] Загружаю модели (это может занять 5-20 минут)...
echo.
echo       Скачиваю AthenaBasic (Qwen 3.5 4B)...
ollama pull qwen3.5:4b
if errorlevel 1 (
    echo [ОШИБКА] Модель 4b не скачалась. Проверь интернет и свободное место на диске.
    pause
    exit /b 1
)

echo.
echo       Скачиваю AthenaPro (Qwen 3.5 9B)...
ollama pull qwen3.5:9b
if errorlevel 1 (
    echo [ПРЕДУПРЕЖДЕНИЕ] Модель 9b не скачалась (возможно, мало места или памяти).
    echo AthenaGPT будет работать на быстрой модели AthenaBasic.
)

echo.
echo ============================================
echo   Установка успешно завершена!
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