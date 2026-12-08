# lab2-kurgaev
## 1. Описание и листинг разработанных модулей

### 1.1. Модуль выбора технологий (`chapter1.bat`)
Модуль реализует диалоговую экспертную систему из 4 вопросов о бюджете, скорости первого деплоя, потребности в плагинах и наличии DevOps-инженера. В зависимости от ответов начисляются баллы переменным `score_gitlab`, `score_jenkins` и `score_circleci` с помощью команд `choice`, `set /a`, `if` и `goto`.

```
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
```

### 1.2. Модуль формализации процесса ревьюирования (`chapter2.bat`)
Модуль демонстрирует 4 фрагмента Python-кода, связанных с CI/CD-пайплайнами и деплоем (утечка токена в коде, недостижимый код после `return`, магические числа в healthcheck-проверке, утечка файлового дескриптора). За каждый верный ответ начисляется `+10` очков, за неверный снимается `-5` очков. В конце вычисляется процент точности и присваивается грейд (`Junior`, `Middle` или `Senior Reviewer`).

```
@echo off
chcp 65001 > nul

set correct=0
set points=0
set total=4

echo ========================================================
echo   МОДУЛЬ 2: ИНСПЕКЦИЯ КОДА И CI/CD ПАЙПЛАЙНОВ - ВАРИАНТ 7
echo ========================================================
echo.

echo Фрагмент 1 - скрипт деплоя Python-сервиса на сервер:
echo 10: def deploy_service(host, token):
echo 11:     api_token = "glpat-98xYzSecretToken123"
echo 12:     connect(host, api_token)
echo 13:     return True
echo.
echo Какой дефект безопасности и качества здесь скрыт?
echo 1. Магическая строка / захардкоженный секрет в коде
echo 2. Неинициализированная переменная
echo 3. Утечка памяти
choice /c 123 /n /m "Ваш ответ: "
if errorlevel 3 goto f1_wrong
if errorlevel 2 goto f1_wrong
if errorlevel 1 goto f1_ok

:f1_ok
echo [+] Верно. Токены нельзя хранить в коде, используйте CI/CD Secrets. +10 очков
set /a correct+=1
set /a points+=10
goto frag2

:f1_wrong
echo [-] Неверно. Правильный ответ: 1 - Захардкоженный секрет. -5 очков
set /a points-=5

:frag2
echo.
echo Фрагмент 2 - постобработка сборки в Python-скрипте CI:
echo 20: def run_pipeline_step(step_name):
echo 21:     result = execute_tests(step_name)
echo 22:     return result
echo 23:     cleanup_temp_containers()
echo.
echo Какой дефект здесь скрыт?
echo 1. Отсутствие обработки ошибок
echo 2. Недостижимый код после return - утечка контейнеров
echo 3. Магическое число
choice /c 123 /n /m "Ваш ответ: "
if errorlevel 3 goto f2_wrong
if errorlevel 2 goto f2_ok
if errorlevel 1 goto f2_wrong

:f2_ok
echo [+] Верно. Строка 23 никогда не выполнится, контейнеры не удалятся. +10 очков
set /a correct+=1
set /a points+=10
goto frag3

:f2_wrong
echo [-] Неверно. Правильный ответ: 2 - Недостижимый код после return. -5 очков
set /a points-=5

:frag3
echo.
echo Фрагмент 3 - проверка таймаута деплоя в CircleCI / GitLab CI:
echo 30: def wait_for_healthcheck(attempts):
echo 31:     for i in range(attempts):
echo 32:         if check_status() == 200:
echo 33:             return True
echo 34:         time.sleep(15)
echo.
echo Какой дефект здесь скрыт?
echo 1. Мертвое присваивание
echo 2. Магические числа 200 и 15 без именованных констант
echo 3. Неинициализированная переменная
choice /c 123 /n /m "Ваш ответ: "
if errorlevel 3 goto f3_wrong
if errorlevel 2 goto f3_ok
if errorlevel 1 goto f3_wrong

:f3_ok
echo [+] Верно. Код статуса 200 и интервал 15 сек нужно вынести в константы. +10 очков
set /a correct+=1
set /a points+=10
goto frag4

:f3_wrong
echo [-] Неверно. Правильный ответ: 2 - Магические числа. -5 очков
set /a points-=5

:frag4
echo.
echo Фрагмент 4 - отправка артефакта сборки в хранилище:
echo 40: def upload_artifact(file_path):
echo 41:     f = open(file_path, "rb")
echo 42:     send_to_registry(f.read())
echo 43:     return "uploaded"
echo.
echo Какой дефект здесь скрыт?
echo 1. Утечка ресурса - файл открыт без with и не закрыт
echo 2. Мертвое присваивание
echo 3. Синтаксическая ошибка в цикле
choice /c 123 /n /m "Ваш ответ: "
if errorlevel 3 goto f4_wrong
if errorlevel 2 goto f4_wrong
if errorlevel 1 goto f4_ok

:f4_ok
echo [+] Верно. Необходимо использовать менеджер контекста with open. +10 очков
set /a correct+=1
set /a points+=10
goto report2

:f4_wrong
echo [-] Неверно. Правильный ответ: 1 - Утечка ресурса. -5 очков
set /a points-=5

:report2
if %points% lss 0 set points=0
set /a percentage=correct*100/total

set "rev_level=Junior Reviewer"
if %percentage% geq 75 set "rev_level=Senior Reviewer"
if %percentage% geq 50 if %percentage% lss 75 set "rev_level=Middle Reviewer"

echo.
echo ========================================================
echo   ИТОГОВЫЙ ОТЧЕТ ИНСПЕКЦИИ КОДА
echo ========================================================
echo Просмотрено фрагментов : %total%
echo Правильных ответов     : %correct% из %total%
echo Набрано очков          : %points% из 40
echo Точность               : %percentage%%%
echo Уровень ревьюера       : %rev_level%
echo ========================================================
echo.

set "M2_RESULT=%rev_level% - %percentage% проц."
if "%~1"=="" pause
```

