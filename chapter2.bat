@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

set correct=0
set points=0
set total=4

echo ========================================================
echo   МОДУЛЬ 2: ИНСПЕКЦИЯ КОДА И CI/CD ПАЙПЛАЙНОВ (ВАРИАНТ 7)
echo ========================================================
echo.

echo Фрагмент 1 (скрипт деплоя Python-сервиса на сервер):
echo 10: def deploy_service(host, token):
echo 11:     api_token = "glpat-98xYzSecretToken123"
echo 12:     connect(host, api_token)
echo 13:     return True
echo.
echo Какой дефект безопасности и качества здесь скрыт?
echo 1. Магическая строка / захардкоженный секрет в коде
echo 2. Неинициализированная переменная
echo 3. Утечка памяти
choice /c 123 /n /m "Ваш ответ (1-3): "
if errorlevel 3 goto f1_wrong
if errorlevel 2 goto f1_wrong
if errorlevel 1 (
    echo [+] Верно! Токены нельзя хранить в коде, используйте CI/CD Secrets. (+10 очков)
    set /a correct+=1
    set /a points+=10
    goto frag2
)
:f1_wrong
echo [-] Неверно. Правильный ответ: 1 (Захардкоженный секрет). (-5 очков)
set /a points-=5

:frag2
echo.
echo Фрагмент 2 (постобработка сборки в Python-скрипте CI):
echo 20: def run_pipeline_step(step_name):
echo 21:     result = execute_tests(step_name)
echo 22:     return result
echo 23:     cleanup_temp_containers()
echo.
echo Какой дефект здесь скрыт?
echo 1. Отсутствие обработки ошибок
echo 2. Недостижимый код после return (утечка контейнеров)
echo 3. Магическое число
choice /c 123 /n /m "Ваш ответ (1-3): "
if errorlevel 3 goto f2_wrong
if errorlevel 2 (
    echo [+] Верно! Строка 23 никогда не выполнится, контейнеры не удалятся. (+10 очков)
    set /a correct+=1
    set /a points+=10
    goto frag3
)
if errorlevel 1 goto f2_wrong
:f2_wrong
echo [-] Неверно. Правильный ответ: 2 (Недостижимый код после return). (-5 очков)
set /a points-=5

:frag3
echo.
echo Фрагмент 3 (проверка таймаута деплоя в CircleCI / GitLab CI):
echo 30: def wait_for_healthcheck(attempts):
echo 31:     for i in range(attempts):
echo 32:         if check_status() == 200:
echo 33:             return True
echo 34:         time.sleep(15)
echo.
echo Какой дефект здесь скрыт?
echo 1. Мёртвое присваивание
echo 2. Магические числа (200 и 15 без именованных констант)
echo 3. Неинициализированная переменная
choice /c 123 /n /m "Ваш ответ (1-3): "
if errorlevel 3 goto f3_wrong
if errorlevel 2 (
    echo [+] Верно! Код статуса 200 и интервал 15 сек нужно вынести в константы. (+10 очков)
    set /a correct+=1
    set /a points+=10
    goto frag4
)
if errorlevel 1 goto f3_wrong
:f3_wrong
echo [-] Неверно. Правильный ответ: 2 (Магические числа). (-5 очков)
set /a points-=5

:frag4
echo.
echo Фрагмент 4 (отправка артефакта сборки в хранилище):
echo 40: def upload_artifact(file_path):
echo 41:     f = open(file_path, "rb")
echo 42:     send_to_registry(f.read())
echo 43:     return "uploaded"
echo.
echo Какой дефект здесь скрыт?
echo 1. Утечка ресурса (файл открыт без with и не закрыт) и нет обработки ошибок
echo 2. Мёртвое присваивание
echo 3. Синтаксическая ошибка в цикле
choice /c 123 /n /m "Ваш ответ (1-3): "
if errorlevel 3 goto f4_wrong
if errorlevel 2 goto f4_wrong
if errorlevel 1 (
    echo [+] Верно! Необходимо использовать менеджер контекста with open(...) и try/except. (+10 очков)
    set /a correct+=1
    set /a points+=10
    goto report2
)
:f4_wrong
echo [-] Неверно. Правильный ответ: 1 (Утечка ресурса). (-5 очков)
set /a points-=5

:report2
if %points% lss 0 set points=0
set /a percentage=correct*100/total

set "rev_level=Junior Reviewer"
if %percentage% geq 75 (
    set "rev_level=Senior Reviewer"
) else if %percentage% geq 50 (
    set "rev_level=Middle Reviewer"
)

echo.
echo ========================================================
echo   ИТОГОВЫЙ ОТЧЁТ ИНСПЕКЦИИ КОДА
echo ========================================================
echo Просмотрено фрагментов : %total%
echo Правильных ответов     : %correct% из %total%
echo Набрано очков          : %points% (из 40)
echo Точность               : %percentage%%%
echo Уровень ревьюера       : %rev_level%
echo ========================================================
echo.

endlocal & set "M2_RESULT=%rev_level% (%percentage%%%)"
if "%~1"=="" pause
