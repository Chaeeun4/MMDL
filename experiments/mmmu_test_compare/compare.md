| run | settings | n | baseline | run | Δ (%p) | W→C / C→W | McNemar p | seed-noise flips | mean tokens | length stops |
|---|---|---|---|---|---|---|---|---|---|---|
| test_offc1b | ckpt=offc1b_ft_merged | 10500 | 59.4% | 63.8% | +4.5 | 1405 / 937 | 3.6e-22 | n/a | 4163 | 640 |

How to read: Δ and flips are computed on the questions each run covered. 'seed-noise flips' = how many of those questions changed correctness between the baseline and a rerun with only a different seed; a real effect needs W→C minus C→W well above that net noise and a small McNemar p.
