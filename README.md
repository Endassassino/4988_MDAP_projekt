## Opis projektu

Pipeline służy do automatycznej identyfikacji wariantów genetycznych wirusa SARS-CoV-2 na podstawie danych sekwencjonowania typu paired-end.

Workflow został zaimplementowany w systemie WMS:

- Snakemake

Pipeline realizuje:

- pobranie danych sekwencjonowania,
- kontrolę jakości odczytów,
- mapowanie do genomu referencyjnego,
- sortowanie i indeksowanie BAM,
- identyfikację wariantów,
- filtrowanie wariantów,
- generowanie raportów.

---

# Struktura projektu

SARSCoV2_pipeline/

├── Snakefile
├── config.yaml
├── README.md
├── .gitignore
│
├── config/
│ └── samples.tsv
│
├── workflow/
│ ├── rules/
│ │ ├── download.smk
│ │ ├── qc.smk
│ │ ├── mapping.smk
│ │ ├── variant_calling.smk
│ │ └── reporting.smk
│ │
│ └── envs/
│ └── environment.yaml
│
├── data/
│ ├── raw/
│ └── reference/
│
├── results/
│
├── logs/
│
└── benchmark/

---

# Dane wejściowe

## Sekwencje

Źródło:

NCBI SRA

Biosample:

SAMN33344176

Format:

FASTQ paired-end

Przykład:

sample_1.fastq.gz
sample_2.fastq.gz

Lista próbek znajduje się w:

config/samples.tsv

---

# Genom referencyjny

Organizm:

SARS-CoV-2

Referencja:

Wuhan-Hu-1

Plik:

data/reference/corona.fasta

---

# Wymagania

Wymagane programy:

- Conda
- Snakemake
- Graphviz

Instalacja środowiska:

conda create -n snakemake snakemake

Aktywacja:

conda activate snakemake

Uruchomienie pipeline
Sprawdzenie poprawności
snakemake -n
Utworzenie środowiska
snakemake \
--use-conda \
--conda-create-envs-only
Uruchomienie analizy
snakemake \
--use-conda \
--cores 8
Generowanie grafu DAG
snakemake \
--dag | dot \
-Tpng \
-o dag.png

Wynik:

dag.png
Raport wykonania
snakemake \
--report report.html

Wynik:

report.html
Wyniki
Kontrola jakości
results/qc/

Raport:

multiqc_report.html
Mapowanie
results/mapping/

Pliki:

*.sorted.bam
*.sorted.bam.bai
Warianty
results/variants/

Pliki:

*.filtered.vcf.gz
Raport końcowy
results/reports/SARSCoV2_analysis_report.html
Benchmarkowanie

Pipeline zapisuje informacje o wykonaniu w:

benchmark/

Zawiera:

czas wykonania,
zużycie pamięci,
wykorzystanie CPU.
Reprodukowalność

# 4988_MDAP_projekt
