## --------------------------------------------------------------------------------
## Krakenuniq rules
##
## This module contains rules for:
## - Metagenomic classification with Krakenuniq
## --------------------------------------------------------------------------------


def get_unit_reports(wildcards):
    """Get all report files for a given unit_prefix."""
    unit_rows = unit_df[unit_df["unit_prefix"] == wildcards.unit_prefix]
    return (
        OUT_DIR
        + "/"
        + unit_rows["unit_prefix"]
        + "/report/"
        + unit_rows["unit_id"]
        + "."
        + PREFIX
        + ".krakenuniq_report.tsv"
    ).tolist()


def get_unit_ids(wildcards):
    """Get all unit_id values for a given unit_prefix (aligned with reports order)."""
    unit_rows = unit_df[unit_df["unit_prefix"] == wildcards.unit_prefix]
    return unit_rows["unit_id"].tolist()


rule classify:
    input:
        fq=get_fq
    output:
        classify=OUT_DIR
        + "/{unit_prefix}/classify/{unit_id}."
        + PREFIX
        + ".krakenuniq_class.tsv.gz",
        rep=OUT_DIR
        + "/{unit_prefix}/report/{unit_id}."
        + PREFIX
        + ".krakenuniq_report.tsv",
    log:
        OUT_DIR + "/{unit_prefix}/log/{unit_id}." + PREFIX + ".classify.log",
    threads: config["krakenuniq"]["threads"]
    priority: 1000
    params:
        db=config["krakenuniq"]["db"]
    shell:
        """     
        (krakenuniq --db {params.db} --threads {threads} --only-classified-output --report-file {output.rep} {input.fq} |\
        gzip > {output.classify}) 2> {log}
        """


rule aggregate_reports:
    input:
        reports=get_unit_reports,
    output:
        aggregated=OUT_DIR
        + "/{unit_prefix}/report/{unit_prefix}."
        + PREFIX
        + ".krakenuniq_report_aggregated.tsv",
    params:
        unit_ids=get_unit_ids,
    shell:
        """
        (
        echo -e "unit_id\tunit_prefix\tpercent_reads\tnumber_reads_total\tnumber_reads_taxon\tunique_kmers\tduplication_rate\tcoverage\ttax_id\ttax_rank\ttax_name"
        for i in $(seq 0 $(($(echo {params.unit_ids} | wc -w) - 1))); do
            unit_id=$(echo {params.unit_ids} | cut -d' ' -f$((i+1)))
            report=$(echo {input.reports} | cut -d' ' -f$((i+1)))
            (
              case "$report" in
                *.gz) gzip -cd "$report" ;;
                *)    cat "$report" ;;
              esac
            ) | grep -v "^#" | mawk -F'\t' -v OFS='\t' -v unit="$unit_id" -v prefix="{wildcards.unit_prefix}" 'NR>1{{gsub(/^[ ]+|[ ]+$/, "", $9); print unit,prefix,$0}}' || true
        done
        ) > {output.aggregated}
        """
