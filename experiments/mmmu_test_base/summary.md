# MMMU-val run summary

## 환경 / 재현성

| 항목 | 값 |
|---|---|
| 모델 checkpoint | `Qwen/Qwen3-VL-4B-Instruct` (ebb281ec70b05090aa6165b016eac8ec08e71b17) |
| 추론 백엔드 | vLLM 0.19.1 (torch 2.10.0, transformers 5.18.0, qwen-vl-utils 0.0.14) |
| 사용 GPU | NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB) (host `ubuntu`, driver 560.35.03, CUDA 12.8) |
| 실측 peak VRAM | 21.19 GB |
| 총 소요 시간 | 177 s (0.05 h) 전체 / 추론 1 s / 모델 로드 175 s |
| 실행 시각 | 2026-11-26T02:28:17+09:00 → 2026-11-26T02:31:14+09:00 |
| git | `jina` @ `d86a5293abc0ab875c51724a47fe2832dabc82b1` dirty=True |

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
| 1 | Accounting | 380 | 80.79 | 138.4m | 4536 | 32611 | 36 | 3 |
| 2 | Agriculture | 287 | 50.52 | 181s | 33 | 6756 | 0 | 0 |
| 3 | Architecture_and_Engineering | 551 | 53.54 | 663.9m | 14572 | 32620 | 188 | 11 |
| 4 | Art | 231 | 68.40 | 30s | 8 | 277 | 0 | 1 |
| 5 | Art_Theory | 429 | 67.83 | 64s | 11 | 2316 | 0 | 0 |
| 6 | Basic_Medical_Science | 326 | 58.59 | 116s | 40 | 9749 | 0 | 0 |
| 7 | Biology | 345 | 48.12 | 15.9m | 532 | 32254 | 4 | 0 |
| 8 | Chemistry | 603 | 46.93 | 111.5m | 2571 | 32641 | 31 | 8 |
| 9 | Clinical_Medicine | 325 | 51.69 | 28s | 14 | 1540 | 0 | 1 |
| 10 | Computer_Science | 371 | 53.10 | 54.7m | 1976 | 32642 | 15 | 3 |
| 11 | Design | 169 | 73.37 | 6s | 8 | 39 | 0 | 0 |
| 12 | Diagnostics_and_Laboratory_Medicine | 162 | 42.59 | 23s | 8 | 408 | 0 | 0 |
| 13 | Economics | 267 | 70.04 | 29.8m | 1383 | 32572 | 7 | 0 |
| 14 | Electronics | 256 | 37.11 | 155.2m | 7265 | 32611 | 37 | 2 |
| 15 | Energy_and_Power | 432 | 63.19 | 385.7m | 10971 | 32628 | 100 | 8 |
| 16 | Finance | 355 | 62.82 | 103.0m | 4110 | 32619 | 28 | 3 |
| 17 | Geography | 565 | 47.43 | 271.1m | 2447 | 32598 | 29 | 4 |
| 18 | History | 278 | 73.74 | 28s | 18 | 780 | 0 | 0 |
| 19 | Literature | 112 | 83.04 | 10s | 10 | 466 | 0 | 0 |
| 20 | Manage | 245 | 45.31 | 588s | 661 | 32536 | 2 | 0 |
| 21 | Marketing | 181 | 85.08 | 27.1m | 2330 | 32159 | 5 | 0 |
| 22 | Materials | 458 | 52.18 | 394.1m | 11098 | 32636 | 115 | 5 |
| 23 | Math | 505 | 65.74 | 113.4m | 3863 | 32624 | 30 | 3 |
| 24 | Mechanical_Engineering | 429 | 54.55 | 316.7m | 9864 | 32618 | 98 | 14 |
| 25 | Music | 334 | 38.62 | 53.2m | 1431 | 32558 | 14 | 1 |
| 26 | Pharmacy | 430 | 65.35 | 10.3m | 519 | 32588 | 2 | 0 |
| 27 | Physics | 408 | 70.34 | 38.8m | 1506 | 32617 | 8 | 0 |
| 28 | Psychology | 305 | 67.54 | 75s | 101 | 4712 | 0 | 0 |
| 29 | Public_Health | 509 | 69.74 | 104.1m | 2943 | 32597 | 33 | 0 |
| 30 | Sociology | 252 | 65.87 | 24s | 7 | 298 | 0 | 0 |
|  | **Overall (macro avg)** | **10500** | **60.44** | 3006.4m |  |  | 782 | 67 |

