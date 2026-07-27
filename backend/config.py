"""Application configuration loaded from environment variables."""

import os
from pathlib import Path

import xgboost as xgb
import pymysql
from dotenv import load_dotenv


PROJECT_ROOT = Path(__file__).resolve().parents[1]
load_dotenv(PROJECT_ROOT / ".env")

# DB 설정
DB_CONFIG = {
    "host": os.getenv("DB_HOST", "127.0.0.1"),
    "port": int(os.getenv("DB_PORT", "3306")),
    "user": os.getenv("DB_USER", "memora"),
    "password": os.getenv("DB_PASSWORD", ""),
    "db": os.getenv("DB_NAME", "memora_db"),
    "charset": "utf8mb4",
    "cursorclass": pymysql.cursors.DictCursor,
}

# 모델 / 도구 경로
MODEL_PATH = PROJECT_ROOT / os.getenv("MODEL_PATH", "ai/model/xgb_hippo.json")
DCM2NIIX_BIN = os.getenv("DCM2NIIX_BIN", "dcm2niix")

# WSL + HippMapp3r
HIPPMAPP3R_ENV_NAME = os.getenv("HIPPMAPP3R_ENV_NAME", "hippmapp3r")
CONDA_INIT = os.getenv(
    "CONDA_INIT",
    "source ~/miniconda3/etc/profile.d/conda.sh",
)

# 업로드 루트
UPLOAD_DIR = PROJECT_ROOT / os.getenv("UPLOAD_DIR", "uploads")
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

# ICV fallback (mm3)
ICV_FALLBACK_DEFAULT = 1_500_000.0

# XGBoost 모델 (프로세스당 1회 로드)
xgb_model = xgb.XGBClassifier()
xgb_model.load_model(MODEL_PATH)

# 분류 피처 컬럼 순서
FEATURE_COLS = [
    "left_hipp_vol_mm3",
    "right_hipp_vol_mm3",
    "total_hipp_vol_mm3",
    "asymmetry_index",
    "left_hipp_vol_icv_norm",
    "right_hipp_vol_icv_norm",
    "total_hipp_vol_icv_norm",
    "AGE",
    "APOE4",
    "SEX_FEMALE",
]
