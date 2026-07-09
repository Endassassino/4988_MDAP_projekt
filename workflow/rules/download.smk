rule download_reads:
    output:
        read1="data/raw/{sample}_1.fastq.gz",
        read2="data/raw/{sample}_2.fastq.gz"
    log:
        "logs/download/{sample}.log"
    benchmark:
        "benchmark/download/{sample}.txt"
    threads:
        4
    conda:
        "../envs/environment.yaml"
    shell:
        """
        mkdir -p data/raw logs/download benchmark/download

        prefetch {wildcards.sample} > {log} 2>&1

        fasterq-dump {wildcards.sample} \
            --split-files \
            --threads {threads} \
            --outdir data/raw >> {log} 2>&1

        gzip -f data/raw/{wildcards.sample}_1.fastq
        gzip -f data/raw/{wildcards.sample}_2.fastq
        """
