rule bwa_index:
    input:
        "data/reference/corona.fasta"

    output:
        expand(
            "data/reference/corona.fasta.{ext}",
            ext=["amb", "ann", "bwt", "pac", "sa"]
        )

    log:
        "logs/mapping/bwa_index.log"

    benchmark:
        "benchmark/mapping/bwa_index.txt"

    threads:
        8

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p logs/mapping benchmark/mapping

        bwa index \
            {input} \
            > {log} 2>&1
        """


rule bwa_mapping:
    input:
        read1="data/raw/{sample}_1.fastq.gz",
        read2="data/raw/{sample}_2.fastq.gz",
        reference="data/reference/corona.fasta",
        index=expand(
            "data/reference/corona.fasta.{ext}",
            ext=["amb", "ann", "bwt", "pac", "sa"]
        )

    output:
        "results/mapping/{sample}.sam"

    log:
        "logs/mapping/{sample}.log"

    benchmark:
        "benchmark/mapping/{sample}.txt"

    threads:
        8

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p results/mapping logs/mapping benchmark/mapping

        bwa mem \
            -t {threads} \
            {input.reference} \
            {input.read1} \
            {input.read2} \
            > {output} \
            2> {log}
        """


rule samtools_sort:
    input:
        "results/mapping/{sample}.sam"

    output:
        bam="results/mapping/{sample}.sorted.bam",
        bai="results/mapping/{sample}.sorted.bam.bai"

    log:
        "logs/mapping/sort_{sample}.log"

    benchmark:
        "benchmark/mapping/sort_{sample}.txt"

    threads:
        4

    conda:
        "../envs/environment.yaml"

    shell:
        """
        samtools sort \
            -@ {threads} \
            -o {output.bam} \
            {input} \
            > {log} 2>&1

        samtools index \
            {output.bam} \
            > {log} 2>&1
        """
