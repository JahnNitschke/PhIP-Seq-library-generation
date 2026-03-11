rule merge_borrelia_allentries_within_species:
    input:
        lambda wc: sorted(
            glob(str(BORR_ALL_IN_DIR / wc.species / "*.fasta"))
            + glob(str(BORR_ALL_IN_DIR / wc.species / "*.fasta.gz"))
        )
    output:
        fasta = str(RES_DIR / "merged" / "borrelia_allentries" / "within_species"  / "{species}.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "borrelia_allentries" / "within_species"  / "{species}.out"),
        err = str(LOGS_DIR / "merged" / "borrelia_allentries" / "within_species"  / "{species}.err")
    shell:
        r"""
        (
          for f in {input}; do
            case "$f" in
              *.gz) zcat "$f" ;;
              *)    cat  "$f" ;;
            esac
          done
        ) > {output.fasta} \
        1> >(tee {log.out}) 2> >(tee {log.err} >&2)
        """