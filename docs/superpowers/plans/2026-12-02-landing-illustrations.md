# Лендинг: название компании и иллюстрации — план реализации

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Добавить на лендинг название компании и три встроенные SVG-иллюстрации (тайный покупатель против телефона, чек-лист, рамка телефона вокруг диалога), не ломая телефонную вёрстку и анимацию.

**Architecture:** Всё в `index.html`: SVG прямо в разметке (`aria-hidden="true"`), стили в существующем `<style>`. Проверки дописываются в `tests/check.sh`, финал — в браузере через Playwright MCP.

**Tech Stack:** HTML, CSS grid/media queries, inline SVG, bash+grep, Playwright MCP.

**Spec:** `docs/superpowers/specs/2026-12-02-landing-illustrations-design.md` (дополняет `docs/superpowers/specs/2026-12-02-landing-design.md`).

**Ветка:** `illustrations`, в конце слить в `main` локально.

## Global Constraints

- Все ограничения основного плана `docs/superpowers/plans/2026-12-02-landing.md` в силе, кроме «название компании не упоминается»: теперь название компании обязательна.
- Логотип компании не рисовать и не имитировать; фирменные цвета не угадывать — только существующие CSS-переменные (`--accent`, `--accent-soft`, `--text`, `--buyer`, `--muted`, `--line`).
- SVG только встроенные, `aria-hidden="true"`, без `<image>`, `href`/`xlink:href` на файлы и без внешних ресурсов. Стиль: обводка 2–3 px, `stroke-linecap="round"`, заливки `--accent-soft`/белый.
- Телефон 360×740: нет горизонтальной прокрутки, кнопка `#hero .btn` целиком в первом экране.
- Анимация диалога работает и в рамке телефона; без JS и при reduced-motion реплики видны.

## Review Focus

1. **Иллюстрация первого экрана на 360×740 выталкивает кнопку вниз** — на телефоне картинка компактная (не выше ~140 px) и стоит после кнопки. Проверка в задаче 3 (`heroFits`).
2. **Широкий SVG без `max-width` даёт горизонтальную прокрутку** — у всех `.art svg` `width:100%; height:auto; max-width` задан. Задача 1 (grep) и задача 3 (браузер).
3. **Рамка телефона ломает анимацию/порог IntersectionObserver** — скрипт по-прежнему наблюдает `.chat`; рамка оборачивает `.chat`, а не заменяет. Задача 3 (браузер: все реплики 1).
4. **Слово «нашей сети» осталось где-то в тексте** — grep в задаче 1.
5. **Картинки читаются скринридером как мусор** — каждый SVG `aria-hidden="true"`. Grep в задаче 2.

---

### Task 1: Название компании и каркас первого экрана под картинку

**Files:** Modify `index.html` (метка `:160`, заметка `:220`, подвал `:271`, разметка `#hero`, стили `.hero*`), `tests/check.sh`.

**Interfaces:**
- Produces: в `#hero` внутри `.container` два блока — `<div class="hero__text">` (метка, h1, lead, `.hero__actions`) и `<div class="hero__art art">` (пустой, `<!-- SVG: задача 2 -->`). Класс `.art svg { display:block; width:100%; height:auto; }`. От 900 px `#hero .container` — сетка `1.3fr 1fr`, выравнивание по центру, контейнер `container--wide`; на телефоне `.hero__art` идёт после `.hero__actions`, `max-width: 260px`.

- [ ] **Step 1: Заменить проверку метки и дописать новые** — в `tests/check.sh` строку `check "метка над заголовком" …` заменить на `check "метка с компанией" 'grep -q "class=\"eyebrow\"[^>]*><Компания> · Тренажёр «Трудный покупатель»" $F'`, перед `exit $fail` добавить:

```bash
# --- Иллюстрации, задача 1 ---
check "нет «нашей сети»"          '! grep -qi "нашей сети" $F'
check "Компания в заметке"          'grep -q "книг[аеуи] продаж <компании>" $F'
check "Компания в подвале"          'sed -n "/<footer/,/<\/footer>/p" $F | grep -q "<компания>"'
check "блок картинки в hero"      'sed -n "/id=\"hero\"/,/<\/header>/p" $F | grep -q "class=\"hero__art art\""'
check "svg тянется по ширине"     'grep -Eq "\.art svg *\{[^}]*width: *100%" $F'
```

