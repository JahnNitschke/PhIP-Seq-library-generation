rule cdhit_dengue_allentries_within_serotype:
    input:
        fasta = str(RES_DIR / "merged" / "dengue_allentries" / "within_serotype"  / "{serotype}.fasta")
        #str(RES_DIR / "merged" / "Dengue" / "All_entries_by_serotype"  / "{serotype}.fasta")
    output:
        fasta = str(RES_DIR / "cdhit" / "dengue" / "all_entries_by_serotype"  / "{serotype}.deredund.fasta")
    log:
        out = str(LOGS_DIR / "cdhit" / "dengue" / "all_entries_by_serotype"  / "{serotype}.out"),
        err = str(LOGS_DIR / "cdhit" / "dengue" / "all_entries_by_serotype"  / "{serotype}.err")
    params:
        cutoff = config["tools"]["cdhit"]["dengue"]["cutoff"],
        kmer   = config["tools"]["cdhit"]["dengue"]["kmer"],
        lenthr = config["tools"]["cdhit"]["dengue"]["lenthr"],
        glbl   = config["tools"]["cdhit"]["dengue"]["glbl"],
        greedy = config["tools"]["cdhit"]["dengue"]["greedy"],
        header = config["tools"]["cdhit"]["dengue"]["remove_fasta_header"]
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
