## --------------------------------------------------------------------------------
## Krakenuniq rules
##
## This module contains rules for:
## - Metagenomic classification with Krakenuniq
## --------------------------------------------------------------------------------


rule classify:
    input:
        fq=get_fq
    output:
        classify=OUT_DIR
        + "/{unit_id}/classify/{unit_prefix}."
        + PREFIX
        + ".krakenuniq_class.tsv.gz",
        rep=OUT_DIR
        + "/{unit_id}/report/{unit_prefix}."
        + PREFIX
        + ".krakenuniq_report.tsv",
    log:
        OUT_DIR + "/{unit_id}/log/{unit_prefix}." + PREFIX + ".classify.log",
    threads: config["krakenuniq"]["threads"]
    priority: 1000
    params:
        db=config["krakenuniq"]["db"]
    shell:
        """     
        (krakenuniq --db {params.db} --threads {threads} --only-classified-output --report-file {output.rep} {input.fq} |\
        gzip > {output.classify}) 2> {log}
        """
    
rule files_collect:
    input:
        classify=OUT_DIR
        + "/{unit_id}/classify/{unit_prefix}."
        + PREFIX
        + ".krakenuniq_class.tsv.gz",
        rep=OUT_DIR
        + "/{unit_id}/report/{unit_prefix}."
        + PREFIX
        + ".krakenuniq_report.tsv",
    output:
        stamp=OUT_DIR + "/{unit_id}/stages/{unit_prefix}.all.done",
    priority: 1000
    shell:
        """
        touch {output}
        """
