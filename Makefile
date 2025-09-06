SHELL := /bin/bash

.PHONY: gen-config up down logs ps create-user db-logs

gen-config:
	@if [ -z "$$SERVER_NAME" ]; then \
		if [ -f .env ]; then export $$(grep -v '^#' .env | xargs); fi; \
	fi; \
	if [ -z "$$SERVER_NAME" ]; then echo "SERVER_NAME не задан. Укажите в .env или передайте SERVER_NAME=..."; exit 1; fi; \
	mkdir -p data/synapse; \
	docker run --rm -it \
	  -e SYNAPSE_SERVER_NAME="$$SERVER_NAME" \
	  -e SYNAPSE_REPORT_STATS=yes \
	  -v "$$PWD/data/synapse:/data" \
	  matrixdotorg/synapse:latest generate

up:
	docker compose up -d

down:
	docker compose down

logs:
	docker compose logs -f --tail=200

ps:
	docker compose ps

# Создание пользователя через утилиту register_new_matrix_user внутри контейнера
# Пример: make create-user USERNAME=alice ADMIN=1
create-user:
	@if [ -z "$$USERNAME" ]; then echo "Укажите USERNAME=..."; exit 1; fi; \
	ADMIN_FLAG=""; \
	if [ "$$ADMIN" = "1" ]; then ADMIN_FLAG="--admin"; fi; \
	docker exec -it matrix-synapse \
	  register_new_matrix_user -c /data/homeserver.yaml $$ADMIN_FLAG http://localhost:8008 \
	  -u "$$USERNAME"

db-logs:
	docker compose logs -f --tail=200 db
