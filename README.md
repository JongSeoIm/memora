# Memora

> MRI 영상에서 해마 영역을 분할하고 정량 특징과 CN/AD 모델 출력을 Web 화면에서 확인하는 Web·AI 통합 프로토타입

<p align="center">
  <img src="https://img.shields.io/badge/HTML5-E34F26?style=flat-square&logo=html5&logoColor=white" alt="HTML5">
  <img src="https://img.shields.io/badge/CSS3-1572B6?style=flat-square&logo=css&logoColor=white" alt="CSS3">
  <img src="https://img.shields.io/badge/JavaScript-F7DF1E?style=flat-square&logo=javascript&logoColor=111" alt="JavaScript">
  <img src="https://img.shields.io/badge/Python-3776AB?style=flat-square&logo=python&logoColor=white" alt="Python">
  <img src="https://img.shields.io/badge/FastAPI-009688?style=flat-square&logo=fastapi&logoColor=white" alt="FastAPI">
  <img src="https://img.shields.io/badge/XGBoost-FF6600?style=flat-square" alt="XGBoost">
  <img src="https://img.shields.io/badge/MySQL-4479A1?style=flat-square&logo=mysql&logoColor=white" alt="MySQL">
  <img src="https://img.shields.io/badge/Docker-2496ED?style=flat-square&logo=docker&logoColor=white" alt="Docker">
  <img src="https://img.shields.io/badge/Plotly-3F4F75?style=flat-square&logo=plotly&logoColor=white" alt="Plotly">
</p>

- 진행 기간: 2025.08 – 2025.11
- 참여 인원: 6명

## 문제와 목적

Memora는 MRI 해마 영역의 부피 차이와 시점별 변화를 정량적으로 확인할 수 있도록 Web 흐름으로 연결합니다.

1. T1 MRI를 NIfTI로 준비합니다.
2. HippMapp3r로 좌·우 해마 마스크를 생성합니다.
3. 해마 부피와 비대칭 지수, ICV 정규화 값을 계산합니다.
4. 정량 특징과 임상·인구학적 변수를 XGBoost 모델에 입력해 CN/AD 모델 출력을 생성합니다.
5. 원본 MRI, 해마 마스크, 정량 지표와 검사 이력을 Web 화면에 표시합니다.

모델 출력은 분석 파이프라인을 확인하기 위한 연구용 결과이며 의료진의 판단이나 임상 검사를 대체하지 않습니다.

## 데이터셋 및 클래스 구성

