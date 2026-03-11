rule cdhit_tiles_orf:
    input:
        fasta = str(RES_DIR / "pepsyn/tiles_orf.fasta")
    output:
        fasta = str(RES_DIR / "cdhit" / "tiles" / "tiles_orf.deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit" / "tiles_orf" / "tiles_orf.out"),
        err = str(LOGS_DIR / "cdhit" / "tiles_orf" / "tiles_orf.err")
    params:
        cutoff = config["tools"]["cdhit"]["tiles_orf"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["tiles_orf"]["kmer"],
        minalign = config["tools"]["cdhit"]["tiles_orf"]["minalign"],
        lenthr = config["tools"]["cdhit"]["tiles_orf"]["lenthr"],
        shothr = config["tools"]["cdhit"]["tiles_orf"]["shothr"],
        glbl   = config["tools"]["cdhit"]["tiles_orf"]["glbl"],
        greedy = config["tools"]["cdhit"]["tiles_orf"]["greedy"],
        header = config["tools"]["cdhit"]["tiles_orf"]["remove_fasta_header"]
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
          -A {params.minalign} \
          -aS {params.shothr} \
          -aL {params.lenthr} \
          -G {params.glbl} \
          -g {params.greedy} \
          -d {params.header} \
          -T {threads} \
          -M {resources.mem_mb_per_cpu} \
          1> >(tee {log.out}) 2> >(tee {log.err} >&2)
        """



