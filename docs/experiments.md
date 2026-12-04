# 실험 전체 정리

최종 모델을 정하기까지 진행한 실험입니다. 모든 실험은 같은 베이스 모델(Qwen3-VL-4B-Instruct), 같은 LoRA 설정(r 16, α 32, lr 1e-4, 1 epoch), 같은 평가(MMMU val 900문항, 평가 seed 3407)를 씁니다. 경로는 저장소 최상위 기준입니다.

MMMU와 MMMU-Pro는 어떤 학습에도 쓰지 않았습니다. 학습 데이터마다 문제 글과 이미지를 MMMU, MMMU-Pro와 대조해 겹치는 것을 뺐고, 그 기록이 각 폴더의 `contamination_report.json`에 있습니다.

## 실험 흐름

1. **베이스라인 진단.** 공식 프롬프트에서 Base는 900문항 중 499문항을 풀이 없이 답하고, 화학과 음악이 최하위 과목입니다.
2. **가설 1: 약한 과목의 그림 읽기를 가르치면 오른다.** 악보와 분자 구조 데이터를 질문·답 형태로 바꿔 학습했지만 오르지 않았습니다.
3. **프롬프트 실험.** 학습 없이 프롬프트만 "그림을 설명하고 단계적으로 풀어라"로 바꾸면 550에서 569가 됩니다. 모델은 풀이를 쓰면 더 잘 풉니다.
4. **가설 2: 공식 프롬프트에서도 스스로 풀이를 쓰도록 학습하면 오른다.** 모델이 맞힌 자기 풀이로 학습했고, 학습 지시문을 평가와 같은 공식 문구로 맞췄을 때만 올랐습니다. 이것이 최종 모델입니다.
5. **데이터를 더하는 실험.** 외부 풀이, 합성 그림 데이터, 자가 학습 2라운드를 더했지만 모두 최종 모델보다 낮았습니다.

## 결과 (MMMU val 900문항, 공식 프롬프트)

"새로 맞힘 / 새로 틀림"과 p는 Base와의 문항 단위 비교(McNemar 검정)입니다.

| 실험 | 발표 자료 표기 | 학습 데이터 | 학습 샘플 | 정답 수 | 새로 맞힘 / 새로 틀림 | p | 결과 폴더 |
|---|---|---|---|---|---|---|---|
| Base | Base | 없음 | 0 | 550 | | | `mmmu_val_base` |
| Base, 평가 seed만 변경 | | 없음 | 0 | 541 | 25 / 34 | 0.30 | `mmmu_val_base_evalseed1234` |
| 도메인 QA | 1-B | 악보·분자 구조 QA + ViRL39K 자기 풀이 | 11,307 | 550 | 51 / 51 | 1.00 | `mmmu_val_domain_qa` |
| 도메인 QA + 교사 풀이 | 1-C | 위 데이터 + 더 큰 모델이 쓴 풀이 | 12,419 | 537 | 42 / 55 | 0.22 | `mmmu_val_domain_qa_teacher` |
| 자기 풀이, 풀이 유도 지시문 | 2-A | 맞힌 자기 풀이, 학습 지시문은 "설명하고 풀어라" | 4,001 | 562 | 46 / 34 | 0.22 | `mmmu_val_describe_format` |
| **자기 풀이, 공식 지시문 (최종 모델)** | 2-B | 같은 풀이, 학습 지시문은 MMMU 공식 문구 | 3,901 | **595** | 119 / 74 | 0.0015 | `mmmu_val_final` |
| 최종 모델, 학습 seed만 변경 | | 위와 같음 | 3,901 | 569 | 100 / 81 | 0.18 | `mmmu_val_final_seed1` |
| 외부 풀이 | 2-C | 공개 데이터 MMFineReason의 풀이 | 9,974 | 521 | 105 / 134 | 0.070 | `mmmu_val_external_solutions` |
| 최종 모델 데이터 + 합성 그림 | 2-D | 최종 모델 데이터 + 직접 그린 악보·분자·그래프 문제 6,319개 | 10,220 | 571 | 101 / 80 | 0.14 | `mmmu_val_final_plus_synthetic` |
| 합성 그림만 | 2-E | 직접 그린 악보·분자·그래프 문제 | 12,638 | 478 | 108 / 180 | < 0.001 | `mmmu_val_synthetic_only` |
| 자가 학습 2라운드 | 2-F | 최종 모델 데이터 + 최종 모델이 새 문항을 푼 풀이 2,589개 | 6,462 | 574 | 109 / 85 | 0.098 | `mmmu_val_round2` |

