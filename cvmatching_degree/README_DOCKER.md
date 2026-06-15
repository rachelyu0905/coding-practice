# Docker setup

## 啟動 FastAPI CRM API

```bash
docker compose up --build
```

API 啟動後可測試：

```bash
curl http://127.0.0.1:8000/health
curl http://127.0.0.1:8000/api/positions/IT
```

## 停止服務

```bash
docker compose down
```

## Dify HTTP Request 設定

如果 Dify 跟這個 API 都跑在 Docker Compose 內，同 network 下可用：

```text
http://crm-api:8000/api/positions/{{role_id}}
```

如果 Dify 在你的主機或別台機器上，請改成你的主機 IP：

```text
http://<your-host-ip>:8000/api/positions/{{role_id}}
```

## 目前限制

目前 `fastapi_crm_api.py` 使用 mock 資料。
下一步可把 `POSITIONS` 改成讀 Firestore，讓 Dify 抓到 CRM 真實資料。
