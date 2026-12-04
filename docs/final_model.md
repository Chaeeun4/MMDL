# 최종 모델 (자가 학습 1라운드)

이 프로젝트의 최종 모델입니다. 결과 폴더와 코드에서는 `offc1b`라는 이름으로 나옵니다. 공개 데이터 ViRL39K의 문제를 베이스 모델(Qwen3-VL-4B-Instruct)이
직접 풀게 하고, 맞힌 풀이만 골라서, MMMU 공식 프롬프트 아래에서 그 풀이를 쓰도록 LoRA로 지도 학습(SFT)한 모델입니다.
모델이 스스로 만든 풀이로 한 번 학습했기 때문에 "자가 학습 1라운드"라고 부릅니다. 강화 학습(RL)이나 DPO는 쓰지 않았습니다. 학습 손실은 풀이 토큰에 대한 교차 엔트로피 하나입니다.

MMMU와 MMMU-Pro는 평가와 중복 검사에만 쓰고, 어떤 분할도 학습에 넣지 않습니다.

이 저장소만으로 데이터 재구성, 학습, 평가를 다시 할 수 있습니다. 아래의 모든 경로와 명령은 저장소 최상위 기준입니다. 베이스라인 평가는 [baseline.md](baseline.md)에 따로 정리했습니다.

## 베이스라인 대비 결과

같은 프롬프트(MMMU 공식), 같은 생성 설정, 같은 평가 seed이고 다른 것은 모델 가중치뿐입니다. p는 문항 단위 McNemar 검정입니다.

| 평가 | 문항 수 | Base | 최종 모델 (학습 seed 0) | 차이 | 새로 맞힘 / 새로 틀림 | p | 최종 모델 (학습 seed 1) |
|---|---|---|---|---|---|---|---|
| MMMU test | 10,500 | 6,232 · 59.4% | 6,700 · 63.8% | +4.5%p | 1,405 / 937 | 3.6e-22 | 평가하지 않음 |
| MMMU val | 900 | 550 · 61.1% | 595 · 66.1% | +5.0%p | 119 / 74 | 0.0015 | 569 · 63.2% |
| MMMU-Pro standard 10지선다 | 1,730 | 859 · 49.7% | 930 · 53.8% | +4.1%p | 216 / 145 | 0.0002 | 925 · 53.5% |
| MMMU-Pro vision | 1,730 | 646 · 37.3% | 866 · 50.1% | +12.7%p | 362 / 142 | 3e-23 | 875 · 50.6% |

- 백분율은 전체 문항 기준(micro)입니다. `metrics.json`의 `overall_percent`는 과목 평균(macro)이라 조금 다릅니다 (예: MMMU test 60.4 → 64.9%).
- 모델 선택에는 MMMU val만 썼습니다. MMMU test와, MMMU-Pro 중 test에서 온 1,153문항은 선택에 쓰지 않은 문항입니다 (MMMU-Pro의 나머지 577문항은 MMMU val에서 왔습니다).
- MMMU val은 900문항이라 학습 seed에 따라 569~595로 달라집니다. MMMU-Pro에서는 두 seed가 거의 같습니다.
- MMMU test의 향상 468문제 중 372문제는 Base가 풀이 없이 답만 내던 문항(답변 10토큰 이하, 5,061문항), 74문제는 Base가 답변을 끝내지 못하던 문항(782문항)에서 나왔습니다. Base가 이미 풀이를 쓰던 4,657문항은 +22문제로 차이가 없습니다 (p = 0.47).
- 같은 풀이를 다른 지시문("그림을 먼저 설명하고 풀어라")으로 학습한 모델은 공식 프롬프트에서 562/900이고 473문항을 여전히 즉답합니다 (`experiments/c1b_final_official`).

원자료는 `experiments/` 아래에 있습니다. 실행마다 `metrics.json`(점수), `manifest.json`(모델·데이터 revision과 설정), `predictions.jsonl.gz`(문항별 답변)가 들어 있습니다.

