#!/usr/bin/env bash
cd "$(dirname "$0")/.." || exit 1
F=index.html
fail=0
check() { if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }

# --- Задача 1: каркас ---
check "файл есть"                 '[ -f $F ]'
check "doctype"                   'grep -qi "<!doctype html>" $F'
check "lang=ru"                   'grep -q "<html lang=\"ru\">" $F'
check "viewport"                  'grep -q "name=\"viewport\"" $F'
check "акцент бирюзовый"          'grep -qi "\-\-accent: *#0F766E" $F'
check "фон"                       'grep -qi "\-\-bg: *#FAF7F2" $F'
check "текст"                     'grep -qi "\-\-text: *#1F2A44" $F'
check "нет терракота"             '! grep -qi "#D9622B" $F'
check "color-scheme light"        'grep -q "color-scheme: *light" $F'
check "перенос длинных слов"      'grep -q "overflow-wrap: *break-word" $F'
check "кнопка 44px"               'grep -q "min-height: *44px" $F'
for id in hero problem how roles pilot; do
  check "блок #$id"               "grep -q 'id=\"$id\"' \$F"
done
check "нет внешних загрузок"      '! grep -Eo "(src|href)=\"https?://[^\"]+" $F | grep -v "https://t.me/" | grep -v "^href=\"https://sahonova-droid.github.io/trudny-pokupatel-mvp/$"'
check "нет @import и url(http)"   '! grep -Eq "@import|url\(.?https?:" $F'
check "нет внешних шрифтов"       '! grep -qi "fonts.googleapis" $F'

# --- Задача 2: первый экран ---
check "метка над заголовком"      'grep -q "class=\"eyebrow\"[^>]*>Тренажёр «Трудный покупатель»" $F'
check "h1 про тайного покупателя" 'grep -Eq "<h1[^>]*>.*Тайный покупатель приходит 2&nbsp;раза в&nbsp;месяц" $F'
check "h1 про каждый день"        'grep -q "Тренажёр —&nbsp;каждый день" $F'
check "подзаголовок .lead"        'grep -q "class=\"lead\"" $F'
check "кнопка к пилоту"           'grep -Eq "class=\"btn\"[^>]*href=\"#pilot\"" $F'
check "ссылка к #how"             'grep -q "href=\"#how\"" $F'

# --- Задача 3: проблема и решение ---
check "3 карточки в #problem"     '[ $(sed -n "/id=\"problem\"/,/<\/section>/p" $F | grep -c "class=\"card\"") -eq 3 ]'
check "карточка: выявление"       'grep -q "Выявление потребностей" $F'
check "карточка: допродажа"       'grep -q ">Допродажа<" $F'
check "карточка: подведение"      'grep -q "Подведение к покупке" $F'
check "нет «втюх…»"               '! grep -qi "втюх" $F'
check "нет «на кассе»"            '! grep -qi "на кассе" $F'
check "3 шага в #how"             '[ $(sed -n "/id=\"how\"/,/<\/section>/p" $F | grep -c "<li class=\"step\"") -eq 3 ]'
check "4–6 реплик"                'n=$(grep -c "class=\"bubble bubble--" $F); [ $n -ge 4 ] && [ $n -le 6 ]'
check "есть покупатель и менеджер" 'grep -q "bubble--buyer" $F && grep -q "bubble--manager" $F'
check "разбор: ✓ и ✗"             'grep -q "class=\"ok\">✓" $F && grep -q "class=\"miss\">✗" $F'
check "упомянута книга продаж"    'grep -qi "книг[аеуи] продаж" $F'
check "скрытие только под .js"    'grep -Eq "\.js [^{]*\.bubble" $F && ! grep -E "bubble[^{]*\{[^}]*opacity: *0" $F | grep -v "\.js "'
check "скрипт ставит класс js"    'grep -q "classList.add(.js.)" $F'
check "учтён reduced-motion"      'grep -q "prefers-reduced-motion" $F'
check "проверка IntersectionObserver" 'grep -q "IntersectionObserver" $F'

