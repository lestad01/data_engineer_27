# Шпаргалка: Bash · Git · Docker

> Составлена 28.12.2026. Держи под рукой во время уроков Модуля 0.
> **Важно для Windows:** команды Bash выполняй в **WSL** (открой терминал Ubuntu: `wsl` в PowerShell или из меню «Пуск»). В PowerShell работают `ls`, `cd`, `cat` (алиасы), но `grep`, `sed`, `awk`, пайпы — нет. Git и Docker-команды одинаковы везде.

---

# 1. BASH (терминал Linux)

### Навигация

| Команда | Что делает |
|---|---|
| `pwd` | где я сейчас (путь) |
| `ls -la` | список файлов, включая скрытые, с правами |
| `cd папка` | перейти в папку |
| `cd ..` | на уровень вверх |
| `cd ~` | в домашнюю папку |
| `cd -` | вернуться в предыдущую папку |
| `Ctrl+C` | прервать команду |
| `Ctrl+L` | очистить экран |
| `Ctrl+R` | поиск по истории команд |
| `Tab` | автодополнение |

### Файлы и папки

| Команда | Что делает |
|---|---|
| `touch file.txt` | создать пустой файл |
| `mkdir -p a/b/c` | создать папки (и все промежуточные) |
| `cp -r src/ dst/` | копировать (с `-r` — рекурсивно) |
| `mv file.txt dir/` | переместить / переименовать (`mv old new`) |
| `rm file.txt` | удалить файл |
| `rm -r dir/` | удалить папку рекурсивно (⚠️ `rm -rf` — без вопросов и без возврата!) |
| `cat file.txt` | показать содержимое |
| `less file.txt` | листать большой файл (выход — `q`) |
| `head -n 20 file` | первые 20 строк |
| `tail -n 20 file` | последние 20 строк |
| `tail -f log.txt` | «следить» за файлом в реальном времени |
| `wc -l file.txt` | число строк (слово — `-w`) |
| `du -sh *` | сколько весит каждая папка/файл |
| `df -h` | свободное место на диске |

### Поиск и обработка текста

| Команда | Что делает |
|---|---|
| `grep "error" log.txt` | найти строки по шаблону |
| `grep -rn "SELECT" .` | рекурсивно по папке, с номерами строк |
| `find . -name "*.sql"` | найти файлы по имени |
| `sort file` | отсортировать строки |
| `uniq -c` | посчитать повторы подряд (обычно после `sort`) |
| `sed -n '1,5p' file` | показать строки 1–5 |
| `awk '{print $1}' file` | вывести первое поле каждой строки |
| `cut -d',' -f1 file.csv` | первое поле из CSV (разделитель — запятая) |

### Пайпы и редиректы — «конструктор» из команд

| Синтаксис | Что делает |
|---|---|
| `cmd1 \| cmd2` | вывод cmd1 → на вход cmd2 |
| `cmd > file` | записать вывод в файл (перезапись) |
| `cmd >> file` | дописать в конец файла |
| `cmd 2>&1` | ошибки тоже направить в вывод |
| `cmd > /dev/null` | выбросить вывод в «мусорку» |
| `cmd1 && cmd2` | cmd2 выполнится, только если cmd1 успешна |
| `cmd1 \|\| cmd2` | cmd2 выполнится, только если cmd1 упала |

**Классический однострочник** — топ частых слов в файле:

```bash
cat log.txt | grep -o 'GET\|POST' | sort | uniq -c | sort -rn | head
```

читается так: показать файл → вытащить слова GET/POST → отсортировать → посчитать повторы → отсортировать по убыванию → взять топ-10.

### Права и процессы

| Команда | Что делает |
|---|---|
| `chmod +x script.sh` | разрешить исполнение скрипта |
| `ps aux \| grep python` | найти процессы |
| `top` / `htop` | монитор процессов (выход — `q`) |
| `kill 1234` | завершить процесс по PID (мягко) |
| `kill -9 1234` | убить процесс жёстко |
| `Ctrl+Z` → `bg` / `fg` | свернуть процесс → в фон / вернуть |

### Сеть, ssh, окружение

| Команда | Что делает |
|---|---|
| `curl -s URL` | запросить URL и показать ответ |
| `curl -I URL` | только заголовки ответа |
| `curl -s URL \| head` | обрезать вывод |
| `ping host` | проверить доступность |
| `ssh user@host` | подключиться по SSH |
| `scp file user@host:/path` | скопировать файл на сервер |
| `echo $PATH` | значение переменной окружения |
| `export VAR=value` | задать переменную в текущей сессии |
| `env` | все переменные окружения |
| `crontab -l` / `crontab -e` | посмотреть / редактировать расписание |
| `ss -tulpn \| grep 5432` | кто слушает порт 5432 |

**Каркас bash-скрипта:**

```bash
#!/usr/bin/env bash
set -euo pipefail     # упасть при ошибке, при необъявленной переменной, при ошибке в пайпе
echo "Привет, data engineer!"
```

---

# 2. GIT

### Настройка (один раз)

