"""Base 대 최종 모델 정확도 그래프(README용)를 그립니다.

숫자는 experiments/ 아래 원자료에서 센 정답 수입니다(공식 프롬프트, 학습 seed 0).
사용: python code/plot_results.py  ->  assets/results.png
"""
from pathlib import Path

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib import font_manager

# (평가, 문항 수, Base 정답 수, 최종 모델 정답 수)
ROWS = [
    ("MMMU test", 10500, 6232, 6700),
    ("MMMU val", 900, 550, 595),
    ("MMMU-Pro standard", 1730, 859, 930),
    ("MMMU-Pro vision", 1730, 646, 866),
]
GRAY, BLUE, INK, SUB = "#a3a3a3", "#257de0", "#191919", "#666666"

for f in font_manager.findSystemFonts():
    if "NanumSquare_acR" in f or "NanumGothic.ttf" in f:
        font_manager.fontManager.addfont(f)
        plt.rcParams["font.family"] = font_manager.FontProperties(fname=f).get_name()
        break
plt.rcParams["axes.unicode_minus"] = False

fig, ax = plt.subplots(figsize=(9, 4.6), dpi=200)
w = 0.34
for i, (name, n, b, t) in enumerate(ROWS):
    pb, pt = 100 * b / n, 100 * t / n
    ax.bar(i - w / 2 - 0.01, pb, w, color=GRAY, label="Base" if i == 0 else None)
    ax.bar(i + w / 2 + 0.01, pt, w, color=BLUE, label="최종 모델" if i == 0 else None)
    ax.text(i - w / 2 - 0.01, pb + 1, f"{pb:.1f}", ha="center", va="bottom", color=SUB, fontsize=11)
    ax.text(i + w / 2 + 0.01, pt + 1, f"{pt:.1f}", ha="center", va="bottom", color=INK, fontsize=11, fontweight="bold")
    ax.text(i, pt + 6.5, f"+{pt - pb:.1f}%p", ha="center", va="bottom", color=INK, fontsize=12, fontweight="bold")

ax.set_xticks(range(len(ROWS)))
ax.set_xticklabels([f"{r[0]}\n({r[1]:,}문항)" for r in ROWS], fontsize=11, color=INK)
ax.set_ylim(0, 82)
ax.set_yticks([0, 20, 40, 60, 80])
ax.set_ylabel("정확도 (%)", color=SUB, fontsize=11)
ax.tick_params(axis="y", colors=SUB, length=0)
ax.tick_params(axis="x", length=0)
ax.grid(axis="y", color="#e6e6e6", linewidth=0.8)
ax.set_axisbelow(True)
for s in ("top", "right", "left"):
    ax.spines[s].set_visible(False)
ax.spines["bottom"].set_color("#bdbdbd")
ax.legend(loc="upper right", frameon=False, ncol=2, fontsize=11)
ax.set_title("Qwen3-VL-4B-Instruct: Base 대 최종 모델 (자가 학습 1라운드)", loc="left", fontsize=13, color=INK, pad=12)
fig.tight_layout()
out = Path(__file__).resolve().parent.parent / "assets" / "results.png"
out.parent.mkdir(exist_ok=True)
fig.savefig(out, facecolor="white")
print(out)
