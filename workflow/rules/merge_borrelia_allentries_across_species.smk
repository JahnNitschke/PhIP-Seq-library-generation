rule merge_borrelia_allentries_across_species:
    input:
        fastas = expand(
            str(RES_DIR / "cdhit" / "borrelia_allentries" / "within_species" / "{species}.deredund.fasta"),
            species=SPECIES
        )
    output:
        fasta = str(RES_DIR / "merged" / "borrelia_allentries" / "across_species"  / "borrelia_all_species.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "borrelia_allentries" / "across_species"  / "all.out"),
        err = str(LOGS_DIR / "merged" / "borrelia_allentries" / "across_species"  / "all.err")
    shell:
        r"""
        cat {input.fastas} > {output.fasta} \
        1> >(tee {log.out}) 2> >(tee {log.err} >&2)
        """