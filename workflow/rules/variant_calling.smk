rule index_reference_fai:
    input:
        "data/reference/corona.fasta"

    output:
        "data/reference/corona.fasta.fai"

    log:
        "logs/variants/reference_index.log"

    benchmark:
        "benchmark/variants/reference_index.txt"

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p logs/variants benchmark/variants

        samtools faidx \
            {input} \
            > {log} 2>&1
        """


rule variant_calling:
    input:
        bam="results/mapping/{sample}.sorted.bam",
        bai="results/mapping/{sample}.sorted.bam.bai",
        reference="data/reference/corona.fasta",
        fai="data/reference/corona.fasta.fai"

    output:
        vcf="results/variants/{sample}.raw.vcf.gz"

    log:
        "logs/variants/{sample}.bcftools.log"

    benchmark:
        "benchmark/variants/{sample}.txt"

    threads:
        4

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p results/variants logs/variants benchmark/variants

        bcftools mpileup \
            -f {input.reference} \
            -q {config[variants][mpileup_min_mapq]} \
            -Q {config[variants][mpileup_min_baseq]} \
            -Ou \
            {input.bam} \
        | bcftools call \
            -mv \
            -Oz \
            -o {output.vcf} \
            > {log} 2>&1

        tabix -p vcf {output.vcf}
        """


rule filter_variants:
    input:
        "results/variants/{sample}.raw.vcf.gz"

    output:
        "results/variants/{sample}.filtered.vcf.gz"

    log:
        "logs/variants/{sample}.filter.log"

    benchmark:
        "benchmark/variants/{sample}_filter.txt"

    conda:
        "../envs/environment.yaml"

    shell:
        """
        bcftools filter \
            -i 'QUAL>={config[variants][min_quality]} && DP>={config[variants][min_depth]}' \
            {input} \
            -Oz \
            -o {output} \
            > {log} 2>&1

        tabix -p vcf {output}
        """
