@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

set score_gitlab=0
set score_jenkins=0
set score_circleci=0

echo ========================================================
echo   МОДУЛЬ 1: ВЫБОР CI/CD СИСТЕМЫ (ВАРИАНТ 7)
echo ========================================================
echo.

echo Вопрос 1: Какой масштаб команды и бюджет на инфраструктуру?
echo 1. Небольшая команда (до 5 чел.), нужен быстрый старт в облаке без своего сервера
echo 2. Команда с выделенным DevOps и собственными серверами (on-premise)
echo 3. Команда уже использует GitLab для хранения кода и хочет единую экосистему
choice /c 123 /n /m "Выберите вариант (1-3): "
if errorlevel 3 (
    set /a score_gitlab+=15
    goto q2
)
if errorlevel 2 (
    set /a score_jenkins+=15
    goto q2
)
if errorlevel 1 (
    set /a score_circleci+=15
    goto q2
)

:q2
echo.
echo Вопрос 2: Насколько критична скорость настройки и первого деплоя Python-проекта?
echo 1. Максимально критична (нужны готовые шаблоны/Orbs, деплой за 1 день)
echo 2. Умеренно (готовы написать .gitlab-ci.yml с Docker-образами Python)
echo 3. Не критична (готовы настраивать плагины, Groovy-пайплайны и агентов)
choice /c 123 /n /m "Выберите вариант (1-3): "
if errorlevel 3 (
    set /a score_jenkins+=10
    goto q3
)
if errorlevel 2 (
    set /a score_gitlab+=12
    goto q3
)
if errorlevel 1 (
    set /a score_circleci+=15
    goto q3
)

:q3
echo.
echo Вопрос 3: Требуются ли сложные кастомные плагины и нестандартные интеграции?
echo 1. Да, нужна огромная база из 1800+ плагинов и полный контроль над окружением
echo 2. Достаточно встроенных инструментов (Container Registry, Environments, тесты)
echo 3. Нужны только облачные контейнеры, кэширование pip и параллельный запуск тестов
choice /c 123 /n /m "Выберите вариант (1-3): "
if errorlevel 3 (
    set /a score_circleci+=10
    goto q4
)
if errorlevel 2 (
    set /a score_gitlab+=12
    goto q4
)
if errorlevel 1 (
    set /a score_jenkins+=15
    goto q4
)

:q4
echo.
echo Вопрос 4: Какова квалификация команды в администрировании CI/CD серверов?
echo 1. Только Python-разработчики, никто не хочет обслуживать CI-сервер
echo 2. Есть базовые навыки Docker и YAML-конфигураций
echo 3. В команде есть опытный DevOps-инженер
choice /c 123 /n /m "Выберите вариант (1-3): "
if errorlevel 3 (
    set /a score_jenkins+=12
    goto result
)
if errorlevel 2 (
    set /a score_gitlab+=12
    goto result
)
if errorlevel 1 (
    set /a score_circleci+=12
    goto result
)

:result
echo.
echo --------------------------------------------------------
echo Итоговый профиль проекта (баллы):
echo   GitLab CI : %score_gitlab%
echo   Jenkins   : %score_jenkins%
echo   CircleCI  : %score_circleci%
echo --------------------------------------------------------

set "rec_tech=GitLab CI"
if %score_jenkins% gtr %score_gitlab% if %score_jenkins% gtr %score_circleci% (
    set "rec_tech=Jenkins"
)
if %score_circleci% gtr %score_gitlab% if %score_circleci% gtr %score_jenkins% (
    set "rec_tech=CircleCI"
)

echo Рекомендация по выбору CI/CD: %rec_tech%
echo.

endlocal & set "M1_RESULT=%rec_tech%"
if "%~1"=="" pause
