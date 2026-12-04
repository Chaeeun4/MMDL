#!/usr/bin/env bash
# Reproduce the final model (self-training round 1) from the public ViRL39K release.
#
#   ViRL39K (public)  ->  drop questions that overlap MMMU / MMMU-Pro
#                     ->  the base model answers 6,000 questions with 4 prompts (24,000 solutions = the labels)
#                     ->  keep correct, cleanly finished solutions          (code/gen_solutions.py select)
#                     ->  replace the instruction with the official MMMU wording (code/build_official_sft.py)
#                     ->  LoRA fine-tuning -> merge -> MMMU-val 900 with the official prompt
#
# Needs no /data/$USER layout and no env.sh: activate a Python environment that has requirements.txt
# installed, then run this from anywhere. Everything is written under $WORK (default ~/mmdl_work) and runs/.
#
#   bash scripts/reproduce.sh                       # full path: rebuild the data, train, evaluate
#   ADAPTER=released bash scripts/reproduce.sh      # evaluate the adapter stored in artifacts/ (no training)
#   LABELS=regen bash scripts/reproduce.sh          # also regenerate the 24,000 solutions (about 1 GPU-day)
#   STEPS="pool data" bash scripts/reproduce.sh     # only some steps: pool data adapter eval
#   SMOKE=1 STEPS=eval bash scripts/reproduce.sh    # 2 subjects x 30 questions, a 10-minute check
#
# Env: WORK  POOL (ViRL39K folder, default $WORK/ViRL39K)  GPU (index)  SEED (training seed, default 0)
#      CHECK_CONTAM=0 skips recomputing the MMMU-overlap list (the stored list is used instead)
# Rerun the same command to resume: finished steps are skipped.
# MMMU / MMMU-Pro are used for evaluation and for the overlap check only; nothing from them is trained on.
set -euo pipefail
cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

WORK="$(realpath -ms "${WORK:-$HOME/mmdl_work}")"
POOL="$(realpath -ms "${POOL:-$WORK/ViRL39K}")"
export HF_HOME="${HF_HOME:-$WORK/hf_cache}"
STEPS="${STEPS:-pool data adapter eval}"
LABELS="${LABELS:-released}"      # released: solutions stored in artifacts/ | regen: generate them again
ADAPTER="${ADAPTER:-train}"       # train: fine-tune here | released: adapter stored in artifacts/
SEED="${SEED:-0}"
CHECK_CONTAM="${CHECK_CONTAM:-1}"
SMOKE="${SMOKE:-0}"
[[ -n "${GPU:-}" ]] && export CUDA_VISIBLE_DEVICES="$GPU"
export VLLM_WORKER_MULTIPROC_METHOD=spawn TOKENIZERS_PARALLELISM=false

VIRL_REPO="TIGER-Lab/ViRL39K"
VIRL_REV="812ec617dea4bc8a4e751663b88e4ebb7de4d00e"
VIRL_PARQUET_SHA="ea1655368fd3774d37baf54c65aef345b0766f4c80d6aeac91a311fa7e4fba92"
VIRL_ZIP_SHA="49e6485a02815430fe4a468a25c03c3514adf8c2b68135068fc36c7656d8ad27"
ORIG_POOL="/data/jinagg/train_data/ViRL39K"   # image path prefix inside the stored label files
ART="artifacts/train_data"
D="$WORK/final"; CKPT="$WORK/ckpt/final_${ADAPTER}_s${SEED}"
[[ "$ADAPTER" == released ]] && CKPT="$WORK/ckpt/final_released"
mkdir -p "$WORK" "$HF_HOME" "$D" "$WORK/ckpt" runs
log() { echo "[$(date '+%F %T')] $*"; }
has() { [[ " $STEPS " == *" $1 "* ]]; }
swap() { python -c 'import sys; a, b = sys.argv[1:3]; sys.stdout.writelines(l.replace(a, b) for l in sys.stdin)' "$1" "$2"; }
same() {  # same <built file> <stored .gz>: identical once the image folder prefix is put back
  local a b
  a=$(swap "$POOL" "$ORIG_POOL" < "$1" | sha256sum | cut -d' ' -f1); b=$(zcat "$2" | sha256sum | cut -d' ' -f1)
  if [[ "$a" == "$b" ]]; then log "identical to $2 (sha256 ${a:0:16})"; else log "DIFFERENT from $2: $a vs $b"; return 1; fi
}

