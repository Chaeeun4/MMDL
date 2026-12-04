# 베이스라인 평가

미세조정하지 않은 Qwen3-VL-4B-Instruct의 평가 결과입니다. 최종 모델과의 비교([README](../README.md))에서 Base로 쓰는 숫자가 모두 여기서 나옵니다.
경로와 명령은 저장소 최상위 기준입니다.

## 결과

| 평가 | 문항 수 | 정답 수 | 정확도 | 과목 평균 | 풀이 없이 답만 낸 문항 | 끝내지 못한 답변 | 원자료 |
|---|---|---|---|---|---|---|---|
| MMMU val | 900 | 550 | 61.1% | 61.1% | 499 (55%) | 40 | `experiments/baseline_modelcard_v1` |
| MMMU test | 10,500 | 6,232 | 59.4% | 60.4% | 5,061 (48%) | 782 | `experiments/test_base` |
| MMMU-Pro standard 10지선다 | 1,730 | 859 | 49.7% | 49.8% | 829 (48%) | 148 | `experiments/pro_standard10_base` |
| MMMU-Pro vision | 1,730 | 646 | 37.3% | 37.6% | 1,276 (74%) | 65 | `experiments/pro_vision_base` |

- 정확도는 전체 문항 기준이고, 과목 평균은 과목별 정확도의 평균입니다. `metrics.json`의 `overall_percent`는 과목 평균입니다.
- "풀이 없이 답만 낸 문항"은 답변이 10토큰 이하인 문항입니다. "끝내지 못한 답변"은 생성 한도 32,768토큰에 닿아 끊긴 답변입니다.
- 평가 seed만 1234로 바꾼 MMMU val 결과는 541/900 (60.1%)입니다 (`experiments/p1_noise_seed1234`). 같은 모델도 seed에 따라 9문제쯤 달라집니다.

## 설정

| 항목 | 값 |
|---|---|
| 모델 | `Qwen/Qwen3-VL-4B-Instruct` (revision `ebb281ec70b05090aa6165b016eac8ec08e71b17`) |
| 데이터 | `MMMU/MMMU` (revision `98e6ac0c…`, validation 900문항, test 10,500문항), `MMMU/MMMU_Pro` (revision `0d7426df…`, test 1,730문항) |
| 추론 | vLLM 0.19.1, torch 2.10.0, transformers 5.18.0 |
| 생성 설정 | Qwen3-VL 공식 Instruct 설정: temperature 0.7, top_p 0.8, top_k 20, repetition_penalty 1.0, presence_penalty 1.5, seed 3407 |
| 최대 생성 길이 | 32,768토큰 (`max_model_len` 32,768) |
| 이미지 해상도 | 모델 기본값 (min_pixels 65,536, max_pixels 16,777,216) |
| 프롬프트 | MMMU 공식 프롬프트 (`code/prompt.py`) |
| 채점 | MMMU 공식 파서를 옮긴 `code/parser.py`. 무작위 추측 보정과 LLM 채점은 쓰지 않음 |
| GPU | RTX 3090 24GB 1장 (MMMU val 3.7시간, 최대 VRAM 22.4GB). MMMU test는 RTX 4090 여러 장으로 나눠 평가 |

실행마다 `manifest.json`에 모델·데이터 revision과 모든 설정이, `command.txt`에 실제 실행 명령이 남아 있습니다.

## 프롬프트

선다형 문항은 보기 뒤에 `Answer with the option's letter from the given choices directly.`가 붙고, 주관식 문항은 `Answer the question using a single word or phrase.`가 붙습니다. 아래는 실제로 들어간 선다형 프롬프트 한 개입니다.

```
<|im_start|>user
Choco's Chocolates incurs the following costs for the month: <|vision_start|><|image_pad|><|vision_end|> What is the conversion cost?

(A) $52,000
(B) $62,000
(C) $72,000
(D) $82,000
Answer with the option's letter from the given choices directly.<|im_end|>
<|im_start|>assistant
```

## 답변 방식별 정확도 (MMMU val)

| Base의 답변 방식 | 문항 수 | 정답 수 | 정확도 |
|---|---|---|---|
| 풀이 없이 답만 냄 (10토큰 이하) | 499 | 282 | 56.5% |
| 풀이를 쓰고 답함 | 361 | 259 | 71.7% |
| 답변을 끝내지 못함 | 40 | 9 | 22.5% |

프롬프트가 "바로 답하라"고 지시하기 때문에 절반 넘는 문항에서 풀이 없이 답만 냅니다. 최종 모델은 이 부분을 바꾸도록 학습했습니다 ([final_model.md](final_model.md)).

## 과목별 결과 (MMMU val, 과목당 30문항)

| 과목 | 정답 수 | 정확도 |
|---|---|---|
| Marketing | 27/30 | 90.0% |
| Public_Health | 27/30 | 90.0% |
| Literature | 24/30 | 80.0% |
| Design | 23/30 | 76.7% |
| Art_Theory | 22/30 | 73.3% |
| Psychology | 22/30 | 73.3% |
| Accounting | 21/30 | 70.0% |
| Basic_Medical_Science | 21/30 | 70.0% |
| Clinical_Medicine | 21/30 | 70.0% |
| Economics | 21/30 | 70.0% |
| History | 21/30 | 70.0% |
| Pharmacy | 21/30 | 70.0% |
| Art | 20/30 | 66.7% |
| Physics | 20/30 | 66.7% |
| Energy_and_Power | 19/30 | 63.3% |
| Math | 19/30 | 63.3% |
| Finance | 18/30 | 60.0% |
| Sociology | 18/30 | 60.0% |
| Agriculture | 17/30 | 56.7% |
| Biology | 16/30 | 53.3% |
| Computer_Science | 16/30 | 53.3% |
| Geography | 16/30 | 53.3% |
| Architecture_and_Engineering | 15/30 | 50.0% |
| Electronics | 15/30 | 50.0% |
| Materials | 14/30 | 46.7% |
| Manage | 13/30 | 43.3% |
| Mechanical_Engineering | 13/30 | 43.3% |
| Diagnostics_and_Laboratory_Medicine | 11/30 | 36.7% |
| Music | 10/30 | 33.3% |
| Chemistry | 9/30 | 30.0% |

과목별 소요 시간과 토큰 수는 `experiments/baseline_modelcard_v1/summary.md`에 있습니다.

## 다시 돌리기

```bash
pip install -r requirements.txt
bash scripts/run_baseline_modelcard.sh --fg --run_name baseline                               # MMMU val
bash scripts/run_baseline_modelcard.sh --fg --run_name pro_standard10_base -- --benchmark pro_standard10
bash scripts/run_baseline_modelcard.sh --fg --run_name pro_vision_base -- --benchmark pro_vision
MODELS="base" GPUS="0" bash scripts/run_test_eval_multi.sh                                    # MMMU test
```

결과는 `runs/<이름>/`에 생깁니다. 샘플링(temperature 0.7)을 쓰기 때문에 seed가 같아도 GPU나 배치 구성이 다르면 몇 문제는 달라질 수 있습니다.
