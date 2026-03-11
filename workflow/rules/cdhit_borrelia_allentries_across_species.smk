rule cdhit_borrelia_allentries_across_species:
    input:
        fasta = str(
            RES_DIR
            / "merged"
            / "borrelia_allentries"
            / "across_species"
            / "borrelia_all_species.fasta"
        )
    output:
        fasta = str(
            RES_DIR
            / "cdhit"
            / "borrelia_allentries"
            / "across_species"
            / "borrelia_all_species.deredund.fasta"
        )
    log:
        out = str(
            LOGS_DIR
            / "cdhit"
            / "borrelia_allentries"
            / "across_species"
            / "borrelia_allentries.out"
        ),
        err = str(
            LOGS_DIR
            / "cdhit"
            / "borrelia_allentries"
            / "across_species"
            / "borrelia_allentries.err"
        )
    params:
        cutoff = config["tools"]["cdhit"]["borrelia_across_species"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["borrelia_across_species"]["kmer"],
        lenthr = config["tools"]["cdhit"]["borrelia_across_species"]["lenthr"],
        glbl   = config["tools"]["cdhit"]["borrelia_across_species"]["glbl"],
        greedy = config["tools"]["cdhit"]["borrelia_across_species"]["greedy"],
        header = config["tools"]["cdhit"]["borrelia_across_species"]["remove_fasta_header"]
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