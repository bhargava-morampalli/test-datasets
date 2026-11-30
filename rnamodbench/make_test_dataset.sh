#!/usr/bin/env bash
# Builds the CI-sized rnamodbench test dataset from the filtlong 100x run.
set -euo pipefail
N_READS=${N_READS:-50}          # reads per sample per target
SEED=42
SRC=/home/bmorampa/isolates_rnamods/filtlong_testdata
FAST5_ROOT=/mnt/rohan           # contains k12_native_fast5/ and k12_ivt_fast5/
OUT=$(cd "$(dirname "$0")" && pwd)
SEQKIT=quay.io/biocontainers/seqkit:2.3.1--h9ee0642_0
FAST5API=quay.io/biocontainers/ont-fast5-api:4.1.0--pyhdfd78af_0
dk() { docker run --rm -u "$(id -u):$(id -g)" -v "$SRC:$SRC:ro" -v "$FAST5_ROOT:$FAST5_ROOT:ro" -v "$OUT:$OUT" -w "$OUT" "$@"; }

mkdir -p "$OUT"/{fastq,fast5,.work}
for type in native ivt; do
    : > "$OUT/.work/${type}_ids.txt"
    for target in 16s 23s; do
        in=$(ls "$SRC/$target/$type/"*_1_100x_filtlong.fastq.gz)        # replicate 1
        out="$OUT/fastq/${type}_${target}_rep1.fastq.gz"
        dk "$SEQKIT" sh -c "seqkit shuffle -s $SEED '$in' | seqkit head -n $N_READS | gzip -n > '$out'"
        dk "$SEQKIT" seqkit seq -n -i "$out" >> "$OUT/.work/${type}_ids.txt"
    done
    dk "$FAST5API" fast5_subset --input "$FAST5_ROOT/k12_${type}_fast5" --recursive \
        --read_id_list "$OUT/.work/${type}_ids.txt" --save_path "$OUT/.work/${type}_fast5"
    tar --sort=name --mtime='2026-01-01' --owner=0 --group=0 --numeric-owner \
        -C "$OUT/.work/${type}_fast5" -cf - . | gzip -n > "$OUT/fast5/${type}_fast5.tar.gz"
done
rm -rf "$OUT/.work"
