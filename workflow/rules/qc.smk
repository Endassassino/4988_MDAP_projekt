rule fastqc_raw:
    input:
        read1="data/raw/{sample}_1.fastq.gz",
        read2="data/raw/{sample}_2.fastq.gz"

    output:
        html1="results/qc/raw/{sample}_1_fastqc.html",
        zip1="results/qc/raw/{sample}_1_fastqc.zip",
        html2="results/qc/raw/{sample}_2_fastqc.html",
        zip2="results/qc/raw/{sample}_2_fastqc.zip"

    log:
        "logs/qc/raw/{sample}.log"

    benchmark:
        "benchmark/qc/raw/{sample}.txt"

    threads:
        2

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p results/qc/raw logs/qc/raw benchmark/qc/raw

        fastqc \
            -t {threads} \
            -o results/qc/raw \
            {input.read1} {input.read2} \
            > {log} 2>&1
        """


rule multiqc:
    input:
        expand(
            "results/qc/raw/{sample}_1_fastqc.zip",
            sample=SAMPLES
        ),
        expand(
            "results/qc/raw/{sample}_2_fastqc.zip",
            sample=SAMPLES
        )

    output:
        "results/qc/multiqc/multiqc_report.html"

    log:
        "logs/qc/multiqc.log"

    benchmark:
        "benchmark/qc/multiqc.txt"

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p results/qc/multiqc benchmark/qc

        multiqc \
            results/qc/raw \
            -o results/qc/multiqc \
            > {log} 2>&1
        """
