rule cdhit_borrelia_allentries_within_species:
    input:
        fasta = str(RES_DIR / "merged" / "borrelia_allentries" / "within_species"  / "{species}.fasta")
    output:
        fasta = str(RES_DIR / "cdhit" / "borrelia_allentries" / "within_species"  / "{species}.deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit" / "borrelia_allentries" / "within_species"  / "{species}.out"),
        err = str(LOGS_DIR / "cdhit" / "borrelia_allentries" / "within_species"  / "{species}.err")
    params:
        cutoff = config["tools"]["cdhit"]["borrelia_within_species"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["borrelia_within_species"]["kmer"],
        lenthr = config["tools"]["cdhit"]["borrelia_within_species"]["lenthr"],
        glbl   = config["tools"]["cdhit"]["borrelia_within_species"]["glbl"],
        greedy = config["tools"]["cdhit"]["borrelia_within_species"]["greedy"],
        header = config["tools"]["cdhit"]["borrelia_within_species"]["remove_fasta_header"]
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