# --- Задача 4: роли и пилот ---
check "3 роли"                    '[ $(sed -n "/id=\"roles\"/,/<\/section>/p" $F | grep -c "class=\"card\"") -eq 3 ]'
check "роль: менеджер"            'sed -n "/id=\"roles\"/,/<\/section>/p" $F | grep -q "Менеджер"'
check "роль: директор"            'sed -n "/id=\"roles\"/,/<\/section>/p" $F | grep -q "Директор магазина"'
check "роль: бизнес-тренер"       'sed -n "/id=\"roles\"/,/<\/section>/p" $F | grep -q "Бизнес-тренер"'
check "пилот от первого лица"     'sed -n "/id=\"pilot\"/,/<\/section>/p" $F | grep -q "Предлагаю"'
check "пилот: 3–5 менеджеров"     'grep -q "3–5 менеджеров" $F'
check "пилот: 1 месяц"            'grep -Eqi "1 месяц|один месяц" $F'
check "пилот: только подписка"    'grep -qi "подписк" $F'
check "кнопка в #pilot"           'sed -n "/id=\"pilot\"/,/<\/section>/p" $F | grep -q "class=\"btn\""'
check "нет ссылок на Telegram"    '! grep -q "t.me/" $F'
check "заглушки USERNAME не осталось" '! grep -q "USERNAME" $F'
check "TODO про ник убраны"       '! grep -q "TODO Настя" $F'
check "нет восклицательных знаков в тексте" '! perl -0777 -pe "s/<(style|script)\\b.*?<\\/\\1>//gs; s/<!--.*?-->//gs; s/<!doctype[^>]*>//gi" $F | grep -q "!"'

# --- Задача 5: исправления после проверки в браузере ---
check "«3–5» не рвётся по строкам" 'grep -q "<span class=\"nowrap\">3–5 менеджеров</span>" $F'

# --- Финальное ревью ---
check "класс js ставится только после io.observe" 'perl -0777 -ne "exit(/io\\.observe\\(chat\\)[\\s\\S]*classList\\.add\\(.js.\\)/ ? 0 : 1)" $F'
check "скрипт в try/catch снимает js" 'grep -q "classList.remove(.js.)" $F'
check "карточки проблемы в широком контейнере" 'sed -n "/id=\"problem\"/,/<\/section>/p" $F | grep -q "container--wide"'
check "шаги в будущем времени"    'grep -q "выберет ситуацию" $F && grep -q "будет сомневаться" $F && grep -q "увидит разбор" $F'
check "бизнес-тренер: будущее"    'grep -q "Не понадобится" $F'

# --- Иллюстрации, задача 1 ---
check "нет «нашей сети»"          '! grep -qi "нашей сети" $F'
check "книга продаж компании"     'grep -q "книгу продаж компании" $F'
check "блок картинки в hero"      'sed -n "/id=\"hero\"/,/<\/header>/p" $F | grep -q "class=\"hero__art art\""'
check "svg тянется по ширине"     'grep -Eq "\.art svg *\{[^}]*width: *100%" $F'

# --- Иллюстрации, задача 2 ---
check "svg тайного покупателя"    'grep -q "class=\"art-hero\"" $F'
check "svg чек-листа"             'sed -n "/id=\"problem\"/,/<\/section>/p" $F | grep -q "class=\"art-checklist\""'
check "все svg скрыты от скринридера" '[ $(grep -c "<svg" $F) -eq $(grep -c "<svg[^>]*aria-hidden=\"true\"" $F) ]'
check "в svg нет внешних картинок" '! grep -Eq "<image|xlink:href" $F'

# --- Иллюстрации, задача 3 ---
check "диалог в рамке телефона"   'perl -0777 -ne "exit(/<div class=\"phone\">\\s*<div class=\"chat\">/ ? 0 : 1)" $F'

check "подписи в конце страницы нет" '! grep -q "руководитель продаж" $F && ! grep -q "<footer" $F'

# --- MVP: вход в демо ---
DEMO="https://sahonova-droid.github.io/trudny-pokupatel-mvp/"
check "«Попробуйте сами» ведёт на демо" 'grep -q "class=\"btn\" href=\"$DEMO\">Попробуйте сами<" $F'
check "кнопка демо в #how, под разбором" 'sed -n "/id=\"how\"/,/<\/section>/p" $F | sed -n "/class=\"review\"/,\$p" | grep -q "Попробуйте сами"'
check "в первом экране кнопки демо нет" '! sed -n "/id=\"hero\"/,/<\/header>/p" $F | grep -q "Попробуйте сами"'

exit $fail
