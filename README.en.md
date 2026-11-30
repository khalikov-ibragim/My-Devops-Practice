# DevOps Practice — infrastructure and automation

[Русская версия](./README.md)

A learning repository for infrastructure, automation and utilities. Applications live in their own repositories, each with an independent CI/CD pipeline and deployment.

## What is here

- **`infra/ansible/`** — playbooks and a role:
  - `site.yml` — package installation, hostname setup, reading the k3s token from the master node and joining workers;
  - `monitoring.yml` — enables `podman-restart.service` and applies the `node-exporter` role;
  - `roles/node-exporter/` — copies the compose file, starts it with `podman-compose`, verifies it with the `uri` module.
- **`infra/monitoring/`** — observability stack: Prometheus, Grafana, Alertmanager, node-exporter and Blackbox Exporter. Alerts for host/endpoint availability, CPU, RAM, disk and temperature, delivered to Telegram. `NOTES.md` documents a real `podman-restart.service` / `Exited (-1)` incident.
- **`tools/`** — bash utilities:
  - `backup.sh <source_dir> [backup_root]` — archives a directory with rotation; by default the 3 newest copies are kept in `/var/my_backups`;
  - `Nginx_Logs.sh [pattern]` — without arguments it shows the top-5 values of a log field (IP by default); with an argument it searches for a substring. Set the log path with `NGINX_LOG` and the field number with `NGINX_FIELD`.

## Structure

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
│   ├── docker/            # .gitkeep only
│   └── docker-compose/    # .gitkeep only
└── tools/
    ├── backup.sh
    └── Nginx_Logs.sh
```

> `infra/docker/` and `infra/docker-compose/` are placeholders for now. Ready-to-use Dockerfiles and Compose files are in the application repositories below.

## Related projects

| Repository | Stack | Description |
|---|---|---|
| [wordbook](https://github.com/khalikov-ibragim/wordbook) | Node.js, PostgreSQL, LibreTranslate, Cloudflare Tunnel | Offline-first EN↔RU PWA dictionary with a Helm chart |
| [site_the_sales](https://github.com/khalikov-ibragim/site_the_sales) | FastAPI, PostgreSQL, Nginx | Store with k3s manifests and DB migrations via a Kubernetes Job |
| [chat-messenger](https://github.com/khalikov-ibragim/chat-messenger) | Socket.IO, Redis, PostgreSQL | Real-time chat with WebSocket integration tests |
| [file-gallery](https://github.com/khalikov-ibragim/file-gallery) | MinIO S3, PostgreSQL, Helm | File gallery backed by S3-compatible storage |
| [api-parser](https://github.com/khalikov-ibragim/api-parser) | Python, requests | Public API data exported to CSV |

All four applications share the same pipeline: `push → lint → build → integration tests → push image → deploy`.

## Quick checks

```bash
ansible -i infra/ansible/inventory.ini all -m ping -K
kubectl get nodes -o wide

curl -s -o /dev/null -w '%{http_code}\n' http://localhost:9090/-/healthy
curl -s -o /dev/null -w '%{http_code}\n' http://localhost:3000/api/health
ss -tlnp | grep -E ':(3000|9090|9093|9100|9115)\b'
```

See [`infra/monitoring/NOTES.md`](./infra/monitoring/NOTES.md) and [`infra/monitoring/README.md`](./infra/monitoring/README.md) for setup details and troubleshooting.

## Status

- [x] CI/CD with linters, tests and deployment — in the application repositories
- [x] Ansible playbooks and the `node-exporter` role
- [x] Monitoring: Prometheus + Grafana + Alertmanager + Blackbox, Telegram alerts
- [ ] Terraform: `terraform-practice/main.tf` is still empty; next step — a first VPS in Yandex Cloud (`init/plan/apply/destroy`)
- [ ] Secrets hygiene and CI rollbacks — in progress

## Notes

- Secrets, kubeconfig files and `.env` are never committed.
- Target addresses in `prometheus.yml` are static — this is a lab stand, not service discovery.