| Команда | Что делает |
|---|---|
| `git config --global user.name "Имя"` | имя автора коммитов |
| `git config --global user.email "mail"` | почта |
| `git config --global init.defaultBranch main` | ветка по умолчанию — main |
| `git config --list` | проверить настройки |

### Ежедневный цикл (90% работы)

| Команда | Что делает |
|---|---|
| `git status` | что изменилось, что готово к коммиту |
| `git diff` | показать изменения (до `add`) |
| `git diff --staged` | показать изменения, готовые к коммиту |
| `git add file` / `git add .` | подготовить к коммиту (в staging) |
| `git commit -m "feat: добавил даг"` | зафиксировать версию |
| `git log --oneline --graph --all` | история коммитов компактно |
| `git show abc1234` | что именно изменилось в коммите |
| `git push` | отправить на GitHub |
| `git pull` | забрать чужие изменения (fetch + merge) |

> Цикл: **изменил → `git add` → `git commit` → `git push`**. Всё.

### Ветки

| Команда | Что делает |
|---|---|
| `git branch` | список веток (текущая со звёздочкой) |
| `git switch -c feature/x` | создать ветку и перейти в неё (старое: `git checkout -b`) |
| `git switch main` | перейти на ветку main |
| `git merge feature/x` | влить ветку в текущую |
| `git rebase main` | «переложить» свои коммиты на свежий main |
| `git branch -d feature/x` | удалить ветку (после merge) |
| `git push -u origin feature/x` | отправить новую ветку на GitHub и запомнить связь |

### Отменить / исправить

| Команда | Что делает |
|---|---|
| `git restore file` | выбросить изменения в файле (вернуть как было) |
| `git restore --staged file` | убрать файл из staging (коммит не сделан) |
| `git commit --amend -m "новый текст"` | исправить последний коммит (⚠️ только если ещё не pushed) |
| `git reset --soft HEAD~1` | отменить последний коммит, изменения сохранить в staged |
| `git restore --source=HEAD~1 file` | вернуть файл из прошлого коммита |
| `git revert abc1234` | безопасно отменить коммит новым коммитом (можно после push) |
| `git stash` / `git stash pop` | временно спрятать/вернуть незакоммиченные изменения |
| `git reset --hard` | ⚠️ стереть все изменения до последнего коммита (невосстановимо) |

**Правило безопасности:** `reset` — только для локальной истории до push; для уже запушенного — `revert`.

### Удалённый репозиторий и классический сценарий

| Команда | Что делает |
|---|---|
| `git clone git@github.com:ник/репо.git` | склонировать репозиторий |
| `git remote -v` | какие remote подключены |
| `git remote add origin URL` | привязать репозиторий на GitHub |
| `git push -u origin main` | первый push ветки main |

```bash
# Сценарий «новая фича» (мы так будем делать уроки):
git switch main
git pull                          # забрать свежий main
git switch -c feature/lesson-0-3  # новая ветка
# ... правим файлы ...
git add .
git commit -m "feat: добавил шпаргалку"
git push -u origin feature/lesson-0-3
# → на GitHub нажать «Compare & pull request» → Merge
```

### .gitignore — что НЕ коммитить

```gitignore
.env            # секреты, токены, пароли
.venv/          # виртуальное окружение Python
__pycache__/    # кэш Python
*.log           # логи
data/*.csv      # большие данные (или через git-lfs)
.idea/ .vscode/ # настройки IDE (по желанию)
```

---

# 3. DOCKER

> **Образ** = «чертёж» (класс). **Контейнер** = запущенный по чертежу экземпляр (объект).
> Один образ → сколько угодно контейнеров.

### Образы

| Команда | Что делает |
|---|---|
| `docker images` | локальные образы |
| `docker pull postgres:16` | скачать образ из реестра |
| `docker rmi ИМЯ` | удалить образ |
| `docker build -t myapp:0.1 .` | собрать образ из Dockerfile в текущей папке |

### Контейнеры: жизнь и смерть

| Команда | Что делает |
|---|---|
| `docker ps` | запущенные контейнеры |
| `docker ps -a` | + остановленные |
| `docker run ...` | создать контейнер из образа и запустить |
| `docker stop pg-learn` | остановить (аккуратно, SIGTERM; `-t 5` — таймаут) |
| `docker start pg-learn` | запустить остановленный |
| `docker restart pg-learn` | перезапустить |
| `docker rm pg-learn` | удалить контейнер (⚠️ `-f` — принудительно, даже запущенный) |
| `docker logs -f --tail 100 pg-learn` | смотреть логи (f — следить в реальном времени) |
| `docker exec -it pg-learn bash` | зайти внутрь контейнера (выход — `exit`) |
| `docker stats` | потребление CPU/RAM контейнерами |
| `docker inspect pg-learn` | вся информация о контейнере (JSON) |

⚠️ `stop` ≠ `rm`: после stop контейнер и данные живы, `start` всё вернёт.

### Наш контейнер (пример из курса)

