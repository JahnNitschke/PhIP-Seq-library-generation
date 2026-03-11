rule cdhit_tbev_allentries:
    input:
        fasta = str(RES_DIR / "clean_headers" / "TBEV" / "all_entries"  / "uniprotkb_taxonomy_id_11084_AND_reviewe_2026_01_16.fasta")
    output:
        fasta = str(RES_DIR / "cdhit" / "tbev" / "all_entries"  / "tbev_allentries.deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit" / "tbev" / "all_entries"  / "all_entries.out"),
        err = str(LOGS_DIR / "cdhit" / "tbev" / "all_entries"  / "all_entries.err")
    params:
        cutoff = config["tools"]["cdhit"]["tbev"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["tbev"]["kmer"],
        lenthr = config["tools"]["cdhit"]["tbev"]["lenthr"],
        glbl   = config["tools"]["cdhit"]["tbev"]["glbl"],
        greedy = config["tools"]["cdhit"]["tbev"]["greedy"],
        header = config["tools"]["cdhit"]["tbev"]["remove_fasta_header"]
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
