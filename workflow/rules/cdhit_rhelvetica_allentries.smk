rule cdhit_rhelvetica_allentries:
    input:
        fasta = str(RES_DIR / "clean_headers" / "Rickettsia_helvetica" / "uniprotkb_taxonomy_id_35789_2025_12_16.fasta")
    output:
        fasta = str(RES_DIR / "cdhit" / "rhelvetica" / "rhelvetica_allentries.deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit" / "rhelvetica"  / "all_entries.out"),
        err = str(LOGS_DIR / "cdhit" / "rhelvetica"  / "all_entries.err")
    params:
        cutoff = config["tools"]["cdhit"]["rhelvetica"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["rhelvetica"]["kmer"],
        lenthr = config["tools"]["cdhit"]["rhelvetica"]["lenthr"],
        glbl   = config["tools"]["cdhit"]["rhelvetica"]["glbl"],
        greedy = config["tools"]["cdhit"]["rhelvetica"]["greedy"],
        header = config["tools"]["cdhit"]["rhelvetica"]["remove_fasta_header"]
    threads: config["tools"]["cdhit"]["threads"]
    resources:
        mem_mb_per_cpu = config["tools"]["cdhit"]["mem_per_cpu"],
        runtime        = config["tools"]["cdhit"]["time_min"]
    conda: str(ENVS_DIR / "cdhit.yml")
    shell:
        r"""
        cd-hit \
          -i {input.fasta} \
          -o {output.fasta} \
          -c {params.cutoff} \
          -n {params.kmer} \
          -aS {params.lenthr} \
          -G {params.glbl} \
          -g {params.greedy} \
          -d {params.header} \
          -T {threads} \
          -M {resources.mem_mb_per_cpu} \
          1> >(tee {log.out}) 2> >(tee {log.err} >&2)
        """
