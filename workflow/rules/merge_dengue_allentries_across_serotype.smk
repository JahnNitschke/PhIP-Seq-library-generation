rule merge_dengue_allentries_across_serotype:
    input:
        fastas = expand(
            str(RES_DIR / "cdhit" / "dengue" / "all_entries_by_serotype"  / "{serotype}.deredund.fasta"),
            serotype=SEROTYPE
        )
    output:
        fasta = str(RES_DIR / "merged" / "dengue_allentries" / "across_serotype"  / "dengue_all_serotypes.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "dengue_allentries" / "across_serotype"  / "all.out"),
        err = str(LOGS_DIR / "merged" / "dengue_allentries" / "across_serotype"  / "all.err")
    shell:
        r"""
        cat {input.fastas} > {output.fasta} \
        1> >(tee {log.out}) 2> >(tee {log.err} >&2)
        """