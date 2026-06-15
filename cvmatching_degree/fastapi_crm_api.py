from typing import Any

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from pydantic import BaseModel, Field


app = FastAPI(
    title="CRM Matching API",
    version="0.1.0",
    description="Expose CRM position data for Dify HTTP Request nodes.",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


class PositionData(BaseModel):
    role_id: str
    education: str = ""
    language: str = ""
    skills: str = ""
    description: str = ""
    files: list[dict[str, Any]] = Field(default_factory=list)


def build_keywords(position: PositionData) -> list[str]:
    raw_values = [
        position.role_id,
        position.education,
        position.language,
        position.skills,
        position.description,
    ]

    keywords: list[str] = []
    for value in raw_values:
        normalized = (
            str(value)
            .replace("\n", ",")
            .replace("、", ",")
            .replace("，", ",")
            .replace("；", ",")
            .replace(";", ",")
        )
        for chunk in normalized.split(","):
            keyword = chunk.strip()
            if keyword and keyword not in keywords:
                keywords.append(keyword)
    return keywords


# Mock store first. If you later want real Firestore, replace this dict with a DB fetch.
POSITIONS: dict[str, PositionData] = {
    "HR": PositionData(
        role_id="HR",
        education="人力資源、企管相關科系",
        language="TOEIC 650+",
        skills="招募, 面試, 勞基法, 薪酬制度",
        description="負責招募流程、面談安排、員工關係與制度維護",
    ),
    "IT": PositionData(
        role_id="IT",
        education="資訊工程、資管相關科系",
        language="英文技術文件閱讀",
        skills="Python, API, Docker, SQL, Git, Linux",
        description="負責後端 API 開發、系統整合、資料庫維護與部署",
    ),
    "FIN": PositionData(
        role_id="FIN",
        education="會計、財務相關科系",
        language="英文財報閱讀",
        skills="報表, 稅務, 預算, 會計, 發票",
        description="負責財務報表編製、預算控管、稅務申報與審計配合",
    ),
    "MKT": PositionData(
        role_id="MKT",
        education="行銷、傳播相關科系",
        language="英文簡報溝通",
        skills="SEO, 廣告投放, 社群行銷, GA4, 文案",
        description="負責品牌活動、數位廣告投放、內容行銷與成效分析",
    ),
}


@app.get("/health")
def health() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/positions")
def list_positions() -> dict[str, list[str]]:
    return {"roles": sorted(POSITIONS.keys())}


@app.get("/api/positions/{role_id}")
def get_position(role_id: str) -> dict[str, Any]:
    normalized_role_id = role_id.upper()
    position = POSITIONS.get(normalized_role_id)
    if not position:
        raise HTTPException(status_code=404, detail=f"role_id '{normalized_role_id}' not found")

    payload = position.model_dump()
    payload["job_description"] = position.description
    payload["keywords"] = build_keywords(position)
    payload["keyword_count"] = len(payload["keywords"])
    return payload


@app.post("/api/positions/{role_id}")
def upsert_position(role_id: str, payload: PositionData) -> dict[str, Any]:
    normalized_role_id = role_id.upper()
    record = payload.model_copy(update={"role_id": normalized_role_id})
    POSITIONS[normalized_role_id] = record
    return {
        "message": "saved",
        "role_id": normalized_role_id,
        "keywords": build_keywords(record),
    }
