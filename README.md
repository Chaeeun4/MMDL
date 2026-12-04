# MMDL Team 4: Qwen3-VL-4B-Instruct의 MMMU 성능 개선

Qwen3-VL-4B-Instruct를 미세조정해 MMMU와 MMMU-Pro 정확도를 높이는 프로젝트입니다.
MMMU와 MMMU-Pro는 평가에만 쓰고, 어떤 분할도 학습에 넣지 않았습니다.

## 베이스라인 대비 결과

![Base 대 최종 모델 정확도](assets/results.png)

| 평가 | 문항 수 | Base | 최종 모델 | 차이 | 새로 맞힘 / 새로 틀림 | p |
|---|---|---|---|---|---|---|
| MMMU test | 10,500 | 59.4% | **63.8%** | +4.5%p | 1,405 / 937 | < 0.001 |
| MMMU val | 900 | 61.1% | **66.1%** | +5.0%p | 119 / 74 | 0.0015 |
| MMMU-Pro standard 10지선다 | 1,730 | 49.7% | **53.8%** | +4.1%p | 216 / 145 | < 0.001 |
| MMMU-Pro vision | 1,730 | 37.3% | **50.1%** | +12.7%p | 362 / 142 | < 0.001 |

- 두 모델은 같은 프롬프트(MMMU 공식), 같은 생성 설정, 같은 평가 seed로 평가했습니다. 다른 것은 모델 가중치뿐입니다.
- p는 문항 단위 McNemar 검정입니다. 백분율은 전체 문항 기준입니다.
- 학습을 다른 seed로 한 번 더 했을 때 MMMU-Pro는 53.5%, 50.6%로 거의 같고, MMMU val은 63.2%입니다. MMMU test는 한 seed만 평가했습니다.
- 모델 선택에는 MMMU val만 썼습니다. MMMU test는 선택에 쓰지 않은 문항입니다.

## 베이스라인

미세조정하지 않은 Qwen3-VL-4B-Instruct를 Qwen3-VL 공식 생성 설정과 MMMU 공식 프롬프트로 평가한 결과입니다. 위 표의 Base 열이 이 결과입니다. 설정, 프롬프트 전문, 과목별 점수는 [docs/baseline.md](docs/baseline.md)에 있습니다.

## 최종 모델: 자가 학습 1라운드

베이스 모델은 풀 수 있는 문제도 풀이 없이 답만 내는 경우가 많습니다 (MMMU val의 55%). 최종 모델은 이 습관을 고치도록 학습한 모델입니다.

| 단계 | 내용 |
|---|---|
| 1. 문제 준비 | 공개 데이터 [ViRL39K](https://huggingface.co/datasets/TIGER-Lab/ViRL39K)에서 6,000문항을 뽑습니다. MMMU·MMMU-Pro와 겹치는 14문항은 먼저 뺍니다 |
| 2. 풀이 생성 | 베이스 모델이 문항마다 지시문 4종으로 직접 풉니다 (풀이 24,000개) |
| 3. 선별 | 정답을 맞혔고, 1,500토큰 안에 `Answer:`로 끝난 풀이만 남깁니다 (학습 3,901개, 검증 100개) |
| 4. 학습 | 남긴 풀이를 MMMU 공식 지시문 형식으로 바꿔 LoRA로 지도 학습(SFT)합니다 (r 16, 1 epoch, RTX 3090 1장) |

- 학습 방식은 SFT입니다. 학습 데이터가 모델이 스스로 만든 풀이 중 맞힌 것이라서 "자가 학습"이라고 부릅니다. 강화 학습이나 DPO는 쓰지 않았습니다.
- 사람이나 다른 모델이 쓴 풀이, 외부 API는 쓰지 않았습니다.
- MMMU test에서 늘어난 468문제 중 372문제는 Base가 풀이 없이 답만 내던 문항에서 나왔습니다. Base가 이미 풀이를 쓰던 문항은 차이가 없습니다 (+22문제, p = 0.47).

선별 규칙, 학습·평가 설정, 비교 실험은 [docs/final_model.md](docs/final_model.md)에 있습니다.

최종 모델에 이르기까지의 실험 9개(도메인 QA, 외부 풀이, 합성 그림, 자가 학습 2라운드 등)는 [docs/experiments.md](docs/experiments.md)에 정리했습니다.

## 재현

```bash
pip install -r requirements.txt   # Python 3.12, torch 2.10.0, vllm 0.19.1, transformers 5.18.0, peft 0.21.2
bash scripts/reproduce.sh         # ViRL39K 받기 → 겹침 검사 → 풀이 선별 → 학습 → 병합 → MMMU val 평가
```

- 데이터 재구성은 저장된 학습 파일과 sha256까지 같게 나옵니다. 스크립트가 직접 비교합니다.
- 학습을 건너뛰고 저장된 어댑터로 평가만 하려면 `ADAPTER=released bash scripts/reproduce.sh`를 씁니다.
- MMMU test와 MMMU-Pro 평가 방법은 [docs/final_model.md](docs/final_model.md)의 "다른 평가 다시 돌리기"에 있습니다.

## 폴더 구성

```
.
├── README.md                  이 문서
├── docs/
│   ├── baseline.md            베이스라인 평가: 설정, 프롬프트, 과목별 결과
│   ├── final_model.md         최종 모델: 선별 규칙, 학습·평가 설정, 재현 범위, 비교 실험
│   └── experiments.md         실험 전체: 가설, 데이터, 결과 (도메인 QA, 외부 풀이, 합성 그림, 2라운드 등)
├── requirements.txt           실행 환경 (requirements-freeze.txt는 전체 버전 목록)
├── scripts/
│   ├── reproduce.sh               데이터 받기부터 평가까지 한 번에 실행
│   ├── run_eval.sh  평가 실행 (MMMU val, MMMU-Pro)
│   └── run_test_eval_multi.sh     MMMU test 10,500문항 평가
├── code/                      겹침 검사, 풀이 생성·선별, 학습, 병합, 평가, 비교
├── artifacts/
│   ├── train_data/            생성한 풀이 24,000개, 선별 결과, 최종 학습 파일
│   └── checkpoints/           학습된 LoRA 어댑터와 학습 로그
├── experiments/               평가 결과 원자료 (점수, 설정, 문항별 답변)
└── assets/                    이 문서의 그래프
```

베이스라인과 최종 모델은 같은 평가 코드(`code/run_mmmu.py`)와 같은 환경(`requirements.txt`)을 씁니다.