### 1.3. Модуль сравнительного анализа альтернатив (`chapter3.bat`)
Модуль реализует метод взвешенной суммы (WSM). Пользователь задаёт веса четырём критериям (с циклической проверкой, что сумма равна `100`), затем оценивает `GitLab CI`, `Jenkins` и `CircleCI` по 5-балльной шкале. Программа строит табличную матрицу решений и определяет победителя.

```
@echo off
chcp 65001 > nul
setlocal EnableDelayedExpansion

echo ========================================================
echo   МОДУЛЬ 3: СРАВНИТЕЛЬНЫЙ АНАЛИЗ CI/CD МЕТОДОМ WSM
echo ========================================================
echo Кандидаты: GitLab CI, Jenkins, CircleCI
echo.

:input_weights
echo Назначьте веса критериям (сумма должна быть строго равна 100):
set /p w1="Вес критерия 1 (Скорость настройки и деплоя Python): "
set /p w2="Вес критерия 2 (Простота поддержки без выделенного DevOps): "
set /p w3="Вес критерия 3 (Гибкость и экосистема плагинов): "
set /p w4="Вес критерия 4 (Стоимость владения для 5 разработчиков): "

set /a total_weight=w1+w2+w3+w4
if %total_weight% neq 100 (
    echo.
    echo [ОШИБКА] Сумма весов равна %total_weight%, а должна быть 100! Повторите ввод.
    echo.
    goto input_weights
)
echo [OK] Сумма весов = 100.
echo.

echo Оцените каждую CI/CD систему по шкале от 1 до 5:
echo --- 1. GitLab CI ---
set /p g_1="Скорость настройки и деплоя (1-5): "
set /p g_2="Простота поддержки (1-5): "
set /p g_3="Гибкость и плагины (1-5): "
set /p g_4="Стоимость владения (1-5): "

echo --- 2. Jenkins ---
set /p j_1="Скорость настройки и деплоя (1-5): "
set /p j_2="Простота поддержки (1-5): "
set /p j_3="Гибкость и плагины (1-5): "
set /p j_4="Стоимость владения (1-5): "

echo --- 3. CircleCI ---
set /p c_1="Скорость настройки и деплоя (1-5): "
set /p c_2="Простота поддержки (1-5): "
set /p c_3="Гибкость и плагины (1-5): "
set /p c_4="Стоимость владения (1-5): "

set /a score_g=g_1*w1 + g_2*w2 + g_3*w3 + g_4*w4
set /a score_j=j_1*w1 + j_2*w2 + j_3*w3 + j_4*w4
set /a score_c=c_1*w1 + c_2*w2 + c_3*w3 + c_4*w4

echo.
echo ====================================================================
echo   МАТРИЦА РЕШЕНИЙ (WSM)
echo ====================================================================
echo Критерий                      ^| Вес ^| GitLab CI ^| Jenkins ^| CircleCI
echo --------------------------------------------------------------------
echo 1. Скорость деплоя Python     ^| %w1%  ^|     %g_1%     ^|    %j_1%    ^|    %c_1%
echo 2. Простота поддержки         ^| %w2%  ^|     %g_2%     ^|    %j_2%    ^|    %c_2%
echo 3. Гибкость и плагины         ^| %w3%  ^|     %g_3%     ^|    %j_3%    ^|    %c_3%
echo 4. Стоимость владения (TCO)   ^| %w4%  ^|     %g_4%     ^|    %j_4%    ^|    %c_4%
echo --------------------------------------------------------------------
echo ИТОГОВЫЙ ВЗВЕШЕННЫЙ БАЛЛ      ^| 100 ^|    %score_g%    ^|   %score_j%   ^|   %score_c%
echo ====================================================================

set "winner=GitLab CI (%score_g% баллов)"
if %score_j% gtr %score_g% if %score_j% gtr %score_c% (
    set "winner=Jenkins (%score_j% баллов)"
)
if %score_c% gtr %score_g% if %score_c% gtr %score_j% (
    set "winner=CircleCI (%score_c% баллов)"
)

echo.
echo Победитель сравнительного анализа: %winner%
echo.

endlocal & set "M3_RESULT=%winner%"
if "%~1"=="" pause
```

