# MMMU-val run summary

## 환경 / 재현성

| 항목 | 값 |
|---|---|
| 모델 checkpoint | `Qwen/Qwen3-VL-4B-Instruct` (ebb281ec70b05090aa6165b016eac8ec08e71b17) |
| 추론 백엔드 | vLLM 0.19.1 (torch 2.10.0+cu128, transformers 5.18.0, qwen-vl-utils 0.0.14) |
| 사용 GPU | NVIDIA GeForce RTX 3090 (24 GB) (host `adsl-ubuntu`, driver 570.211.01, CUDA 12.8) |
| 실측 peak VRAM | 22.64 GB |
| 총 소요 시간 | 32502 s (9.03 h) 전체 / 추론 32435 s / 모델 로드 67 s |
| 실행 시각 | 2026-11-24T16:02:07+09:00 → 2026-11-25T01:03:50+09:00 |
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
| 1 | Accounting | 58 | 74.14 | 10.6m | 2853 | 32295 | 1 | 0 |
| 2 | Agriculture | 60 | 26.67 | 94s | 493 | 1281 | 0 | 0 |
| 3 | Architecture_and_Engineering | 60 | 43.33 | 85.8m | 16683 | 32513 | 18 | 0 |
| 4 | Art | 53 | 58.49 | 10.6m | 1682 | 31986 | 2 | 0 |
| 5 | Art_Theory | 55 | 63.64 | 509s | 1052 | 31086 | 1 | 0 |
| 6 | Basic_Medical_Science | 52 | 53.85 | 73s | 756 | 4401 | 0 | 0 |
| 7 | Biology | 59 | 38.98 | 17.7m | 3293 | 32563 | 4 | 0 |
| 8 | Chemistry | 60 | 53.33 | 18.3m | 4070 | 32562 | 4 | 0 |
| 9 | Clinical_Medicine | 59 | 35.59 | 10.8m | 1804 | 32594 | 2 | 0 |
| 10 | Computer_Science | 60 | 53.33 | 19.1m | 4502 | 32609 | 4 | 0 |
| 11 | Design | 60 | 60.00 | 515s | 1043 | 31973 | 1 | 0 |
| 12 | Diagnostics_and_Laboratory_Medicine | 60 | 18.33 | 112s | 933 | 4430 | 0 | 0 |
| 13 | Economics | 59 | 71.19 | 111s | 1075 | 6266 | 0 | 0 |
| 14 | Electronics | 60 | 65.00 | 53.3m | 12492 | 32512 | 9 | 0 |
| 15 | Energy_and_Power | 58 | 43.10 | 61.0m | 13115 | 32558 | 13 | 0 |
| 16 | Finance | 60 | 86.67 | 11.5m | 3624 | 32171 | 1 | 0 |
| 17 | Geography | 52 | 48.08 | 17.7m | 1598 | 10876 | 0 | 1 |
| 18 | History | 56 | 48.21 | 48s | 715 | 1721 | 0 | 0 |
| 19 | Literature | 52 | 65.38 | 523s | 1083 | 32570 | 1 | 1 |
| 20 | Manage | 50 | 56.00 | 580s | 2691 | 32224 | 1 | 0 |
| 21 | Marketing | 59 | 81.36 | 347s | 2544 | 16049 | 0 | 0 |
| 22 | Materials | 60 | 41.67 | 46.2m | 10348 | 32556 | 9 | 0 |
| 23 | Math | 60 | 63.33 | 11.9m | 3830 | 32516 | 1 | 0 |
| 24 | Mechanical_Engineering | 59 | 38.98 | 42.9m | 9067 | 32492 | 9 | 0 |
| 25 | Music | 60 | 28.33 | 35.5m | 6443 | 32650 | 9 | 0 |
| 26 | Pharmacy | 57 | 66.67 | 11.0m | 2420 | 32501 | 2 | 0 |
| 27 | Physics | 60 | 65.00 | 570s | 2332 | 32317 | 1 | 0 |
| 28 | Psychology | 60 | 40.00 | 81s | 877 | 3860 | 0 | 0 |
| 29 | Public_Health | 58 | 67.24 | 15.9m | 3891 | 32507 | 3 | 0 |
| 30 | Sociology | 54 | 51.85 | 54s | 598 | 2517 | 0 | 0 |
|  | **Overall (macro avg)** | **1730** | **53.59** | 540.1m |  |  | 96 | 2 |

계산식: `Overall = mean(30개 과목 accuracy)` (= micro 53.47%, 과목당 30문제로 동일)

## 공식 수치와의 비교

| | Overall (MMMU val) |
|---|---|
| 공식 (Qwen3-VL Technical Report) | 67.4 |
| 우리 재현 결과 | 53.59 |
| 차이 (Δ) | -13.81 |

## 생성 진단 (격차 분석용)

- finish_reason: `{'stop': 1633, 'length': 96, 'error': 1}` → length(잘림) 96건 중 오답 81건
- 파싱 실패(prediction=None): 2건, 실행 오류: 1건
- completion tokens 전체: mean 4008 / median 741 / p90 11662 / p99 32527 / max 32650
- completion tokens 정답: median 589 (mean 2390) vs 오답: median 1041 (mean 5870)
- prompt tokens: mean 672 / max 6472
- visual tokens/sample: mean 506 / median 216 / max 6400
- 객관식 예측 분포: `{'A': 269, 'B': 223, 'C': 242, 'D': 199, 'E': 154, 'F': 131, 'G': 133, 'H': 137, 'I': 127, 'J': 113, None: 2}` vs 정답 분포: `{'A': 204, 'B': 210, 'C': 199, 'D': 201, 'E': 182, 'F': 161, 'G': 144, 'H': 166, 'I': 133, 'J': 130}`

**문항 유형별**

| 구분 | N | Acc |
|---|---|---|
| multiple-choice | 1730 | 53.47 |

**난이도별**

| 구분 | N | Acc |
|---|---|---|
| Medium | 801 | 52.93 |
| Easy | 528 | 64.02 |
| Hard | 401 | 40.65 |

**이미지 유형 (상위)별**

| 구분 | N | Acc |
|---|---|---|
| ['Diagrams'] | 411 | 49.88 |
| ['Tables'] | 355 | 71.55 |
| ['Photographs'] | 150 | 43.33 |
| ['Plots and Charts'] | 141 | 58.16 |
| ['Paintings'] | 100 | 59.00 |
| ['Chemical Structures'] | 63 | 50.79 |
| ['Sheet Music'] | 61 | 29.51 |
| ['Comics and Cartoons'] | 37 | 54.05 |
| ['Microscopic Images'] | 34 | 47.06 |
| ['Geometric Shapes'] | 32 | 62.50 |
| ['Medical Images'] | 30 | 43.33 |
| ['Pathological Images'] | 29 | 17.24 |

**가장 긴 출력 Top 10**

| id | subject | tokens | finish | correct |
|---|---|---|---|---|
| test_Music_327 | Music | 32650 | length | False |
| test_Music_333 | Music | 32615 | length | True |
| test_Computer_Science_39 | Computer_Science | 32609 | length | False |
| test_Clinical_Medicine_302 | Clinical_Medicine | 32594 | length | True |
| test_Computer_Science_141 | Computer_Science | 32590 | length | False |
| test_Clinical_Medicine_235 | Clinical_Medicine | 32583 | length | False |
| validation_Literature_10 | Literature | 32570 | length | False |
| test_Biology_138 | Biology | 32563 | length | False |
| validation_Chemistry_17 | Chemistry | 32562 | length | False |
| test_Energy_and_Power_220 | Energy_and_Power | 32558 | length | True |
