rule filter_cdhit:
    input:
        fasta = str(IN_DIR / "all.fasta")
    output:
        fasta = str(RES_DIR / "cdhit/all_deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit/PanBorrelia.out"),
        err = str(LOGS_DIR / "cdhit/PanBorrelia.err")
    params:
        cutoff = config["tools"]["cdhit"]["cutoff"],
        kmer = config["tools"]["cdhit"]["kmer"],
        lenthr = config["tools"]["cdhit"]["lenthr"],
        glbl = config["tools"]["cdhit"]["glbl"],
        greedy = config["tools"]["cdhit"]["greedy"],
        header = config["tools"]["cdhit"]["remove_fasta_header"]
    threads: config["tools"]["cdhit"]["threads"]
    resources:
      mem_mb_per_cpu = config["tools"]["cdhit"]["mem_per_cpu"],
      runtime = config["tools"]["cdhit"]["time_min"]
    conda: str(ENVS_DIR /"cdhit.yml")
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