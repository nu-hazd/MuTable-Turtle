@echo off
setlocal
cd /d "%~dp0" || exit /b 1

if not exist "object\" (
    mkdir "object"
    if errorlevel 1 exit /b 1
)

ca65 main.asm -I include --bin-include-dir ../bin -o object/main.o
if errorlevel 1 exit /b 1

ca65 subroutines/reset.asm -I include --bin-include-dir ../bin -o object/reset.o
if errorlevel 1 exit /b 1

ca65 subroutines/draw_background.asm -I include --bin-include-dir ../bin -o object/draw_background.o
if errorlevel 1 exit /b 1

ld65 object/reset.o object/main.o object/draw_background.o -C nes.cfg -o cart.nes
exit /b %errorlevel%
