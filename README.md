# Matrix (Synapse) сервер — быстрый старт

Простой проект для запуска собственного Matrix-сервера (Synapse) для общения с друзьями с помощью Docker. Минимальная конфигурация — один контейнер Synapse с хранением данных в `./data/synapse`.

## Что потребуется

- Docker и Docker Compose
- Доменное имя (например, `matrix.example.com`) и A/AAAA запись на ваш сервер

## Быстрый старт

1) Скопируйте переменные окружения и укажите домен:

```
cp .env.example .env
sed -i '' 's/matrix.example.com/ваш.домен/' .env  # macOS; на Linux используйте sed -i
```

2) Сгенерируйте конфигурацию Synapse (будут созданы ключи и `homeserver.yaml` в `data/synapse`):

```
make gen-config        # или SERVER_NAME=ваш.домен make gen-config
```

3) Подключите PostgreSQL в `data/synapse/homeserver.yaml` до первого запуска:

Минимальный фрагмент для PostgreSQL (замените пароль/логин/БД при необходимости):

```
database:
  name: psycopg2
  args:
    user: "${POSTGRES_USER:-synapse}"
    password: "${POSTGRES_PASSWORD:-change_me_strong}"
    database: "${POSTGRES_DB:-synapse}"
    host: db
    port: 5432
    cp_min: 5
    cp_max: 10
```

Дополнительно проверьте:
- `server_name`: совпадает с вашим доменом
- `listeners`: по умолчанию 8008 (HTTP) и 8448 (TLS). Для продакшена стоит терминировать TLS на прокси (оставив 8008 внутри)
- `registration`: 
  - для закрытой регистрации поставьте `enable_registration: false` (рекомендуется)
  - или задайте `registration_shared_secret` и используйте `register_new_matrix_user`

4) Запустите сервер:

```
docker compose up -d
docker compose logs -f synapse
```

5) Создайте пользователя:

- Обычного:

```
./bin/create-user.sh alice
```

- Админа:

```
make create-user USERNAME=admin ADMIN=1
# или
./bin/create-user.sh admin --admin
```

## Подключение клиентов

- Клиенты (Element и др.) указывают адрес вашего homeserver (например, `https://matrix.example.com`)
- Если у вас нет TLS на самом Synapse, установите обратный прокси с HTTPS, который проксирует на `synapse:8008`

## Рекомендации по продакшену

- Используйте обратный прокси с автоматическим TLS (например, Caddy/Traefik)
- Отключите открытую регистрацию; создавайте пользователей вручную
- Резервное копирование каталога `./data/synapse`
- Для больших комнат и высокой нагрузки используйте PostgreSQL (уже добавлен в docker-compose)
- Бэкапьте `./data/postgres` (снимки тома или `pg_dump`), останавливая сервис на время бэкапа для консистентности, либо используйте бэкап на уровне СУБД

## Структура

- `docker-compose.yml` — запуск Synapse
- `data/synapse/` — конфигурация и ключи (генерируются)
- `data/postgres/` — данные базы PostgreSQL
- `bin/` — вспомогательные скрипты
- `.env(.example)` — переменные окружения (SERVER_NAME)

## Примечания

- В репозиторий не попадают сгенерированные ключи и данные: каталог `data/` игнорируется `.gitignore`
- Образ `matrixdotorg/synapse` официальный; конфиг генерируется командой `generate`
