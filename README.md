# HIPPIE Memora

MRI 영상에서 해마(hippocampus)를 분할하고 정량적 특징을 분석해 알츠하이머병(AD) 분류를 보조하는 Web·AI 통합 프로토타입입니다.

> 이 저장소는 6인 팀 설계 프로젝트를 포트폴리오 목적으로 재구성한 버전입니다.  
> 연구·교육용 프로토타입이며 실제 의료 진단을 목적으로 하지 않습니다.

## 프로젝트 개요

MRI 영상을 입력받아 해마 영역을 분할하고, 해마 부피·비대칭 지수·ICV 정규화 특징을 계산한 뒤 XGBoost 모델로 CN/AD 분류 결과를 제공하는 파이프라인을 구현했습니다. 분석 결과는 Web 화면에서 MRI 영상과 함께 확인할 수 있습니다.

- **진행 기간:** 2025.09–2025.12
- **참여 인원:** 6명

### 주요 기능

- DICOM 및 NIfTI 형식의 MRI 입력 처리
- HippMapp3r 기반 좌·우 해마 마스크 생성
- 해마 부피, 비대칭 지수 및 ICV 정규화 특징 계산
- XGBoost 기반 CN/AD 분류
- MRI 2D MPR 및 3D 시각화
- 환자별 검사 기록과 분석 결과 저장

## 모델 성능

ADNI baseline 데이터를 활용한 프로젝트 평가 기준으로 다음 성능을 확인했습니다.

| 지표 | 결과 |
| --- | ---: |
| AUC | 약 0.90 |
| Accuracy | 약 0.85 |

OASIS-3 데이터는 외부 데이터 기반 end-to-end 평가를 위한 검증 데이터로 활용했습니다.

## 시스템 흐름

```mermaid
flowchart LR
    A["MRI 업로드"] --> B["데이터 전처리"]
    B --> C["HippMapp3r 해마 분할"]
    C --> D["ICV·해마 특징 추출"]
    D --> E["XGBoost CN/AD 분류"]
    E --> F["FastAPI 분석 API"]
    F --> G["MySQL 결과 저장"]
    F --> H["2D·3D MRI Viewer"]
```

## 담당 역할 및 기여

### 임종서 · ENG1

- HippMapp3r 기반 해마 세그멘테이션 파이프라인 구현
- ICV 계산과 좌·우 해마 부피 산출
- 해마 비대칭 지수 및 ICV 정규화 특징 추출
- XGBoost 모델 학습·평가 및 CN/AD 추론 구성
- AI 처리 결과와 Web 서버 간 연동
- AI 파이프라인 통합 및 결과 검증

### 팀 구성

| 구분 | 이름 | 주요 담당 |
| --- | --- | --- |
| PM | 이시연 | 프로젝트 총괄, 일정 및 리스크 관리 |
| PL | 이효빈 | 팀 리딩, MySQL/DB, MRI 2D·3D Viewer |
| CM | 정가영 | 문서·코드·산출물 버전 관리, 데이터 전처리 |
| QA | 임호현 | E2E 파이프라인 테스트, 모델 검증 |
| ENG1 | 임종서 | 해마 세그멘테이션, ICV·특징 추출, ML 모델, Web 연동 |
| ENG2 | 은승연 | FastAPI 백엔드 |

## 기술 스택

| 영역 | 기술 |
| --- | --- |
| AI/ML | Python, XGBoost, PyTorch, TensorFlow, HippMapp3r |
| Medical Imaging | NiBabel, Nilearn, DICOM, NIfTI |
| Backend | FastAPI, PyMySQL |
| Database | MySQL |
| Frontend | HTML, CSS, JavaScript, Plotly.js, pako |
| Environment | WSL2, Git, GitHub |

## 저장소 구조

```text
HIPPIE_Memora/
├── ai/
│   ├── model/          # 모델 학습·추론 및 XGBoost 모델
│   └── preprocessing/  # 데이터 전처리 코드
├── backend/            # FastAPI 및 AI 파이프라인 연동
├── database/           # 개인정보가 제거된 DB 스키마
├── frontend/           # MRI Viewer와 분석 결과 UI
├── notebooks/          # 특징 추출·시각화·모델 실험
└── tests/              # 단위·통합 테스트 노트북
```

## 실행 환경

### 1. 환경변수 설정

`.env.example`을 복사해 `.env`를 만들고 로컬 DB 접속정보와 실행 경로를 입력합니다.

```bash
cp .env.example .env
```

### 2. Python 패키지 설치

Python 3.10 이상의 가상환경을 권장합니다.

```bash
pip install -r backend/requirements.txt
pip install -r ai/requirements.txt
```

HippMapp3r와 `dcm2niix`는 각 프로젝트의 공식 설치 안내에 따라 별도로 구성해야 합니다.

### 3. 데이터베이스 준비

MySQL에서 `database/schema.sql`을 실행합니다. 공개 저장소에는 실제 또는 시연용 환자 레코드를 포함하지 않습니다.

### 4. FastAPI 실행

```bash
uvicorn backend.main:app --reload
```

### 5. Frontend 실행

```bash
python -m http.server 5500 --directory frontend
```

브라우저에서 `http://127.0.0.1:5500`으로 접속합니다.

## 데이터 및 보안

- ADNI와 OASIS-3 원본 데이터는 각 데이터 제공기관의 이용 조건을 따르며 이 저장소에 포함하지 않습니다.
- DICOM, NIfTI, 환자 정보, 분석 결과, `.env` 및 로컬 DB 파일은 `.gitignore`로 제외합니다.
- Jupyter Notebook의 실행 결과와 로컬 데이터 흔적은 공개 전 제거했습니다.
- 공개된 DB 파일은 테이블 구조만 포함하며 환자 레코드는 포함하지 않습니다.

## 제한 사항

- HippMapp3r 실행을 위한 별도 WSL2/Conda 환경이 필요합니다.
- 학습 데이터와 의료영상은 라이선스 및 개인정보 보호 문제로 제공하지 않습니다.
- 본 결과는 보조 분석용 연구 프로토타입이며 임상적 판단을 대체하지 않습니다.

## 원본 프로젝트 및 참고자료

- 원본 팀 저장소: [euntmddus/2025_HIPPIE_Memora](https://github.com/euntmddus/2025_HIPPIE_Memora)
- HippMapp3r: [mattcieslak/HippMapp3r](https://github.com/mattcieslak/HippMapp3r)
- ADNI: [Alzheimer's Disease Neuroimaging Initiative](https://adni.loni.usc.edu/)
- OASIS-3: [Open Access Series of Imaging Studies](https://www.oasis-brains.org/)
