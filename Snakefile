configfile: "config.yaml"


import pandas as pd


samples_table = pd.read_csv(
    config["samples"],
    sep="\t"
)


SAMPLES = samples_table["sample"].tolist()


include: "workflow/rules/download.smk"
include: "workflow/rules/qc.smk"
include: "workflow/rules/mapping.smk"
include: "workflow/rules/variant_calling.smk"
include: "workflow/rules/reporting.smk"


rule all:
    input:
        "results/qc/multiqc/multiqc_report.html",
        expand(
            "results/mapping/{sample}.sorted.bam",
            sample=SAMPLES
        ),
        expand(
            "results/mapping/{sample}.sorted.bam.bai",
            sample=SAMPLES
        ),
        expand(
            "results/variants/{sample}.filtered.vcf.gz",
            sample=SAMPLES
        ),
        "results/reports/SARSCoV2_analysis_report.html"