| 평가 | Base | 최종 모델 seed 0 | 최종 모델 seed 1 |
|---|---|---|---|
| MMMU test | `test_base` | `test_offc1b` | |
| MMMU val | `baseline_modelcard_v1` | `offc1b_final_full` | `offc1bs1_final_full` |
| MMMU-Pro standard | `pro_standard10_base` | `pro_standard10_offc1b` | `pro_standard10_offc1bs1` |
| MMMU-Pro vision | `pro_vision_base` | `pro_vision_offc1b` | `pro_vision_offc1bs1` |

## 폴더 구성

| 경로 | 내용 |
|---|---|
| `scripts/reproduce.sh` | 데이터 받기부터 평가까지 한 번에 실행 |
| `scripts/run_test_eval_multi.sh` | MMMU test 10,500문항 평가 (GPU 여러 장) |
| `code/check_contamination.py` | ViRL39K에서 MMMU·MMMU-Pro와 겹치는 문항 찾기 |
| `code/gen_rft.py` | 문항 추출(`load_pool`), 풀이 생성(`generate`), 풀이 선별(`select`) |
| `code/build_official_sft.py` | 선별한 풀이를 MMMU 공식 지시문 형식의 학습 파일로 변환 |
| `code/train_lora.py`, `code/merge_lora.py` | LoRA 학습과 병합 |
| `code/run_mmmu.py`, `code/compare_runs.py` | 평가와 문항 단위 비교 |
| `code/plot_results.py` | README의 결과 그래프 (`assets/results.png`) |
| `artifacts/train_data/` | 생성한 풀이 24,000개, 선별 결과, 최종 학습 파일 |
| `artifacts/checkpoints/offc1b_ft/` | 학습된 LoRA 어댑터(seed 0)와 학습 로그 |
| `experiments/` | 평가 결과 원자료 |

## 한 줄 실행

```bash
python -m venv ~/venv-mmdl && source ~/venv-mmdl/bin/activate
pip install -r requirements.txt        # torch 2.10.0, vllm 0.19.1, transformers 5.18.0, peft 0.21.2 (Python 3.12)
bash scripts/reproduce.sh              # ViRL39K 받기 → 데이터 재구성 → 학습 → 병합 → MMMU-val 평가
```

24GB GPU 한 장(RTX 3090 기준)과 `unzip`이 필요합니다. 결과는 `~/mmdl_work`(환경 변수 `WORK`로 변경)와 `runs/`에 쌓이고,
같은 명령을 다시 실행하면 끝난 단계는 건너뜁니다.

| 실행 방식 | 명령 | 걸리는 시간 (3090 한 장) |
|---|---|---|
| 데이터만 재구성하고 저장본과 대조 | `STEPS="pool data" bash scripts/reproduce.sh` | 다운로드 + 약 5분 |
| 전체 (데이터 → 학습 → 평가) | `bash scripts/reproduce.sh` | 학습 약 1시간, 평가 약 8시간 (Base 3.7 + 최종 모델 4.6) |
| 저장된 어댑터로 평가만 | `ADAPTER=released STEPS="adapter eval" bash scripts/reproduce.sh` | 평가 약 8시간 |
| 다른 학습 seed | `SEED=1 bash scripts/reproduce.sh` | 위와 같음 |
| 풀이 24,000개까지 다시 생성 | `LABELS=regen bash scripts/reproduce.sh` | 생성에 GPU 하루 안팎 추가 |
| 평가 단계 동작만 빠르게 확인 | `SMOKE=1 ADAPTER=released STEPS="adapter eval" bash scripts/reproduce.sh` | 약 30분 |

## 단계별로 무엇을 하는가

