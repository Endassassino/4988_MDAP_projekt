# SARS-CoV-2 Variant Analysis Pipeline

## Opis projektu

Projekt przedstawia implementację skalowalnego i reprodukowalnego potoku analizy wariantów genetycznych wirusa SARS-CoV-2 z wykorzystaniem systemu zarządzania przepływami pracy (WMS) **Snakemake**.

Celem projektu jest automatyzacja procesu:

- pobierania danych sekwencjonowania,
- kontroli jakości odczytów,
- przygotowania genomu referencyjnego,
- mapowania odczytów do genomu SARS-CoV-2,
- identyfikacji wariantów genetycznych,
- generowania raportów wynikowych.

Pipeline został przygotowany zgodnie z zasadami reprodukowalności analiz bioinformatycznych:
- wersjonowanie kodu poprzez Git,
- izolowane środowisko Conda,
- automatyczne śledzenie zależności pomiędzy etapami,
- możliwość ponownego uruchomienia tylko niezakończonych etapów.

---

# Dane wejściowe

## Dane sekwencjonowania

Dane wejściowe pochodzą z NCBI SRA.

Źródło:

- Biosample: `SAMN33344176`

Próbki wykorzystywane w analizie:


SRR23609077
SRR23609078
SRR23609079
SRR23609080
SRR23609081
SRR23609082
SRR23609083
SRR23609084
SRR23609085
SRR23609086


Dane są typu:

- paired-end sequencing
- format FASTQ.gz

Pliki FASTQ nie są przechowywane w repozytorium GitHub.

---

## Genom referencyjny

Referencja:


SARS-CoV-2 Wuhan-Hu-1
NC_045512.2


Plik:


data/reference/corona.fasta


Wykorzystywany do:

- indeksowania BWA,
- mapowania odczytów,
- identyfikacji wariantów.

---

# Struktura projektu


SARSCoV2_pipeline/

├── Snakefile
├── config.yaml
├── README.md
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
│ ├── trimmed/
│ └── reference/
│ └── corona.fasta
│
├── results/
│
├── logs/
│
└── benchmark/


---

# Wymagania

## Oprogramowanie

Pipeline wymaga:

- Linux
- Conda / Miniconda
- Snakemake >= 9

Wykorzystywane narzędzia:

| Narzędzie | Zastosowanie |
|-|-|
| SRA Toolkit | pobieranie danych NCBI |
| FastQC | kontrola jakości |
| MultiQC | agregacja raportów QC |
| BWA | mapowanie odczytów |
| Samtools | sortowanie i indeksowanie BAM |
| Bcftools | identyfikacja wariantów |

---

# Instalacja środowiska

Utworzenie środowiska Snakemake:

```bash
conda create -n snakemake python=3.14 snakemake -c conda-forge -c bioconda

Aktywacja:

conda activate snakemake

Konfiguracja Conda:

conda config --set channel_priority strict
Uruchomienie pipeline
Test poprawności workflow

Najpierw wykonanie suchego przebiegu:

snakemake -n
Pełne wykonanie analizy

Uruchomienie z automatycznym tworzeniem środowisk:

snakemake \
--use-conda \
--cores 8

Snakemake automatycznie:

pobierze dane,
wykona QC,
przygotuje indeks referencji,
wykona mapowanie,
wygeneruje BAM,
wykona calling wariantów,
stworzy raport.
Opis plików konfiguracyjnych
config.yaml

Główny plik konfiguracyjny pipeline.

Zawiera:

lokalizację tabeli próbek,
genom referencyjny,
liczbę wątków,
parametry filtrowania wariantów.

Przykład:

samples: "config/samples.tsv"

reference:
  fasta: "data/reference/corona.fasta"

threads:
  mapping: 8

variants:
  min_quality: 30
  min_depth: 10
samples.tsv

Tabela zawierająca identyfikatory próbek.

Format:

sample
SRR23609077
SRR23609078
SRR23609079
Etapy pipeline
1. Pobieranie danych

Reguła:

download.smk

Narzędzia:

prefetch
fasterq-dump

Wynik:

data/raw/*.fastq.gz
2. Kontrola jakości

Reguła:

qc.smk

Narzędzia:

FastQC
MultiQC

Wyniki:

results/qc/

Raport:

results/qc/multiqc/multiqc_report.html
3. Przygotowanie referencji

Reguła:

mapping.smk

Tworzony jest indeks BWA:

corona.fasta.bwt
corona.fasta.pac
corona.fasta.ann
corona.fasta.amb
corona.fasta.sa
4. Mapowanie

Narzędzie:

bwa mem

Wyniki:

results/mapping/*.sam
5. Sortowanie i indeksowanie BAM

Narzędzie:

samtools

Wyniki:

results/mapping/*.sorted.bam
results/mapping/*.sorted.bam.bai
6. Calling wariantów

Reguła:

variant_calling.smk

Narzędzie:

bcftools

Etapy:

mpileup
call
filter

Wyniki:

results/variants/*.filtered.vcf.gz
Wyniki końcowe

Pipeline generuje:

Raport analizy
results/reports/SARSCoV2_analysis_report.html
Raport Snakemake
results/reports/snakemake_report.html
Graf DAG
results/reports/SARSCoV2_DAG.png
Reprodukowalność

Pipeline zapewnia reprodukowalność poprzez:

wersjonowanie kodu Git,
pliki konfiguracyjne,
środowisko Conda,
automatyczne zarządzanie zależnościami,
możliwość wznowienia analizy:
snakemake --use-conda --cores 8 --rerun-incomplete
Generowanie DAG

Graf zależności workflow:

snakemake --dag | dot -Tpng > results/reports/SARSCoV2_DAG.png