계산식: `Overall = mean(30개 과목 accuracy)` (= micro 59.35%, 과목당 30문제로 동일)

## 공식 수치와의 비교

| | Overall (MMMU val) |
|---|---|
| 공식 (Qwen3-VL Technical Report) | 67.4 |
| 우리 재현 결과 | 60.44 |
| 차이 (Δ) | -6.96 |

## 생성 진단 (격차 분석용)

- finish_reason: `{'stop': 9717, 'length': 782, 'error': 1}` → length(잘림) 782건 중 오답 537건
- 파싱 실패(prediction=None): 67건, 실행 오류: 1건
- completion tokens 전체: mean 3502 / median 12 / p90 11087 / p99 32586 / max 32642
- completion tokens 정답: median 18 (mean 2381) vs 오답: median 8 (mean 5138)
- prompt tokens: mean 543 / max 9808
- visual tokens/sample: mean 430 / median 192 / max 9750
- 객관식 예측 분포: `{'A': 2578, 'B': 2473, 'C': 2782, 'D': 1781, 'E': 168, 'F': 20, 'G': 2, 'H': 2, None: 67}` vs 정답 분포: `{'A': 2705, 'B': 2659, 'C': 2414, 'D': 1857, 'E': 215, 'F': 16, 'G': 4, 'H': 1, 'I': 2}`

**문항 유형별**

| 구분 | N | Acc |
|---|---|---|
| multiple-choice | 9873 | 62.21 |
| open | 627 | 14.35 |

**난이도별**

| 구분 | N | Acc |
|---|---|---|
| Medium | 4916 | 58.28 |
| Easy | 2947 | 69.77 |
| Hard | 2637 | 49.72 |

**이미지 유형 (상위)별**

| 구분 | N | Acc |
|---|---|---|
| ['Diagrams'] | 2923 | 56.00 |
| ['Tables'] | 2187 | 68.31 |
| ['Plots and Charts'] | 756 | 63.10 |
| ['Photographs'] | 673 | 60.48 |
| ['Chemical Structures'] | 532 | 47.93 |
| ['Paintings'] | 417 | 67.87 |
| ['Sheet Music'] | 335 | 39.10 |
| ['Geometric Shapes'] | 286 | 58.74 |
| ['Medical Images'] | 155 | 49.68 |
| ['Pathological Images'] | 154 | 53.25 |
| ['Maps'] | 150 | 64.00 |
| ['Microscopic Images'] | 147 | 52.38 |

**가장 긴 출력 Top 10**

| id | subject | tokens | finish | correct |
|---|---|---|---|---|
| test_Computer_Science_161 | Computer_Science | 32642 | length | False |
| test_Chemistry_243 | Chemistry | 32641 | length | True |
| test_Materials_106 | Materials | 32636 | length | True |
| test_Chemistry_408 | Chemistry | 32634 | length | False |
| test_Computer_Science_141 | Computer_Science | 32629 | length | False |
| test_Energy_and_Power_288 | Energy_and_Power | 32628 | length | False |
| test_Computer_Science_160 | Computer_Science | 32626 | length | False |
| test_Math_285 | Math | 32624 | length | False |
| test_Architecture_and_Engineering_404 | Architecture_and_Engineering | 32620 | length | False |
| test_Energy_and_Power_364 | Energy_and_Power | 32620 | length | False |