결과 폴더는 모두 `experiments/` 아래에 있고, 실행마다 `metrics.json`, `manifest.json`, `predictions.jsonl.gz`가 들어 있습니다.

### 풀이 유도 프롬프트로 평가한 결과

과제 규정상 점수는 공식 프롬프트로 재지만, 원인을 보려고 일부 모델은 "그림을 설명하고 단계적으로 풀어라" 프롬프트로도 평가했습니다.

| 모델 | 공식 프롬프트 | 풀이 유도 프롬프트 | 결과 폴더 |
|---|---|---|---|
| Base | 550 | 569 | `mmmu_val_base_describe_prompt` |
| 도메인 QA | 550 | 573 | `mmmu_val_domain_qa_describe_prompt` |
| 자기 풀이, 풀이 유도 지시문 | 562 | 579 | `mmmu_val_describe_format_describe_prompt` |

최종 모델(공식 프롬프트 595)은 풀이 유도 프롬프트를 준 Base(569)보다 26문제 높지만, 이 차이는 유의하지 않습니다 (새로 맞힘 102 / 새로 틀림 76, p = 0.061).

## 실험별 설명

### 도메인 QA

- **질문.** 최하위 과목인 화학과 음악의 그림 읽기를 가르치면 그 과목과 전체 점수가 오르는가?
- **데이터.** PrIMuS 악보의 정답 라벨에서 조표, 박자, 첫 음, 음정 등을 묻는 문제를 규칙으로 만들고, 분자 구조 데이터에서 원소 개수, 분자식, 고리 개수를 묻는 문제를 만들었습니다. 일반 추론을 잊지 않도록 ViRL39K 자기 풀이를 섞었습니다.
- **결과.** 550 → 550. 음악과 화학 60문항도 19 → 20으로 그대로입니다. 문제를 만드는 규칙은 기호를 읽는 수준인데 MMMU 음악은 그 뒤의 음악 이론 추론까지 요구합니다.
- **자료.** `code/build_cm_data.py`, `artifacts/train_data/experiments/domain_qa/`, 과목별 오답 정리는 `experiments/train_log_domain_qa/error_analysis/`.

### 도메인 QA + 교사 풀이

- **질문.** 더 큰 모델이 쓴 풀이를 더하면 나아지는가?
- **데이터.** 베이스 모델이 쓸 만한 풀이를 내지 못한 ViRL39K 1,641문항을 더 큰 모델(Claude)에게 풀게 하고, 정답과 일치한 풀이만 더했습니다. 외부 모델은 학습 데이터를 만드는 데만 썼고 평가에는 쓰지 않았습니다.
- **결과.** 537로 Base보다 13문제 낮습니다 (유의하지 않음).
- **자료.** `code/gen_teacher.py`, `artifacts/train_data/experiments/domain_qa_teacher/`.

### 자기 풀이: 풀이 유도 지시문과 공식 지시문

- **질문.** 자기 풀이로 학습하면 나아지는가, 그리고 학습 지시문을 평가와 맞추는 것이 중요한가?
- **데이터.** 두 실험의 풀이는 같습니다. 다른 것은 학습할 때 붙인 지시문뿐입니다. 선별 과정은 [final_model.md](final_model.md)에 있습니다.
- **결과.** 풀이 유도 지시문으로 학습한 모델은 공식 프롬프트를 받으면 900문항 중 473문항에서 여전히 풀이 없이 답하고 562에 그칩니다. 공식 지시문으로 학습한 모델은 모든 문항에서 풀이를 쓰고 595입니다. 두 모델의 차이는 33문제입니다 (새로 맞힘 112 / 새로 틀림 79, p = 0.020).

### 외부 풀이

