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
ca65 src/main.asm -I src/include --bin-include-dir src/assets -o build/object/main.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/subroutines/reset.asm"
echo [2/5] %buildStep%
ca65 src/subroutines/reset.asm -I src/include --bin-include-dir src/assets -o build/object/reset.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/subroutines/draw_background.asm"
echo [3/5] %buildStep%
ca65 src/subroutines/draw_background.asm -I src/include --bin-include-dir src/assets -o build/object/draw_background.o
if errorlevel 1 goto build_failed

set "buildStep=Assembling src/subroutines/draw_player.asm"
echo [4/5] %buildStep%
ca65 src/subroutines/draw_player.asm -I src/include --bin-include-dir src/assets -o build/object/draw_player.o
if errorlevel 1 goto build_failed

set "buildStep=Linking cart.nes"
echo [5/5] %buildStep%
ld65 build/object/reset.o build/object/main.o build/object/draw_background.o build/object/draw_player.o -C nes.cfg -o cart.nes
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
