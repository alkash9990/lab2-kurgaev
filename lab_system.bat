@echo off
chcp 65001 > nul
cd /d "%~dp0"

set "M1_RESULT=не запускался"
set "M2_RESULT=не запускался"
set "M3_RESULT=не запускался"

:menu
cls
echo ========================================================
echo   СИСТЕМА МОДЕЛИРОВАНИЯ ПРОЦЕССОВ РАЗРАБОТКИ ПО
echo   Вариант 7: Выбор CI/CD системы - Python, 5 чел.
echo ========================================================
echo.
echo 1. Модуль выбора технологий - chapter1.bat
echo 2. Модуль инспекции кода - chapter2.bat
echo 3. Модуль сравнительного анализа WSM - chapter3.bat
echo 4. Запустить все модули последовательно
echo 5. Выход с сохранением отчета
echo.
choice /c 12345 /n /m "Ваш выбор (1-5): "
set "menu_choice=%errorlevel%"

if "%menu_choice%"=="1" goto run1
if "%menu_choice%"=="2" goto run2
if "%menu_choice%"=="3" goto run3
if "%menu_choice%"=="4" goto run4
if "%menu_choice%"=="5" goto save_and_exit
goto menu

:run1
cls
call "%~dp0chapter1.bat"
goto menu

:run2
cls
call "%~dp0chapter2.bat"
goto menu

:run3
cls
call "%~dp0chapter3.bat"
goto menu

:run4
cls
call "%~dp0chapter1.bat" batch
cls
call "%~dp0chapter2.bat" batch
cls
call "%~dp0chapter3.bat" batch
goto show_report

:show_report
cls
echo ========================================================
echo   ИТОГОВЫЙ ОТЧЕТ СИСТЕМЫ - ВАРИАНТ 7
echo ========================================================
echo Дата и время запуска: %DATE% %TIME%
echo.
echo Модуль 1 - Рекомендация по CI/CD   : %M1_RESULT%
echo Модуль 2 - Уровень ревьюера       : %M2_RESULT%
echo Модуль 3 - Победитель анализа WSM  : %M3_RESULT%
echo ========================================================
echo.

echo ======================================================== > "%~dp0report.txt"
echo   ИТОГОВЫЙ ОТЧЕТ СИСТЕМЫ МОДЕЛИРОВАНИЯ ПО - ВАРИАНТ 7 >> "%~dp0report.txt"
echo ======================================================== >> "%~dp0report.txt"
echo Дата и время формирования: %DATE% %TIME% >> "%~dp0report.txt"
echo Предметная область: Выбор CI/CD системы для Python-проекта >> "%~dp0report.txt"
echo. >> "%~dp0report.txt"
echo 1. Модуль выбора технологий: >> "%~dp0report.txt"
echo    Рекомендованная технология: %M1_RESULT% >> "%~dp0report.txt"
echo. >> "%~dp0report.txt"
echo 2. Модуль инспекции кода: >> "%~dp0report.txt"
echo    Результат ревьюера: %M2_RESULT% >> "%~dp0report.txt"
echo. >> "%~dp0report.txt"
echo 3. Модуль сравнительного анализа WSM: >> "%~dp0report.txt"
echo    Победитель по матрице решений: %M3_RESULT% >> "%~dp0report.txt"
echo ======================================================== >> "%~dp0report.txt"

echo [OK] Отчет сохранен в файл: %~dp0report.txt
echo.
pause
goto menu

:save_and_exit
cls
echo ======================================================== > "%~dp0report.txt"
echo   ИТОГОВЫЙ ОТЧЕТ СИСТЕМЫ МОДЕЛИРОВАНИЯ ПО - ВАРИАНТ 7 >> "%~dp0report.txt"
echo ======================================================== >> "%~dp0report.txt"
echo 1. Модуль выбора технологий: %M1_RESULT% >> "%~dp0report.txt"
echo 2. Модуль инспекции кода: %M2_RESULT% >> "%~dp0report.txt"
echo 3. Модуль сравнительного анализа WSM: %M3_RESULT% >> "%~dp0report.txt"
echo ======================================================== >> "%~dp0report.txt"
echo Отчет сохранен в %~dp0report.txt
pause
exit
