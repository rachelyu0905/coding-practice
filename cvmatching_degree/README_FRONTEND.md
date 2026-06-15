# Frontend setup

目前前端 mock 頁面改為單檔模式，不再使用 Vite。

## 1. 啟動靜態伺服器

```bash
python3 -m http.server 5173
```

## 2. 開啟頁面

```text
http://127.0.0.1:5173/standalone-crm.html
```

## 3. 說明

- 頁面檔案是 `standalone-crm.html`
- 資料會暫存在瀏覽器 `localStorage`
- 這是 CRM 前端模擬頁面，不需要 npm、React 或 Vite

## 4. Python 虛擬環境

如果要跑 FastAPI：

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements-fastapi.txt
```