### 1.4. Главный интеграционный модуль (`lab_system.bat`)
Объединяет все три модуля через команду `call`, предоставляет интерактивное меню из 5 пунктов, поддерживает последовательное прохождение всех этапов (пункт `4`) и автоматически сохраняет сводный отчёт в файл `report.txt`.

```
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
```

---

## 2. Скриншоты работы системы

1. **Работа модуля 1 (chapter1.bat):**
   [Модуль 1](screenshots/chapter1.png)
2. **Работа модуля 2 (`chapter2.bat`):**
   [Модуль 2](screenshots/chapter2.png)
3. **Работа модуля 3 (`chapter3.bat`):**
   [Модуль 3](screenshots/chapter3.png)
4. **Главное меню интеграционного модуля (`lab_system.bat`):**
   [Главное меню](screenshots/main_menu.png)
5. **Последовательное прохождение всех модулей (пункт 4) и формирование `report.txt`:**
   [Итоговый отчёт](screenshots/final_report.png)

---

## 3. Анализ результатов работы интегрированной системы
- **Какие вопросы задавались:** в Модуле 1 оценивались размер команды (5 человек), критичность быстрого деплоя Python-сервиса, потребность в плагинах и квалификация команды. В Модуле 2 проверялись навыки поиска уязвимостей и дефектов в скриптах деплоя. В Модуле 3 задавались веса критериев (например: скорость деплоя — `35`, простота поддержки — `30`, стоимость владения — `20`, гибкость — `15`) и экспертные оценки кандидатов.
- **Сформированные рекомендации:** для небольшой Python-команды из 5 человек без выделенного администратора серверов оптимальным выбором стали **CircleCI** или **GitLab CI** (они обеспечивают мгновенный старт через YAML/Orbs и не требуют ручного обслуживания сервера, в отличие от Jenkins).
- **Итоговый отчёт (`report.txt`):** после прохождения пункта 4 главного меню система агрегировала результаты всех трёх модулей и автоматически записала их в текстовый файл `report.txt` с фиксацией даты и времени запуска.
- **Выводы по работе:** реализация модульной архитектуры на командных сценариях Windows позволила формализовать интуитивный процесс выбора инженерных инструментов и наглядно продемонстрировать работу метода взвешенной суммы (WSM) и метрик качества ревью.

---

## 4. Инструкция по запуску для пользователя
1. Скачайте все файлы репозитория (`lab_system.bat`, `chapter1.bat`, `chapter2.bat`, `chapter3.bat`) в **одну общую папку** на компьютере с ОС Windows.
2. Запустите файл **`lab_system.bat`** двойным щелчком левой кнопки мыши.
3. В главном меню введите цифру от `1` до `3` для запуска отдельных модулей или выберите пункт **`4`** для полного последовательного прохождения всех этапов.
4. После завершения пункта `4` откройте автоматически созданный файл **`report.txt`** в той же папке для просмотра сохранённых результатов.
