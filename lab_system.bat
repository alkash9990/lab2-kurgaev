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
echo   Вариант 7: Выбор CI/CD системы (Python, 5 чел.)
echo ========================================================
echo.
echo 1. Модуль выбора технологий (chapter1.bat)
echo 2. Модуль инспекции кода (chapter2.bat)
echo 3. Модуль сравнительного анализа WSM (chapter3.bat)
echo 4. Запустить все модули последовательно
echo 5. Выход (с сохранением отчёта)
echo.
set /p choice="Ваш выбор (1-5): "

if "%choice%"=="1" (
    cls
    call chapter1.bat
    goto menu
)
if "%choice%"=="2" (
    cls
    call chapter2.bat
    goto menu
)
if "%choice%"=="3" (
    cls
    call chapter3.bat
    goto menu
)
if "%choice%"=="4" (
    cls
    call chapter1.bat batch
    cls
    call chapter2.bat batch
    cls
    call chapter3.bat batch
    goto save_report
)
if "%choice%"=="5" goto save_report
goto menu

:save_report
cls
echo ========================================================
echo   ИТОГОВЫЙ ОТЧЁТ СИСТЕМЫ (ВАРИАНТ 7)
echo ========================================================
echo Дата и время запуска: %DATE% %TIME%
echo.
echo Модуль 1 (Рекомендация по CI/CD)        : %M1_RESULT%
echo Модуль 2 (Уровень ревьюера)            : %M2_RESULT%
echo Модуль 3 (Победитель анализа WSM)       : %M3_RESULT%
echo ========================================================
echo.

echo ======================================================== > report.txt
echo   ИТОГОВЫЙ ОТЧЁТ СИСТЕМЫ МОДЕЛИРОВАНИЯ ПО (ВАРИАНТ 7) >> report.txt
echo ======================================================== >> report.txt
echo Дата и время формирования: %DATE% %TIME% >> report.txt
echo Предметная область: Выбор CI/CD системы для Python-проекта (5 чел.) >> report.txt
echo. >> report.txt
echo 1. Модуль выбора технологий (chapter1.bat): >> report.txt
echo    Рекомендованная технология: %M1_RESULT% >> report.txt
echo. >> report.txt
echo 2. Модуль инспекции кода (chapter2.bat): >> report.txt
echo    Результат ревьюера: %M2_RESULT% >> report.txt
echo. >> report.txt
echo 3. Модуль сравнительного анализа WSM (chapter3.bat): >> report.txt
echo    Победитель по матрице решений: %M3_RESULT% >> report.txt
echo ======================================================== >> report.txt

if exist report.txt (
    echo [OK] Итоговый отчёт успешно сохранён в файл:
    echo %~dp0report.txt
) else (
    echo [ОШИБКА] Не удалось создать файл report.txt. Проверьте права доступа к папке.
)
echo.
pause
if "%choice%"=="5" exit
goto menu
