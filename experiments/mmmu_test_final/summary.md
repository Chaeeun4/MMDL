# MMMU-val run summary

## 환경 / 재현성

| 항목 | 값 |
|---|---|
| 모델 checkpoint | `Qwen/Qwen3-VL-4B-Instruct` (ebb281ec70b05090aa6165b016eac8ec08e71b17) |
| 추론 백엔드 | vLLM 0.19.1 (torch 2.10.0, transformers 5.18.0, qwen-vl-utils 0.0.14) |
| 사용 GPU | NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB), NVIDIA GeForce RTX 4090 (24 GB) (host `ubuntu`, driver 560.35.03, CUDA 12.8) |
| 실측 peak VRAM | 21.19 GB |
| 총 소요 시간 | 170 s (0.05 h) 전체 / 추론 1 s / 모델 로드 169 s |
| 실행 시각 | 2026-11-26T02:31:25+09:00 → 2026-11-26T02:34:15+09:00 |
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
| 1 | Accounting | 380 | 84.47 | 84.7m | 3863 | 32595 | 20 | 0 |
| 2 | Agriculture | 287 | 48.08 | 265s | 494 | 6555 | 0 | 0 |
| 3 | Architecture_and_Engineering | 551 | 55.54 | 511.7m | 14437 | 32620 | 130 | 9 |
| 4 | Art | 231 | 71.43 | 25.7m | 1210 | 32230 | 6 | 0 |
| 5 | Art_Theory | 429 | 69.00 | 13.4m | 723 | 32396 | 3 | 0 |
| 6 | Basic_Medical_Science | 326 | 64.11 | 15.6m | 911 | 32616 | 3 | 0 |
| 7 | Biology | 345 | 60.29 | 29.5m | 1704 | 32511 | 8 | 1 |
| 8 | Chemistry | 603 | 57.55 | 96.7m | 3295 | 32661 | 26 | 6 |
| 9 | Clinical_Medicine | 325 | 54.15 | 26.2m | 1277 | 32502 | 6 | 0 |
| 10 | Computer_Science | 371 | 66.04 | 48.8m | 2901 | 32658 | 12 | 0 |
| 11 | Design | 169 | 79.29 | 70s | 494 | 4051 | 0 | 0 |
| 12 | Diagnostics_and_Laboratory_Medicine | 162 | 41.36 | 21.6m | 1742 | 32379 | 5 | 0 |
| 13 | Economics | 267 | 79.78 | 17.3m | 1415 | 32525 | 4 | 0 |
| 14 | Electronics | 256 | 46.88 | 170.1m | 10088 | 32661 | 34 | 1 |
| 15 | Energy_and_Power | 432 | 61.11 | 264.0m | 10324 | 32620 | 62 | 6 |
| 16 | Finance | 355 | 73.24 | 67.8m | 3639 | 32529 | 13 | 0 |
| 17 | Geography | 565 | 51.50 | 321.1m | 3043 | 32631 | 24 | 3 |
| 18 | History | 278 | 74.82 | 473s | 681 | 32316 | 1 | 0 |
| 19 | Literature | 112 | 85.71 | 27s | 392 | 1187 | 0 | 0 |
| 20 | Manage | 245 | 60.41 | 521s | 1166 | 32234 | 1 | 0 |
| 21 | Marketing | 181 | 86.19 | 25.1m | 2193 | 32112 | 4 | 0 |
| 22 | Materials | 458 | 54.80 | 298.7m | 10267 | 32627 | 79 | 3 |
| 23 | Math | 505 | 68.71 | 106.9m | 4190 | 32512 | 20 | 2 |
| 24 | Mechanical_Engineering | 429 | 52.91 | 248.9m | 9730 | 32614 | 60 | 6 |
| 25 | Music | 334 | 36.83 | 261.7m | 8851 | 32652 | 80 | 4 |
| 26 | Pharmacy | 430 | 73.26 | 53.0m | 2236 | 32621 | 13 | 2 |
| 27 | Physics | 408 | 77.21 | 24.1m | 1743 | 32528 | 3 | 0 |
| 28 | Psychology | 305 | 71.15 | 567s | 868 | 31919 | 1 | 0 |
| 29 | Public_Health | 509 | 71.12 | 82.0m | 2824 | 32597 | 21 | 5 |
| 30 | Sociology | 252 | 69.44 | 471s | 624 | 32016 | 1 | 1 |
|  | **Overall (macro avg)** | **10500** | **64.88** | 2854.6m |  |  | 640 | 49 |

계산식: `Overall = mean(30개 과목 accuracy)` (= micro 63.81%, 과목당 30문제로 동일)

## 공식 수치와의 비교

| | Overall (MMMU val) |
|---|---|
| 공식 (Qwen3-VL Technical Report) | 67.4 |
| 우리 재현 결과 | 64.88 |
| 차이 (Δ) | -2.52 |

## 생성 진단 (격차 분석용)

- finish_reason: `{'stop': 9859, 'length': 640, 'error': 1}` → length(잘림) 640건 중 오답 453건
- 파싱 실패(prediction=None): 49건, 실행 오류: 1건
- completion tokens 전체: mean 4163 / median 683 / p90 12476 / p99 32583 / max 32661
- completion tokens 정답: median 550 (mean 2722) vs 오답: median 1500 (mean 6703)
- prompt tokens: mean 543 / max 9808
- visual tokens/sample: mean 430 / median 192 / max 9750
- 객관식 예측 분포: `{'A': 2891, 'B': 2558, 'C': 2389, 'D': 1784, 'E': 176, 'F': 18, 'G': 3, 'I': 5, None: 49}` vs 정답 분포: `{'A': 2705, 'B': 2659, 'C': 2414, 'D': 1857, 'E': 215, 'F': 16, 'G': 4, 'H': 1, 'I': 2}`

**문항 유형별**

| 구분 | N | Acc |
|---|---|---|
| multiple-choice | 9873 | 65.22 |
| open | 627 | 41.63 |

**난이도별**

| 구분 | N | Acc |
|---|---|---|
| Medium | 4916 | 63.41 |
| Easy | 2947 | 74.58 |
| Hard | 2637 | 52.52 |

**이미지 유형 (상위)별**

| 구분 | N | Acc |
|---|---|---|
| ['Diagrams'] | 2923 | 59.80 |
| ['Tables'] | 2187 | 75.03 |
| ['Plots and Charts'] | 756 | 68.12 |
| ['Photographs'] | 673 | 62.26 |
| ['Chemical Structures'] | 532 | 55.64 |
| ['Paintings'] | 417 | 71.22 |
| ['Sheet Music'] | 335 | 37.61 |
| ['Geometric Shapes'] | 286 | 60.84 |
| ['Medical Images'] | 155 | 52.90 |
| ['Pathological Images'] | 154 | 55.19 |
| ['Maps'] | 150 | 72.67 |
| ['Microscopic Images'] | 147 | 58.50 |

**가장 긴 출력 Top 10**

| id | subject | tokens | finish | correct |
|---|---|---|---|---|
| test_Chemistry_49 | Chemistry | 32661 | length | False |
| test_Electronics_26 | Electronics | 32661 | length | False |
| test_Computer_Science_46 | Computer_Science | 32658 | length | True |
| test_Electronics_167 | Electronics | 32658 | length | False |
| test_Electronics_158 | Electronics | 32657 | length | False |
| test_Electronics_222 | Electronics | 32657 | length | False |
| test_Music_39 | Music | 32652 | length | False |
| test_Electronics_130 | Electronics | 32651 | length | False |
| test_Music_272 | Music | 32651 | length | False |
| test_Music_77 | Music | 32644 | length | False |
