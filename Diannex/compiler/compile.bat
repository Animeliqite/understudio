@echo off
setlocal

set "SCRIPT_DIR=%~dp0"
pushd "%SCRIPT_DIR%" >nul

set "COMPILER=%SCRIPT_DIR%diannex.exe"
set "ENGINE_DIR=%SCRIPT_DIR%..\"
set "PROJECT_FILE=%ENGINE_DIR%game.json"
set "BINARY_DIR=%ENGINE_DIR%binary"

echo [1/3] Building story and base translation files...
"%COMPILER%" -p "%PROJECT_FILE%"
if errorlevel 1 exit /b 1

echo [2/3] Converting private translation to public and binary...
if not exist "%BINARY_DIR%\loc_base_private.dxt" (
    echo Error: loc_base_private.dxt was not found in "%BINARY_DIR%".
    exit /b 1
)
"%COMPILER%" --convert --in_private "%BINARY_DIR%\loc_base_private.dxt" --out "%BINARY_DIR%\loc_base_public.dxt"
if errorlevel 1 exit /b 1
"%COMPILER%" --to_binary --in_public "%BINARY_DIR%\loc_base_public.dxt" --out "%BINARY_DIR%\loc_en.dxt"
if errorlevel 1 exit /b 1

echo [3/3] Checking generated outputs...
if not exist "%BINARY_DIR%\game.dxb" (
    echo Error: game.dxb was not found in "%BINARY_DIR%".
    exit /b 1
)
if not exist "%BINARY_DIR%\loc_en.dxt" (
    echo Error: loc_en.dxt was not found in "%BINARY_DIR%".
    exit /b 1
)

echo Done.

popd >nul
endlocal