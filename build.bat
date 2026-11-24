@echo off
setlocal
cd /d "%~dp0" || exit /b 1

if not exist "build\object\" (
    mkdir "build\object"
    if errorlevel 1 exit /b 1
)

ca65 src/main.asm -I src/include --bin-include-dir assets -o build/object/main.o
if errorlevel 1 exit /b 1

ca65 src/subroutines/reset.asm -I src/include --bin-include-dir assets -o build/object/reset.o
if errorlevel 1 exit /b 1

ca65 src/subroutines/draw_background.asm -I src/include --bin-include-dir assets -o build/object/draw_background.o
if errorlevel 1 exit /b 1

ca65 src/subroutines/draw_player.asm -I src/include --bin-include-dir assets -o build/object/draw_player.o
if errorlevel 1 exit /b 1

ld65 build/object/reset.o build/object/main.o build/object/draw_background.o build/object/draw_player.o -C nes.cfg -o cart.nes
exit /b %errorlevel%
