# MMMU-val run summary

## 환경 / 재현성

| 항목 | 값 |
|---|---|
| 모델 checkpoint | `Qwen/Qwen3-VL-4B-Instruct` (ebb281ec70b05090aa6165b016eac8ec08e71b17) |
| 추론 백엔드 | vLLM 0.19.1 (torch 2.10.0+cu128, transformers 5.18.0, qwen-vl-utils 0.0.14) |
| 사용 GPU | NVIDIA GeForce RTX 3090 (24 GB) (host `adsl-ubuntu`, driver 570.211.01, CUDA 12.8) |
| 실측 peak VRAM | 23.35 GB |
| 총 소요 시간 | 31792 s (8.83 h) 전체 / 추론 31685 s / 모델 로드 106 s |
| 실행 시각 | 2026-11-25T01:04:16+09:00 → 2026-11-25T09:54:08+09:00 |
| git | `jina` @ `e867554b7e9fed536cd10af0289419ef049234e5` dirty=True |

## 생성 설정

| 파라미터 | 값 |
|---|---|
| `greedy` | False |
| `seed` | 3407 |
| `temperature` | 0.7 |
| `top_p` | 0.8 |
| `top_k` | 20 |
| `repetition_penalty` | 1.0 |
| `presence_penalty` | 1.5 |
| `max_new_tokens` | 32768 |
| `logprobs` | 5 |
| `min_pixels` | 65536 |
| `max_pixels` | 16777216 |
| 공식 recipe 일치 | True |

## 결과

| No. | Subject | Data Num | Acc | 소요 시간 | 평균 토큰 | 최대 토큰 | length stop | parse 실패 |
|---|---|---|---|---|---|---|---|---|
| 1 | Accounting | 58 | 72.41 | 26.5m | 4503 | 31625 | 6 | 0 |
| 2 | Agriculture | 60 | 23.33 | 129s | 553 | 4978 | 0 | 0 |
| 3 | Architecture_and_Engineering | 60 | 43.33 | 70.8m | 12800 | 32445 | 13 | 0 |
| 4 | Art | 53 | 56.60 | 553s | 1066 | 30613 | 1 | 0 |
| 5 | Art_Theory | 55 | 58.18 | 99s | 572 | 1762 | 0 | 0 |
| 6 | Basic_Medical_Science | 52 | 44.23 | 244s | 872 | 11278 | 0 | 0 |
| 7 | Biology | 59 | 38.98 | 12.4m | 2193 | 32043 | 2 | 0 |
| 8 | Chemistry | 60 | 53.33 | 23.2m | 4282 | 31865 | 5 | 0 |
| 9 | Clinical_Medicine | 59 | 37.29 | 10.1m | 1238 | 31335 | 1 | 0 |
| 10 | Computer_Science | 60 | 56.67 | 13.8m | 3079 | 28785 | 2 | 0 |
| 11 | Design | 60 | 41.67 | 521s | 1048 | 26025 | 1 | 0 |
| 12 | Diagnostics_and_Laboratory_Medicine | 60 | 23.33 | 563s | 1171 | 31017 | 1 | 0 |
| 13 | Economics | 59 | 76.27 | 568s | 1392 | 28611 | 1 | 0 |
| 14 | Electronics | 60 | 51.67 | 44.4m | 9813 | 31953 | 5 | 0 |
| 15 | Energy_and_Power | 58 | 43.10 | 49.8m | 10213 | 32217 | 8 | 0 |
| 16 | Finance | 60 | 80.00 | 13.5m | 2792 | 31457 | 1 | 0 |
| 17 | Geography | 52 | 32.69 | 308s | 1476 | 11128 | 0 | 0 |
| 18 | History | 56 | 48.21 | 144s | 725 | 2179 | 0 | 0 |
| 19 | Literature | 52 | 73.08 | 91s | 465 | 1130 | 0 | 0 |
| 20 | Manage | 50 | 50.00 | 10.1m | 2078 | 27425 | 1 | 0 |
| 21 | Marketing | 59 | 66.10 | 13.2m | 2701 | 28949 | 2 | 0 |
| 22 | Materials | 60 | 40.00 | 39.3m | 7649 | 31848 | 7 | 0 |
| 23 | Math | 60 | 61.67 | 423s | 2417 | 12079 | 0 | 0 |
| 24 | Mechanical_Engineering | 59 | 40.68 | 47.5m | 8773 | 32217 | 10 | 0 |
| 25 | Music | 60 | 20.00 | 32.0m | 5050 | 31953 | 8 | 0 |
| 26 | Pharmacy | 57 | 61.40 | 12.2m | 2262 | 31962 | 2 | 0 |
| 27 | Physics | 60 | 55.00 | 14.0m | 2817 | 31440 | 2 | 0 |
| 28 | Psychology | 60 | 43.33 | 11.6m | 1666 | 30009 | 2 | 0 |
| 29 | Public_Health | 58 | 70.69 | 19.7m | 3552 | 32063 | 4 | 0 |
| 30 | Sociology | 54 | 57.41 | 95s | 530 | 1677 | 0 | 0 |
|  | **Overall (macro avg)** | **1730** | **50.69** | 526.4m |  |  | 85 | 0 |

