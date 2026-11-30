# rnamodbench test dataset

Small dataset for the `test` profile and CI of
[bhargava-morampalli/rnamodbench](https://github.com/bhargava-morampalli/rnamodbench).
The pipeline reads it from the tag `rnamodbench-v1.0`; changing any data or samplesheet file needs a new tag (e.g. `rnamodbench-v1.1`).

| Path | Contents |
|---|---|
| `fastq/{native,ivt}_{16s,23s}_rep1.fastq.gz` | 50 reads each: E. coli K-12 native (modified) and IVT (unmodified) direct-RNA nanopore reads, replicate 1 |
| `fast5/{native,ivt}_fast5.tar.gz` | Multi-read FAST5 with exactly the 100 reads in that type's two FASTQs (one archive per sample type) |
| `reference/k12_16S.fa`, `reference/k12_23S.fa` | 16S (`16s_88_rrsE`) and 23S (`23s_78_rrlB`) references |
| `samplesheet/test.csv`, `samplesheet/references.csv` | Samplesheets used by `-profile test`, with URLs pinned to the tag |

## How it was made

`make_test_dataset.sh` takes the filtlong 100x-filtered reads and keeps 50 per sample and target
(`seqkit shuffle -s 42 | seqkit head -n 50`). It then extracts the same reads from the raw FAST5 with
`fast5_subset`. The archives use fixed tar metadata and `gzip -n`, so a rebuild gives identical bytes.
The raw data are not public: the script records how the data were made but cannot be rerun outside the original machine.
