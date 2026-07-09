rule generate_report:
    input:
        multiqc="results/qc/multiqc/multiqc_report.html",
        variants=expand(
            "results/variants/{sample}.filtered.vcf.gz",
            sample=SAMPLES
        ),
        bams=expand(
            "results/mapping/{sample}.sorted.bam",
            sample=SAMPLES
        )

    output:
        "results/reports/SARSCoV2_analysis_report.html"

    log:
        "logs/reporting/report.log"

    benchmark:
        "benchmark/reporting/report.txt"

    conda:
        "../envs/environment.yaml"

    shell:
        """
        mkdir -p results/reports logs/reporting benchmark/reporting

        echo "SARS-CoV-2 Variant Analysis Report" > {output}

        echo "" >> {output}
        echo "Samples:" >> {output}
        echo "{input.variants}" >> {output}

        echo "" >> {output}
        echo "Generated files:" >> {output}
        echo "BAM files:" >> {output}
        echo "{input.bams}" >> {output}

        echo "MultiQC report:" >> {output}
        echo "{input.multiqc}" >> {output}
        """
