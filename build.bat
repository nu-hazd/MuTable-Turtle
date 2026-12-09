@echo off
setlocal
rem Use build.bat /pause to keep a manually launched window open.
set "buildStep=Opening the project directory"
cd /d "%~dp0"
if errorlevel 1 goto build_failed

echo [BUILD] Started: %date% %time%
echo [BUILD] Project: "%CD%"

set "buildStep=Creating build\object"
if not exist "build\object\" (
    mkdir "build\object"
    if errorlevel 1 goto build_failed
)

set "buildStep=Assembling src/main.asm"
echo [1/5] %buildStep%
ca65 src/main.asm -I src/include  --bin-include-dir src/assets -o build/object/main.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/parts/init.asm"
echo [2/5] %buildStep%
ca65 src/parts/init.asm -I src/include -o build/object/init.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/parts/math.asm"
echo [3/5] %buildStep%
ca65 src/parts/math.asm -o build/object/math.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/parts/game.asm"
echo [4/5] %buildStep%
ca65 src/parts/game.asm -I src/include -o build/object/game.o 
if errorlevel 1 goto build_failed

set "buildStep=Linking cart.nes"
echo [5/5] %buildStep%
ld65 build/object/main.o build/object/init.o build/object/math.o build/object/game.o -C nes.cfg -o cart.nes
if errorlevel 1 goto build_failed

for %%R in ("cart.nes") do echo [SUCCESS] Built "%%~fR" [%%~zR bytes]
echo [BUILD] Finished: %date% %time%
echo [NEXT] Reopen this ROM in Mesen to load the new build.
if /I "%~1"=="/pause" pause
exit /b 0

:build_failed
set "buildExitCode=%errorlevel%"
echo [ERROR] %buildStep% failed with exit code %buildExitCode%.
echo [ERROR] Build unsuccessful. Any existing cart.nes is not a verified new build.
if /I "%~1"=="/pause" pause
exit /b %buildExitCode%
