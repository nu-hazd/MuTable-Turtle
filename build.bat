@echo off
setlocal
cd /d "%~dp0" || exit /b 1

ca65 src/cart.asm
if errorlevel 1 exit /b 1

ca65 src/reset.asm
if errorlevel 1 exit /b 1

ld65 src/reset.o src/cart.o -C nes.cfg -o cart.nes
exit /b %errorlevel%