계산식: `Overall = mean(30개 과목 accuracy)` (= micro 50.58%, 과목당 30문제로 동일)

## 공식 수치와의 비교

| | Overall (MMMU val) |
|---|---|
| 공식 (Qwen3-VL Technical Report) | 67.4 |
| 우리 재현 결과 | 50.69 |
| 차이 (Δ) | -16.71 |

## 생성 진단 (격차 분석용)

- finish_reason: `{'stop': 1645, 'length': 85}` → length(잘림) 85건 중 오답 71건
- 파싱 실패(prediction=None): 0건, 실행 오류: 0건
- completion tokens 전체: mean 3391 / median 680 / p90 9551 / p99 31653 / max 32445
- completion tokens 정답: median 598 (mean 2030) vs 오답: median 824 (mean 4783)
- prompt tokens: mean 2952 / max 8756
- visual tokens/sample: mean 2929 / median 2270 / max 8733
- 객관식 예측 분포: `{'A': 257, 'B': 236, 'C': 232, 'D': 191, 'E': 135, 'F': 145, 'G': 141, 'H': 148, 'I': 128, 'J': 116, 'L': 1}` vs 정답 분포: `{'A': 204, 'B': 210, 'C': 199, 'D': 201, 'E': 182, 'F': 161, 'G': 144, 'H': 166, 'I': 133, 'J': 130}`

**문항 유형별**

| 구분 | N | Acc |
|---|---|---|
| multiple-choice | 1730 | 50.58 |

**난이도별**

| 구분 | N | Acc |
|---|---|---|
| (blank) | 1730 | 50.58 |

**이미지 유형 (상위)별**

| 구분 | N | Acc |
|---|---|---|
| (blank) | 1730 | 50.58 |

**가장 긴 출력 Top 10**

| id | subject | tokens | finish | correct |
|---|---|---|---|---|
| test_Architecture_and_Engineering_214 | Architecture_and_Engineering | 32445 | length | False |
| validation_Energy_and_Power_12 | Energy_and_Power | 32217 | length | False |
| validation_Mechanical_Engineering_1 | Mechanical_Engineering | 32217 | length | False |
| test_Energy_and_Power_384 | Energy_and_Power | 32185 | length | False |
| test_Architecture_and_Engineering_266 | Architecture_and_Engineering | 32178 | length | False |
| test_Mechanical_Engineering_62 | Mechanical_Engineering | 32173 | length | False |
| validation_Mechanical_Engineering_23 | Mechanical_Engineering | 32095 | length | False |
| validation_Energy_and_Power_14 | Energy_and_Power | 32070 | length | False |
| test_Public_Health_39 | Public_Health | 32063 | length | False |
| test_Biology_328 | Biology | 32043 | length | False |