- **데이터셋**: [ADNI (Alzheimer's Disease Neuroimaging Initiative)](https://adni.loni.usc.edu/)
- **출처**: USC LONI의 Image & Data Archive(IDA)를 통해 접근 승인을 받아 제공되는 연구용 데이터
- **활용 데이터**: ADNI의 3D T1 MRI와 `ADNIMERGE.csv` 메타데이터
- **클래스**: `CN`(Cognitively Normal), `AD`(Alzheimer's Disease)
- **라벨 구성**: 코드에서 원래 진단 레이블 `CN`과 `AD`를 각각 `0`, `1`로 매핑
- **활용 범위**: 해마 분할·부피 정량화와 10개 입력 특징 기반 XGBoost 추론
- **선정 기준**: 해마 정량 특징과 진단 레이블을 동일한 기준으로 연결하기 위해 ADNI의 원래 진단 레이블 체계를 사용

## 시스템 구조

FastAPI 백엔드는 MRI 분석과 XGBoost 추론 결과를 MySQL과 Web Viewer에 연계합니다.

<table align="center">
  <thead>
    <tr>
      <th width="200">구성 요소</th>
      <th width="600">실제 역할</th>
      <th width="400">코드 근거</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Web Client</td>
      <td>환자 조회, MRI 업로드, 검사 이력과 2D·3D 결과</td>
      <td><a href="frontend/"><code>frontend/</code></a></td>
    </tr>
    <tr>
      <td>FastAPI</td>
      <td>파일 업로드, 파이프라인 호출, 검사·시각화 API</td>
      <td><a href="backend/main.py"><code>backend/main.py</code></a></td>
    </tr>
    <tr>
      <td>MRI 파이프라인</td>
      <td>DICOM ZIP 변환, HippMapp3r 실행, 모델 추론</td>
      <td><a href="backend/mri_pipeline.py"><code>backend/mri_pipeline.py</code></a></td>
    </tr>
    <tr>
      <td>MySQL</td>
      <td>환자, 검사 시점, 모델 출력과 정량 지표 저장</td>
      <td><a href="database/schema.sql"><code>database/schema.sql</code></a></td>
    </tr>
    <tr>
      <td>XGBoost</td>
      <td>10개 입력 특징으로 CN/AD 클래스 확률 생성</td>
      <td><a href="ai/model/xgb_hippo_features.json"><code>ai/model/xgb_hippo_features.json</code></a></td>
    </tr>
  </tbody>
</table>

## 핵심 기능과 확인 가능한 결과

### MRI 입력과 해마 분할

- `.nii`, `.nii.gz` NIfTI 영상과 DICOM 파일을 묶은 `.zip` 업로드를 받습니다.
- ZIP 입력은 `dcm2niix`로 NIfTI로 변환합니다.
- 실행 중인 `hippmapp3r` Docker 컨테이너를 호출해 좌·우 해마 마스크를 생성합니다.
- 각 마스크에서 가장 큰 연결 성분만 남기고 좌·우 마스크를 분리합니다.

### 정량 특징과 모델 출력

공개된 XGBoost 모델은 다음 10개 특징을 입력으로 사용합니다.

<table align="center">
  <thead>
    <tr>
      <th width="300">구분</th>
      <th width="900">특징</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>해마 부피</td>
      <td>좌측, 우측, 전체 해마 부피 (<code>mm³</code>)</td>
    </tr>
    <tr>
      <td>형태 차이</td>
      <td>좌·우 해마 비대칭 지수</td>
    </tr>
    <tr>
      <td>ICV 보정</td>
      <td>좌측, 우측, 전체 해마 부피의 ICV 정규화 값</td>
    </tr>
    <tr>
      <td>임상·인구학 정보</td>
      <td>나이, APOE4, 성별</td>
    </tr>
  </tbody>
</table>

### 성능 평가와 연구 재검증

ADNI T1 MRI를 대상으로 프로젝트에서는 고정 테스트 세트로, 이후 개인 연구에서는 10-fold 교차검증으로 평가했습니다.

<table align="center">
  <thead>
    <tr><th align="center" width="240">구분</th><th align="center" width="480">프로젝트 (2025)</th><th align="center" width="480">연구 재검증 (2026.01)</th></tr>
  </thead>
  <tbody>
    <tr><td align="center">표본</td><td align="center">474 샘플</td><td align="center">485명</td></tr>
    <tr><td align="center">선정</td><td align="center">좌·우 1,000 voxel 미만 분할 실패 60개 제외</td><td align="center">대상자별 baseline 스캔, 결측 없는 대상자</td></tr>
    <tr><td align="center">결측 처리</td><td align="center">중앙값 대체</td><td align="center">대상자 제외</td></tr>
    <tr><td align="center">평가</td><td align="center">층화 8:2 분할 1회</td><td align="center">10-fold 평균</td></tr>
    <tr><td align="center">AUC</td><td align="center">0.904</td><td align="center">0.943</td></tr>
    <tr><td align="center">Accuracy</td><td align="center">0.853</td><td align="center">0.873</td></tr>
    <tr><td align="center">Sensitivity</td><td align="center">0.830</td><td align="center">0.855</td></tr>
    <tr><td align="center">Specificity</td><td align="center">0.860</td><td align="center">0.884</td></tr>
  </tbody>
</table>

- 프로젝트 모델은 `RandomizedSearchCV` 40회 × 5-fold로 하이퍼파라미터를 탐색, 테스트 95건 중 81건을 맞혔습니다.
- 연구 재검증은 해마 특징(Base)에 나이, 성별, APOE4를 단계적으로 추가하며 XGBoost와 Random Forest를 같은 표본에서 비교했습니다. 최종 변수 세트에서 XGBoost가 AUC 0.943±0.032, BAcc 0.869±0.041로 가장 높았고, Random Forest는 AUC 0.935±0.030, BAcc 0.844±0.052였습니다.
- 수치는 프로젝트 발표와 연구인턴십 보고 기록이며, 연구 재검증 코드는 이 저장소에 포함되어 있지 않습니다. ADNI 내부 평가 결과이며 다른 기관·장비의 MRI나 임상 진단 성능으로 해석할 수 없습니다.

### Web 표시와 기록

- Axial, Sagittal, Coronal 방향의 NIfTI 2D MPR
- 해마 마스크 기반 Plotly 3D mesh
- 좌·우 및 전체 해마 부피, ICV 정규화 값과 Z-score 표시
- 환자별 검사 이력 조회와 상세 소견 저장

### 실제 구현 화면

아래는 실제 구현 화면입니다. 화면에 사용된 MRI 영상은 실제 환자 영상이 아닌 예시 데이터입니다.

<table align="center">
  <thead>
    <tr><th align="center" colspan="2" width="1200">전체 화면</th></tr>
  </thead>
  <tbody>
    <tr><td align="center" colspan="2"><img src="docs/images/hippie-main-screen.png" alt="HIPPIE 전체 화면: 환자 목록, 영상 뷰어, 환자 정보와 영상 분석 지표" width="100%"></td></tr>
    <tr><th align="center" width="600">2D 분석 화면</th><th align="center" width="600">3D 분석 화면</th></tr>
    <tr>
      <td align="center"><img src="docs/images/hippie-main-2d-analysis.png" alt="HIPPIE 2D 분석 화면" width="100%"></td>
      <td align="center"><img src="docs/images/hippie-3d-analysis.png" alt="HIPPIE 3D 분석 화면" width="100%"></td>
    </tr>
  </tbody>
</table>

## 내가 담당한 역할 · ENG1

- HippMapp3r 기반 좌·우 해마 분할 흐름 구성과 라벨별 최대 연결 성분 후처리, 분할 실패 영상 제외 기준 설정
- ICV와 좌·우·전체 해마 부피 계산
- 비대칭 지수와 ICV 정규화 특징 구성
- XGBoost 학습·추론 코드와 입력 특징 정의, 층화 분할과 하이퍼파라미터 탐색
- AI 처리 결과를 FastAPI와 Web 화면에 연결하는 통합 작업
- 프로젝트 이후 KY RISE 연구인턴십에서 10-fold 교차검증, Random Forest 비교와 변수 단계별 실험으로 모델 재검증

## 실행·재현 방법

### 사전 조건

- Python 환경
- MySQL
- Docker와 실행 중인 `hippmapp3r` 컨테이너
- DICOM ZIP을 사용할 경우 `dcm2niix`

저장소에는 Python 버전 고정 정보, HippMapp3r 컨테이너 생성 명령과 Docker Compose 설정이 없습니다. 환경 구성 시 [HippMapp3r 공식 설치 문서](https://hippmapp3r.readthedocs.io/en/latest/installation.html)를 함께 확인해야 합니다.

### 1. 환경변수 설정

`.env.example`을 복사해 `.env`를 만들고 DB 접속 정보와 로컬 실행 환경을 입력합니다.

```bash
cp .env.example .env
```

`.env`에는 실제 계정 정보나 비밀값을 커밋하지 않습니다.

### 2. Python 패키지 설치

Web API 실행에 필요한 패키지는 다음과 같이 설치합니다.

```bash
pip install -r backend/requirements.txt
```

전처리·학습 Notebook까지 실행하려면 AI 패키지를 추가로 설치합니다.

```bash
pip install -r ai/requirements.txt
```

### 3. 데이터베이스 준비

MySQL에서 `database/schema.sql`을 실행합니다.

```bash
mysql -u <user> -p < database/schema.sql
```

스키마에는 환자 레코드나 시연 데이터가 포함되어 있지 않습니다. 현재 UI에서 분석하려면 재배포 권한이 있는 비식별 합성 환자 레코드를 별도로 준비해야 합니다.

### 4. HippMapp3r 준비

백엔드는 이름이 `hippmapp3r`인 실행 중인 Docker 컨테이너에 다음 형태로 요청합니다.

```text
docker exec hippmapp3r ./entrypoint.sh /data/<input> /data/pred.nii.gz
```

입력 영상이 컨테이너의 `/data`에서 보이도록 볼륨을 연결해야 합니다. 이 저장소는 컨테이너 이미지, 시작 명령과 볼륨 구성을 제공하지 않으므로 현재 상태만으로는 이 단계를 그대로 재현할 수 없습니다.

### 5. Web 실행

FastAPI 서버를 실행합니다.

```bash
uvicorn backend.main:app --reload
```

별도 터미널에서 정적 Web 서버를 실행합니다.

```bash
python -m http.server 5500 --directory frontend
```

브라우저에서 `http://127.0.0.1:5500`으로 접속합니다.

## 제한 사항과 출처

### 재현 및 해석의 제한

- 학습 데이터, 분할 결과, 실행 로그와 평가 출력이 공개되어 있지 않아 위 성능 수치를 독립적으로 재현할 수 없습니다.
- `tests/`는 실행 출력이 제거된 검증용 Jupyter Notebook이며 자동화된 테스트 결과를 제공하지 않습니다.
- ICV 자동 계산에 실패하면 코드가 `1,500,000 mm³` 고정값을 사용합니다.
- Z-score 계산에 사용되는 정상군 평균과 표준편차는 코드에 상수로 정의되어 있으며 공개 데이터와 산출 과정이 함께 제공되지 않습니다.
- `.env.example`에는 WSL2·Conda 설정값이 남아 있지만 현재 통합 파이프라인은 Docker를 호출합니다.

### 의료정보와 데이터 이용 조건

- 실제 DICOM·NIfTI, 환자 정보, 분석 결과와 로컬 DB는 저장소에 포함하지 않습니다.
- [ADNI](https://adni.loni.usc.edu/) 데이터는 접근 승인과 [Data Use Agreement](https://adni.loni.usc.edu/wp-content/themes/adni_2023/documents/ADNI_Data_Use_Agreement.pdf)를 따라야 하며 원본 데이터의 재배포가 금지됩니다.
- [OASIS](https://www.oasis-brains.org/) 데이터도 해당 [Data Use Agreement](https://www.oasis-brains.org/#access)에 따라 접근·사용하고 결과 공개 시 요구되는 출처를 표시해야 합니다.
- HippMapp3r는 [GPL-3.0 및 학술 연구용 조건](https://hippmapp3r.readthedocs.io/en/latest/before_install.html)을 별도로 안내합니다. 이 저장소에는 HippMapp3r 원본 코드나 모델 가중치를 포함하지 않습니다.

### 프로젝트 및 외부 자료

- 원본 팀 저장소: [euntmddus/2025_HIPPIE_Memora](https://github.com/euntmddus/2025_HIPPIE_Memora)
- HippMapp3r: [mattcieslak/HippMapp3r](https://github.com/mattcieslak/HippMapp3r)
- ADNI: [Alzheimer's Disease Neuroimaging Initiative](https://adni.loni.usc.edu/)
- OASIS-3: [Open Access Series of Imaging Studies](https://www.oasis-brains.org/)

---

© 2025 Memora 프로젝트 참여자. All rights reserved. 자세한 내용은 [LICENSE](LICENSE)를 참고하세요.