| 단계 | 하는 일 | 코드 | 저장소에 있는 결과물 |
|---|---|---|---|
| pool | ViRL39K를 고정 revision `812ec617`로 받고 sha256 확인 | `scripts/reproduce.sh` | (데이터 자체는 올리지 않음) |
| data 1 | MMMU dev/val/test, MMMU-Pro와 문제 글이 겹치는 문항 표시 (정규화 후 완전 일치, 8단어 묶음 50% 이상 겹침) | `code/check_contamination.py` | `experiments/c1_rft/virl39k_contamination.json` (38,870개 중 14개) |
| data 2 | 6,000문항을 뽑아 베이스 모델이 프롬프트 4종으로 풀이 (24,000개) | `code/gen_rft.py generate` | `artifacts/train_data/c1/gen.jsonl.gz` |
| data 3 | 풀이 선별 | `code/gen_rft.py select --pick random --exclude_agents concise` | `artifacts/train_data/c1b/sft.jsonl.gz`, `select_report.json` |
| data 4 | 지시문만 MMMU 공식 문구로 교체, 100개는 검증용으로 분리 | `code/build_official_sft.py --from_sft` | `artifacts/train_data/offc1b/train.jsonl.gz` (3,901), `val.jsonl.gz` (100) |
| adapter | LoRA 학습 후 베이스에 병합 | `code/train_lora.py`, `code/merge_lora.py` | `artifacts/checkpoints/offc1b_ft/` (seed 0 어댑터, 학습 로그) |
| eval | MMMU-val 900문항, 공식 프롬프트, 공식 생성 설정으로 Base와 최종 모델 평가 후 문항 단위 비교 | `scripts/run_baseline_modelcard.sh`, `code/compare_runs.py` | `experiments/baseline_modelcard_v1/`, `experiments/offc1b_final_full/` |

### 라벨 파일 (`artifacts/train_data/c1/gen.jsonl.gz`)

한 줄이 풀이 하나입니다. 정답(`gold`)은 ViRL39K가 제공한 것이고, 풀이(`response`)는 베이스 모델이 쓴 것입니다.

| 필드 | 뜻 |
|---|---|
| `id`, `category` | ViRL39K의 문항 id와 분류 |
| `agent` | 풀이에 쓴 프롬프트: `describe`, `cot`, `check`, `concise` |
| `question`, `images`, `is_mc`, `gold` | 문제, 이미지 경로, 객관식 여부, 정답 |
| `response`, `pred`, `correct` | 모델 풀이, 마지막 줄에서 뽑은 답, 정답 일치 여부 |
| `finish`, `n_tokens` | 생성 종료 사유(`stop`/`length`), 풀이 토큰 수 |

`images`에는 우리 서버 경로(`/data/jinagg/train_data/ViRL39K/images/...`)가 들어 있고, 스크립트가 받은 폴더 경로로 바꿔 줍니다.

### 문항을 뽑는 규칙 (`gen_rft.py`의 `load_pool`)

- 중복 검사에 걸린 14개와 이미지가 없는 문항을 뺍니다.
- ViRL39K는 초중등 수학과 기하가 다수라서, 6,000개 중 75%를 그 밖의 분류(도표, 공간, 과학, 사회 등)에서 먼저 채우고 나머지 25%를 수학과 기하에서 채웁니다. 난수 seed는 0입니다.

### 풀이를 고르는 규칙 (`gen_rft.py`의 `clean`, `select`)

풀이 하나가 아래를 모두 만족해야 남습니다.

1. 답이 정답과 일치 (객관식은 글자, 서술형은 숫자 1% 오차 또는 정규화한 글 일치)
2. 생성이 정상 종료 (`finish == stop`)
3. 1,500토큰 이하
4. 마지막 줄이 `Answer:`로 시작
5. 망설이는 표현(wait, but maybe, let me recheck, hmm)이 2번 이하

문항 단위로는 다음을 적용합니다.

- `concise` 프롬프트의 풀이는 쓰지 않습니다(너무 짧은 풀이를 배우지 않게 하려는 것).
- 프롬프트 4종이 모두 맞힌 쉬운 문항은 30%만 남깁니다.
- 한 문항에서 최대 2개, 프롬프트마다 최대 1개를 무작위로 고릅니다.

결과: 6,000문항 중 2,331문항이 남고(깨끗한 풀이 없음 1,641, 쉬워서 제외 2,028), 풀이 4,001개가 됩니다. 100개를 검증용으로 떼면 학습 3,901개입니다.

### 학습 설정

LoRA r16, α32, dropout 0.05, 언어 모델 층만 (비전 인코더와 연결부는 고정), lr 1e-4, warmup 5% 후 cosine, 1 epoch,
배치 1 × 누적 16 (243 step), bf16, 최대 길이 4,096토큰, 이미지 최대 1280×32×32 픽셀, seed 0.
기록: `artifacts/checkpoints/offc1b_ft/train_args.json`, `train_log.jsonl`.