- [ ] **Step 2: Run** `bash tests/check.sh` — Expected: новые проверки FAIL, прочие PASS.
- [ ] **Step 3: Реализовать** — метка `<Компания> · Тренажёр «Трудный покупатель»`; заметка: «…чек-лист и книгу продаж <компании>: …»; подвал: `Анастасия · руководитель продаж · <компания>`; в `#problem` первый абзац «В каждом салоне…» → «В каждом салоне <компании>…». Разметка и стили `#hero` по Interfaces.
- [ ] **Step 4: Run** `bash tests/check.sh` — Expected: все PASS, код 0.
- [ ] **Step 5: Commit** `git commit -am "Название компании и каркас первого экрана под иллюстрацию"`

---

### Task 2: Иллюстрации — тайный покупатель против телефона и чек-лист

**Files:** Modify `index.html` (`.hero__art`, `#problem`), `tests/check.sh`.

**Interfaces:**
- Consumes: `.hero__art.art`, `.art svg` (Task 1).
- Produces: `<svg class="art-hero" viewBox="0 0 320 200" aria-hidden="true">`; в `#problem` обёртка `<div class="problem__intro">` = `<div class="problem__text">` (h2 + абзацы) + `<div class="problem__art art"><svg class="art-checklist" viewBox="0 0 200 240" aria-hidden="true">`. От 900 px `.problem__intro` — сетка `1fr 200px`; на телефоне картинка над h2, `max-width: 140px`.

- [ ] **Step 1: Дописать проверки**

```bash
# --- Иллюстрации, задача 2 ---
check "svg тайного покупателя"    'grep -q "class=\"art-hero\"" $F'
check "svg чек-листа"             'sed -n "/id=\"problem\"/,/<\/section>/p" $F | grep -q "class=\"art-checklist\""'
check "все svg скрыты от скринридера" '[ $(grep -c "<svg" $F) -eq $(grep -c "<svg[^>]*aria-hidden=\"true\"" $F) ]'
check "в svg нет внешних картинок" '! grep -Eq "<image|xlink:href" $F'
```

- [ ] **Step 2: Run** — Expected: новые FAIL.
- [ ] **Step 3: Нарисовать `art-hero`** — слева: силуэт в шляпе с полями и блокнотом, под ним мини-календарь с двумя отмеченными днями и подпись `<text>2 раза в месяц</text>`; справа: телефон с галочкой в круге и подписью `каждый день`; между ними тонкое «vs» или стрелка. Цвета через `currentColor`/`var(--…)` в атрибутах `style` или классах.
- [ ] **Step 4: Нарисовать `art-checklist`** — планшет с зажимом, три строки: ✓ (бирюза), ✗, ✗ (тёмно-красный `#9F1D1D`, как `.review .miss`).
- [ ] **Step 5: Run** — Expected: все PASS.
- [ ] **Step 6: Commit** `git commit -am "Иллюстрации: тайный покупатель против телефона и чек-лист"`

---

### Task 3: Рамка телефона вокруг диалога и проверка в браузере

**Files:** Modify `index.html` (`#how`), `tests/check.sh`.

**Interfaces:**
- Consumes: `.chat`, `.bubble*`, скрипт анимации (наблюдает `.chat` — не менять).
- Produces: `<div class="phone">` оборачивает существующий `<div class="chat">` (и только его). От 768 px `.phone`: ширина 360 px, по центру, рамка 10–12 px `var(--text)`, скругление 36 px, «чёлка» через `::before`, внутренний фон `var(--bg)`, отступы. До 768 px `.phone` без рамки и отступов (`display: contents` не использовать — сломает IO; просто сброс border/padding/background).

- [ ] **Step 1: Дописать проверку**

```bash
# --- Иллюстрации, задача 3 ---
check "диалог в рамке телефона"   'perl -0777 -ne "exit(/<div class=\"phone\">\s*<div class=\"chat\">/ ? 0 : 1)" $F'
```

- [ ] **Step 2: Run** — Expected: FAIL.
- [ ] **Step 3: Реализовать `.phone`** по Interfaces.
- [ ] **Step 4: Run** `bash tests/check.sh` — Expected: все PASS.
- [ ] **Step 5: Браузер** (Playwright MCP, `file:///Users/anastasia/Desktop/Work/StartUp/landing/index.html`): на 360×740, 390×844, 768×900, 1280×800 — `scrollWidth <= innerWidth`, `#hero .btn` bottom ≤ innerHeight на телефонах; после прокрутки к `.chat` и 4 с у всех `.bubble` opacity `1`; без JS (новый контекст `javaScriptEnabled:false`) и с `reducedMotion:'reduce'` — все `1`; запросов не `file://` — 0. Полностраничные скриншоты 360 и 1280 в scratchpad — просмотреть: картинки не налезают на текст.
- [ ] **Step 6: Исправить найденное** (каждое — сначала проверка, потом правка), повторить Step 4–5.
- [ ] **Step 7: Commit** `git commit -am "Диалог в рамке телефона"`