# ---- 1. pool: ViRL39K at a pinned revision, checksums verified ------------------------------------------
if has pool; then
  if [[ ! -f "$POOL/39Krelease.parquet" || ! -d "$POOL/images" ]]; then
    log "download $VIRL_REPO@${VIRL_REV:0:8} -> $POOL (1.8 GB)"
    python -c 'import sys; from huggingface_hub import snapshot_download as d; d(sys.argv[1], repo_type="dataset", revision=sys.argv[2], local_dir=sys.argv[3])' \
        "$VIRL_REPO" "$VIRL_REV" "$POOL"
    echo "$VIRL_ZIP_SHA  $POOL/images.zip" | sha256sum -c -
    log "unzip images"; unzip -q -o "$POOL/images.zip" -d "$POOL"
  fi
  echo "$VIRL_PARQUET_SHA  $POOL/39Krelease.parquet" | sha256sum -c -
  log "pool ready: $(find "$POOL/images" -type f | wc -l) images"
fi

# ---- 2. data: overlap list -> solutions -> selection -> official-prompt training file ---------------------
if has data; then
  ref="experiments/virl39k_overlap/virl39k_contamination.json"
  if [[ ! -f "$POOL/contamination.json" ]]; then
    if [[ "$CHECK_CONTAM" == 1 ]]; then
      log "overlap check against MMMU dev/validation/test and MMMU-Pro (downloads the benchmarks once)"
      python code/check_contamination.py --train_parquet "$POOL/39Krelease.parquet" --data_root "$HF_HOME" \
          --out "$POOL/contamination.json"
    else
      cp "$ref" "$POOL/contamination.json"
    fi
  fi
  python - "$POOL/contamination.json" "$ref" <<'PY'
import json, sys
a, b = (set(json.load(open(p))["flagged"]) for p in sys.argv[1:3])
print(f"overlap list: {len(a)} questions flagged here, {len(b)} in the stored list, identical: {a == b}")
if a != b:
    print("  only here:", sorted(a - b), "\n  only stored:", sorted(b - a))
PY

  if [[ "$LABELS" == regen ]]; then
    G="$D/regen"; mkdir -p "$G"
    if [[ ! -f "$G/gen.done" ]]; then
      log "generate: 6,000 questions x 4 prompts with the base model (resumable)"
      python code/gen_solutions.py generate --pool "$POOL" --n_questions 6000 --chunk 1024 --out "$G/gen.jsonl"
      touch "$G/gen.done"
    fi
  else
    G="$D/released"; mkdir -p "$G"
    [[ -f "$G/gen.jsonl" ]] || zcat "$ART/1_generated/gen.jsonl.gz" | swap "$ORIG_POOL" "$POOL" > "$G/gen.jsonl"
  fi
  log "select: correct + cleanly finished, at most one solution per prompt, 'concise' prompt left out"
  python code/gen_solutions.py select --gen "$G/gen.jsonl" --out_dir "$G/select" --pick random --exclude_agents concise > "$G/select.log"
  log "build: same solutions, instruction replaced by the official MMMU wording"
  python code/build_official_sft.py --from_sft "$G/select/sft.jsonl" --out_dir "$G/train" > "$G/build.log"
  python - "$G/train/train.jsonl" <<'PY'