### 평가 설정

MMMU revision `98e6ac0`, 공식 프롬프트(`--prompt_variant official`), 평가 seed 3407, temperature 0.7, top_p 0.8, top_k 20,
presence penalty 1.5, 최대 32,768토큰, vLLM 0.19.1. Base와 최종 모델이 같은 설정이고 다른 것은 모델 가중치뿐입니다.

## 어디까지 똑같이 나오는가

| 대상 | 재현 수준 | 근거 |
|---|---|---|
| 중복 검사 목록 | 완전히 같음 | 스크립트가 저장본과 id 집합을 비교 (14개) |
| 학습 파일 `train.jsonl`, `val.jsonl` | 바이트 단위로 같음 | 스크립트가 sha256을 저장본과 비교하고 다르면 멈춤 |
| 저장된 어댑터를 병합한 모델 | 바이트 단위로 같음 | 다시 병합한 `model.safetensors`의 sha256이 평가에 쓴 모델과 일치 (`68d3b76b1a13b64c…`) |
| 학습된 가중치 | 같다고 보장하지 않음 | GPU 연산 순서에 따라 달라질 수 있어 같은 seed의 재학습 일치는 확인하지 않았습니다 |
| 평가 점수 | 몇 문항 단위로 달라질 수 있음 | temperature 0.7 샘플링이고, GPU와 묶음 구성에 따라 같은 seed에서도 답이 달라질 수 있습니다 |

참고할 변동 크기는 다음과 같습니다.

- 같은 장비, 같은 모델, 같은 평가 seed로 Accounting과 Art 60문항만 다시 평가했을 때, 입력 프롬프트는 60개 모두 같았지만 정오가 같은 문항은 Base 54개, 최종 모델 52개였습니다 (맞힌 수는 Base 41 → 41, 최종 모델 42 → 38). 한 번에 묶여 처리되는 문항 구성이 달라지면 같은 seed에서도 샘플링 결과가 달라지기 때문입니다.
- 같은 Base 모델을 평가 seed만 바꿔 다시 돌리면 900문항 중 6.6%의 정오가 바뀝니다 (`experiments/p1_noise_seed1234`).
- 최종 모델을 학습 seed만 바꿔 다시 학습하면 MMMU-val이 595에서 569로 달라집니다 (`experiments/offc1bs1_final_full`). MMMU-Pro에서는 두 seed가 거의 같습니다.

그래서 숫자를 그대로 확인하려면 `ADAPTER=released`가 가장 가깝고, 처음부터 다시 학습하면 val 기준 570~595 근처가 나올 것으로 봅니다.

## 다른 평가 다시 돌리기

MMMU test(10,500문항)는 `scripts/run_test_eval_multi.sh`로 평가합니다. `/data` 구조 없이 돌고, 어댑터는 `artifacts/`에서 복원합니다.

```bash
MODELS="base offc1b" GPUS="0" bash scripts/run_test_eval_multi.sh
```

MMMU-Pro는 병합한 체크포인트로 다음과 같이 평가합니다 (`pro_standard10` 또는 `pro_vision`).

```bash
MODEL_PATH=~/mmdl_work/ckpt/final_released_merged bash scripts/run_baseline_modelcard.sh --fg --run_name pro_vision_final -- --benchmark pro_vision
```

## 비교 실험

최종 모델과 비교한 다른 실험들의 코드와 결과는 `jina` 브랜치에 있습니다. 그 스크립트들은 우리 서버의 폴더 구조를 전제로 합니다.

| 실험 | 최종 모델과 다른 점 | MMMU val |
|---|---|---|
| 풀이 유도 지시문으로 학습 | 같은 풀이, 학습 지시문이 "그림을 먼저 설명하고 풀어라" 문구 | 562 (공식 프롬프트로 평가) |
| 큰 모델의 풀이로 학습 | 풀이가 베이스 모델이 아니라 큰 모델(MMFineReason)이 쓴 것 | 521 |
| 도표 읽기 데이터 추가 | 최종 모델 데이터 + 합성 도표 읽기 데이터 | 571 |
| 자가 학습 2라운드 | 최종 모델이 새 문항을 다시 풀어 만든 데이터 추가 | 574 |
