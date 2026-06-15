from fastapi import FastAPI, UploadFile, File, Form, HTTPException
from typing import List, Optional
import requests
import json

app = FastAPI()

@app.get("/")
def root():
    return {"message": "cv matching api is running"}

DIFY_API_KEY_JD = "app-83Gzd1WRrZNdyxWjNod0IxRh"
DIFY_API_KEY_MATCH = "app-FgWPSxjsfIUiX9VrG320SIWo"
DIFY_WORKFLOW_RUN_URL = "http://192.168.1.65/v1/workflows/run"
DIFY_FILE_UPLOAD_URL = "http://192.168.1.65/v1/files/upload"
DIFY_USER = "crm-frontend-user"


def upload_file_to_dify(file_bytes: bytes, filename: str, content_type: str, api_key: str):
    headers = {
        "Authorization": f"Bearer {api_key}"
    }
    files = {
        "file": (filename, file_bytes, content_type)
    }
    data = {
        "user": DIFY_USER
    }

    resp = requests.post(DIFY_FILE_UPLOAD_URL, headers=headers, files=files, data=data, timeout=120)
    if resp.status_code >= 400:
        raise HTTPException(status_code=500, detail=f"Dify file upload failed: {resp.text}")

    return resp.json()


def run_dify_workflow(api_key: str, inputs: dict):
    headers = {
        "Authorization": f"Bearer {api_key}",
        "Content-Type": "application/json"
    }

    payload = {
        "inputs": inputs,
        "response_mode": "blocking",
        "user": DIFY_USER
    }

    resp = requests.post(DIFY_WORKFLOW_RUN_URL, headers=headers, json=payload, timeout=300)
    if resp.status_code >= 400:
        raise HTTPException(status_code=500, detail=f"Dify workflow failed: {resp.text}")

    data = resp.json()

    # Dify 常見回傳結構裡，真正 workflow end 輸出通常在 data.outputs
    outputs = data.get("data", {}).get("outputs", {})
    if not outputs:
        raise HTTPException(status_code=500, detail=f"Dify workflow outputs empty: {data}")

    return outputs


@app.post("/api/resume-match/run")
async def resume_match_run(
    req_id: str = Form(...),
    division: str = Form(...),
    dept: str = Form(...),
    job_title: str = Form(...),
    keywords_raw: str = Form(...),
    files: List[UploadFile] = File(...)
):
    # 1. 先上傳檔案到 Dify
    uploaded_manual_pdf = []
    for f in files:
        file_bytes = await f.read()
        upload_result = upload_file_to_dify(
            file_bytes=file_bytes,
            filename=f.filename,
            content_type=f.content_type or "application/octet-stream",
            api_key=DIFY_API_KEY_MATCH
        )

        uploaded_manual_pdf.append({
            "type": "document",
            "transfer_method": "local_file",
            "upload_file_id": upload_result["id"],
            "name": f.filename
        })

    # 2. 呼叫 JD 提取 workflow
    jd_inputs = {
        "req_id": req_id,
        "division": division,
        "dept": dept,
        "job_title": job_title,
        "keywords_raw": keywords_raw
    }

    jd_outputs = run_dify_workflow(DIFY_API_KEY_JD, jd_inputs)

    # 3. 組合履歷匹配 workflow inputs
    match_inputs = {
        "req_id": req_id,
        "job_key": jd_outputs["job_key"],
        "jd_hash": jd_outputs["jd_hash"],
        "jd_version": jd_outputs["jd_version"],
        "job_title": job_title,
        "division": division,
        "dept": dept,
        "normalized_keywords": jd_outputs["normalized_keywords"],
        "expanded_keywords": jd_outputs["expanded_keywords"],
        "keyword_aliases_flat": jd_outputs["keyword_aliases_flat"],
        "manual_pdf": uploaded_manual_pdf
    }

    match_outputs = run_dify_workflow(DIFY_API_KEY_MATCH, match_inputs)

    return {
        "success": True,
        "message": "match completed",
        "data": {
            "job_profile": {
                "req_id": req_id,
                "job_key": jd_outputs["job_key"],
                "jd_hash": jd_outputs["jd_hash"],
                "jd_version": jd_outputs["jd_version"],
                "normalized_keywords": jd_outputs["normalized_keywords"],
                "expanded_keywords": jd_outputs["expanded_keywords"],
                "keyword_aliases_flat": jd_outputs["keyword_aliases_flat"],
                "job_profile_package": jd_outputs.get("job_profile_package")
            },
            "match_result": match_outputs
        }
    }