import json, os, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
missing = [p for r in rows for p in r["images"] if not os.path.exists(p)]
print(f"training records: {len(rows)}, images missing on disk: {len(missing)}")
sys.exit(1 if missing else 0)
PY
  if [[ "$LABELS" == released ]]; then  # the rebuilt files must equal the ones the stored model was trained on
    same "$G/select/sft.jsonl" "$ART/2_selected/sft.jsonl.gz"
    same "$G/train/train.jsonl" "$ART/3_train/train.jsonl.gz"
    same "$G/train/val.jsonl" "$ART/3_train/val.jsonl.gz"
  fi
fi
G="$D/$LABELS"

# ---- 3. adapter: LoRA fine-tuning (or the stored adapter) -> merged checkpoint ----------------------------
if has adapter; then
  if [[ "$ADAPTER" == released ]]; then
    src="artifacts/checkpoints/final_model"
    if [[ ! -f "$CKPT/adapter/adapter_model.safetensors" ]]; then
      log "restore the stored adapter"
      mkdir -p "$CKPT/adapter"; cp "$src/adapter_config.json" "$CKPT/adapter/"
      cat "$src"/adapter_model.safetensors.part* > "$CKPT/adapter/adapter_model.safetensors"
      ( cd "$CKPT/adapter" && sha256sum -c "$OLDPWD/$src/SHA256SUMS" )
    fi
  elif [[ ! -f "$CKPT/adapter/adapter_config.json" ]]; then
    [[ -f "$G/train/train.jsonl" ]] || { log "missing $G/train/train.jsonl: run the data step first"; exit 1; }
    log "train LoRA (r16, alpha 32, language layers, lr 1e-4, 1 epoch, batch 1 x 16, seed $SEED; about 1 h on a 24 GB GPU)"
    python code/train_lora.py --train_jsonl "$G/train/train.jsonl" --val_jsonl "$G/train/val.jsonl" --out_dir "$CKPT" \
        --epochs 1 --grad_accum 16 --lr 1e-4 --rank 16 --target language --save_every 200 --resume --seed "$SEED"
  fi
  if [[ ! -f "${CKPT}_merged/MERGED_FROM.txt" ]]; then
    log "merge"; rm -rf "${CKPT}_merged"
    python code/merge_lora.py --adapter "$CKPT/adapter" --out "${CKPT}_merged"
  fi
fi

# ---- 4. eval: MMMU-val 900, official prompt and official sampling, base then the final model -------------------------
if has eval; then
  tag="repro"; extra=(); [[ "$SMOKE" == 1 ]] && { tag="repro_smoke"; extra=(--smoke); }
  tuned="${tag}_$(basename "$CKPT")"
  run_eval() {  # run_eval <run name> <model path>
    [[ -f "runs/$1/metrics.json" ]] && { log "eval $1 already done"; return; }
    local resume=(); [[ -d "runs/$1/per_subject" ]] && resume=(--resume)
    log "eval $1"
    MODEL_PATH="$2" DATA_ROOT="$HF_HOME" PYTHON=python bash scripts/run_eval.sh --fg \
        --run_name "$1" "${extra[@]}" "${resume[@]}" -- --prompt_variant official > "$WORK/$1.launcher.log" 2>&1 \
        || log "eval $1 exited non-zero (see runs/$1/run.log)"
    sleep 5; pkill -u "$USER" -f "Engine[C]ore" 2>/dev/null || true; sleep 10
  }
  [[ -f "${CKPT}_merged/MERGED_FROM.txt" ]] || { log "missing ${CKPT}_merged: run the adapter step first"; exit 1; }
  run_eval "${tag}_base" "Qwen/Qwen3-VL-4B-Instruct"
  run_eval "$tuned" "${CKPT}_merged"
  python code/compare_runs.py --baseline "runs/${tag}_base" "runs/$tuned" --out "$WORK/${tuned}_compare.md" || true
  log "result -> $WORK/${tuned}_compare.md   (ours: base 550 / 900, final model 595 / 900; see README.md)"
fi
log "done"