- **질문.** 큰 모델이 쓴 공개 풀이 데이터가 자기 풀이보다 나은가?
- **데이터.** MMFineReason(Qwen3-VL-235B가 쓴 풀이)에서 9,974개를 골라 같은 공식 지시문 형식으로 바꿨습니다.
- **결과.** 521로 Base보다 낮습니다. 풀이가 길어질수록 오답이 늘었습니다.

### 최종 모델 데이터 + 합성 그림, 합성 그림만

- **질문.** 약한 유형의 그림을 직접 만들어 더하면 나아지는가?
- **데이터.** 악보는 Verovio, 분자 구조는 RDKit, 그래프와 표는 matplotlib으로 그리고, 정답은 그릴 때 쓴 값에서 계산했습니다 (`code/build_percept_data.py`, 그림은 `artifacts/train_data/experiments/synthetic_images/`).
- **결과.** 더한 모델은 571로 최종 모델보다 24문제 낮습니다. 합성 그림만 학습한 모델은 답변 길이 중간값이 87토큰(최종 모델 557)으로 짧아지고 478까지 떨어졌습니다.

### 자가 학습 2라운드

- **질문.** 최종 모델로 한 번 더 풀이를 만들어 학습하면 더 오르는가?
- **데이터.** 최종 모델이 새 ViRL39K 8,000문항을 풀고, 맞힌 풀이 2,589개를 1라운드 데이터에 더했습니다.
- **결과.** 574로 최종 모델보다 21문제 낮습니다 (p = 0.13). 답변을 끝내지 못한 문항이 44개에서 63개로 늘었습니다.

## 자료 위치

| 실험 | 학습 데이터 (`artifacts/train_data/experiments/`) | 어댑터 (`artifacts/checkpoints/`) | 학습 기록 (`experiments/`) |
|---|---|---|---|
| 도메인 QA | `domain_qa/` | `domain_qa/` | `train_log_domain_qa/` |
| 도메인 QA + 교사 풀이 | `domain_qa_teacher/` | `domain_qa_teacher/` | `train_log_domain_qa_teacher/` |
| 자기 풀이, 풀이 유도 지시문 | `../2_selected/` | `describe_format/` | `train_log_describe_format/` |
| 최종 모델 | `../3_train/` | `final_model/` | `train_log_final/` |
| 외부 풀이 | `external_solutions/` | `external_solutions/` | `train_log_external_solutions/` |
| 최종 모델 데이터 + 합성 그림 | `final_plus_synthetic/`, `synthetic_images/` | `final_plus_synthetic/` | `train_log_final_plus_synthetic/` |
| 합성 그림만 | `synthetic_only/`, `synthetic_images/` | `synthetic_only/` | `train_log_synthetic_only/` |
| 자가 학습 2라운드 | `round2/` | `round2/` | `train_log_round2/` |

어댑터는 90MB 단위로 나뉘어 있습니다. `cat adapter_model.safetensors.part* > adapter_model.safetensors`로 합친 뒤 `code/merge_lora.py`로 병합하고 `scripts/run_eval.sh`로 평가합니다.

## 실행 스크립트

`scripts/experiments/`에는 각 실험을 실제로 돌린 스크립트가 있습니다. 실험을 돌린 서버의 폴더 구조(`/data/$USER/...`)를 전제로 하고, 스크립트 안에서는 실험을 아래 이름으로 부릅니다. 이 스크립트들은 이 브랜치의 폴더 구조에서 다시 돌려 보지 않았습니다. 처음부터 끝까지 다시 돌려 확인한 것은 최종 모델의 `scripts/reproduce.sh`입니다.

| 스크립트 | 실험 | 스크립트 안의 이름 |
|---|---|---|
| `run_cm_ft.sh` | 도메인 QA | `cm` |
| `run_c2cm.sh` | 도메인 QA + 교사 풀이 | `c2cm` |
| `run_c1_rft.sh` | 자기 풀이, 풀이 유도 지시문 | `c1b` |
| `run_official_sft.sh` | 최종 모델, 외부 풀이, 합성 그림 | `offc1b`, `offmfr`, `offpc`, `pconly` |
| `run_r2.sh` | 자가 학습 2라운드 | `offr2` |
| `run_pro_eval.sh` | MMMU-Pro 평가 | |
| `run_presentation_checks.sh` | 풀이 유도 지시문 모델의 공식 프롬프트 평가, 학습 seed 변경 | |