```bash
# создать и запустить PostgreSQL
docker run --name pg-learn \
  -e POSTGRES_PASSWORD=postgres \
  -e POSTGRES_DB=study \
  -p 5432:5432 \
  -d postgres:16

docker exec -it pg-learn psql -U postgres -d study   # зайти в базу
docker stop pg-learn                                  # остановить
docker start pg-learn                                 # снова запустить
```

### Флаги `docker run`, которые надо знать

| Флаг | Что значит |
|---|---|
| `-d` | запустить в фоне (detached) |
| `--name pg-learn` | имя контейнера |
| `-p 5432:5432` | пробросить порт: **хост:контейнер** (если 5432 занят — `-p 5433:5432`) |
| `-e ПЕРЕМЕННАЯ=значение` | переменная окружения (для postgres — пароль, имя БД) |
| `-v pgdata:/var/lib/postgresql/data` | том: данные переживут удаление контейнера |
| `--rm` | удалить контейнер после остановки (для разовых запусков) |
| `-it` | интерактивно с терминалом (обычно с `bash`/`psql` в конце) |
| `--network mynet` | подключить к сети docker |

### Тома и сети

| Команда | Что делает |
|---|---|
| `docker volume ls` | список томов |
| `docker volume create pgdata` | создать том |
| `docker volume rm pgdata` | удалить том (данные пропадут) |
| `docker network ls` | список сетей |
| `docker network create mynet` | создать сеть |
| `docker network inspect mynet` | кто в сети |

> Данные контейнера без тома — в «слое» контейнера. Удалил контейнер (`docker rm`) — данные ушли. С явным томом (`-v pgdata:/...`) — живут отдельно и переживают пересоздание контейнера.

### Docker Compose — несколько контейнеров одним файлом

| Команда | Что делает |
|---|---|
| `docker compose up -d` | поднять всё из docker-compose.yml в фоне |
| `docker compose up -d --build` | + пересобрать образы |
| `docker compose ps` | что запущено |
| `docker compose logs -f` | логи всех сервисов |
| `docker compose exec postgres bash` | зайти внутрь сервиса `postgres` |
| `docker compose down` | остановить и удалить контейнеры |
| `docker compose down -v` | ⚠️ + удалить тома (**данные пропадут**) |
| `docker compose restart` | перезапустить всё |

Минимальный `docker-compose.yml` (наш Postgres в файле):

```yaml
services:
  postgres:
    image: postgres:16
    container_name: pg-learn
    environment:
      POSTGRES_PASSWORD: postgres
      POSTGRES_DB: study
    ports:
      - "5432:5432"
    volumes:
      - pgdata:/var/lib/postgresql/data

volumes:
  pgdata:
```

### Dockerfile — как собрать свой образ

```dockerfile
FROM python:3.12-slim          # базовый образ
WORKDIR /app                   # рабочая папка внутри образа
COPY requirements.txt .        # копируем файл зависимостей
RUN pip install --no-cache-dir -r requirements.txt   # выполняем при сборке
COPY . .                       # копируем остальной код
CMD ["python", "main.py"]      # команда при запуске контейнера
```

```bash
docker build -t my-script .    # собрать
docker run --rm my-script      # запустить и удалить после выполнения
```

### Уборка (когда место кончилось)

| Команда | Что делает |
|---|---|
| `docker system df` | показать, что занимает место |
| `docker container prune` | удалить все остановленные контейнеры |
| `docker system prune` | удалить мусор (остановленные контейнеры, сети, кэш) |
| `docker system prune -a --volumes` | ⚠️ вообще всё неиспользуемое, включая образы и тома |

---

# 4. PowerShell ↔ Bash (Windows-специфика)

| Bash (WSL) | PowerShell |
|---|---|
| `ls -la` | `ls` (или `Get-ChildItem`) |
| `cat file` | `Get-Content file` |
| `cat file \| docker exec -i ...` | `Get-Content -Encoding UTF8 file \| docker exec -i ...` |
| `VAR=value cmd` | `$env:VAR="value"; cmd` |
| `echo $HOME` | `echo $env:USERPROFILE` |
| `grep -r "x" .` | `Select-String -Path .\* -Pattern "x"` |

Практический вывод: **Bash-команды из уроков выполняй в WSL** (терминал Ubuntu), а Docker/Git — где удобнее (они одинаковы).

---

# 5. Частые путаницы — мини-словарь

| Вопрос | Ответ |
|---|---|
| `git add` vs `git commit` | add — «положить в корзину», commit — «оплатить покупку» (зафиксировать) |
| `git fetch` vs `git pull` | fetch — только скачать; pull — скачать и сразу влить (merge) |
| `git reset` vs `git revert` | reset — переписать историю (локально, до push); revert — отменить коммит новым коммитом (безопасно) |
| `git switch` vs `git checkout` | одно и то же для веток; switch — современнее |
| `docker stop` vs `docker rm` | stop — выключить; rm — удалить (данные без тома пропадут) |
| `docker rm` vs `docker rmi` | rm — контейнер; rmi — образ |
| `-p 5432:5432` | слева порт твоей машины, справа — контейнера |
| `docker compose down` vs `down -v` | без `-v` тома (данные) остаются; с `-v` — удаляются |
