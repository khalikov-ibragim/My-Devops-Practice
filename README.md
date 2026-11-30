# DevOps Practice — инфраструктура и автоматизация

[English version](./README.en.md)

Учебный репозиторий с инфраструктурой, автоматизацией и утилитами. Приложения вынесены в отдельные репозитории: у каждого свой CI/CD и независимый деплой.

## Что здесь есть

- **`infra/ansible/`** — плейбуки и роли:
  - `site.yml` — установка пакетов, hostname, получение токена k3s с мастера и установка агента на воркерах;
  - `monitoring.yml` — включение `podman-restart.service` и роль `node-exporter`;
  - `roles/node-exporter/` — копирование compose-файла, запуск через `podman-compose`, проверка через `uri`.
- **`infra/monitoring/`** — стек наблюдаемости: Prometheus, Grafana, Alertmanager, node-exporter, Blackbox Exporter. Алерты на доступность хостов и HTTP-эндпоинтов, CPU/RAM/диск/температуру; доставка в Telegram. В `NOTES.md` — разбор реального инцидента с `podman-restart.service` и `Exited (-1)`.
- **`tools/`** — bash-утилиты:
  - `backup.sh <source_dir> [backup_root]` — архив каталога с ротацией; по умолчанию хранятся 3 последние копии в `/var/my_backups`;
  - `Nginx_Logs.sh [pattern]` — без аргументов показывает топ-5 значений поля лога (по умолчанию IP), с аргументом — ищет подстроку. Путь задаётся через `NGINX_LOG`, номер поля — через `NGINX_FIELD`.

## Структура

```text
My-Devops-Practice/
├── infra/
│   ├── ansible/
│   │   ├── inventory.ini
│   │   ├── site.yml
│   │   ├── monitoring.yml
│   │   └── roles/node-exporter/{tasks,vars,files}/
│   ├── monitoring/
│   │   ├── docker-compose.yml
│   │   ├── prometheus.yml
│   │   ├── alert.rules.yml
│   │   ├── alertmanager.yml
│   │   ├── blackbox.yml
│   │   ├── render-alertmanager.sh
│   │   ├── .env.example
│   │   └── NOTES.md
│   ├── docker/            # пока .gitkeep
│   └── docker-compose/    # пока .gitkeep
└── tools/
    ├── backup.sh
    └── Nginx_Logs.sh
```

> Каталоги `infra/docker/` и `infra/docker-compose/` пока являются заглушками. Готовые Dockerfile и Compose-файлы лежат в проектах ниже.

## Связанные проекты

| Репозиторий | Стек | Что делает |
|---|---|---|
| [wordbook](https://github.com/khalikov-ibragim/wordbook) | Node.js, PostgreSQL, LibreTranslate, Cloudflare Tunnel | PWA-словарь EN↔RU с офлайн-режимом, Helm-чарт |
| [site_the_sales](https://github.com/khalikov-ibragim/site_the_sales) | FastAPI, PostgreSQL, Nginx | Магазин, k3s-манифесты, миграции через Kubernetes Job |
| [chat-messenger](https://github.com/khalikov-ibragim/chat-messenger) | Socket.IO, Redis, PostgreSQL | Чат в реальном времени с WebSocket-тестами |
| [file-gallery](https://github.com/khalikov-ibragim/file-gallery) | MinIO S3, PostgreSQL, Helm | Галерея файлов с S3-хранилищем |
| [api-parser](https://github.com/khalikov-ibragim/api-parser) | Python, requests | Выгрузка данных публичного API в CSV |

У всех четырёх приложений общий пайплайн: `push → lint → build → integration tests → push image → deploy`.

## Быстрые проверки

```bash
# Доступность узлов и сервисов
ansible -i infra/ansible/inventory.ini all -m ping -K
kubectl get nodes -o wide

# Мониторинг
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9090/-/healthy
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3000/api/health
ss -tlnp | grep -E ':(3000|9090|9093|9100|9115)\b'
```

Подробности запуска и типичные проблемы — в [`infra/monitoring/NOTES.md`](./infra/monitoring/NOTES.md) и [`infra/monitoring/README.md`](./infra/monitoring/README.md).

## Статус

- [x] CI/CD с линтерами, тестами и деплоем — в репозиториях приложений
- [x] Ansible-плейбуки и роль `node-exporter`
- [x] Мониторинг: Prometheus + Grafana + Alertmanager + Blackbox, алерты в Telegram
- [ ] Terraform: `terraform-practice/main.tf` пока пустой; план — первый VPS в Yandex Cloud (`init/plan/apply/destroy`)
- [ ] Гигиена секретов и откаты в CI — в работе

## Примечания

- Секреты, kubeconfig и `.env` в репозиторий не коммитятся.
- Адреса хостов в `prometheus.yml` статические — это учебный стенд, не service discovery.
