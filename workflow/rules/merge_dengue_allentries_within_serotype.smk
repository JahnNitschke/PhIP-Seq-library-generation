rule merge_dengue_allentries_within_serotype:
    input:
        lambda wc: sorted(
            glob(str(DENG_ALL_IN_DIR / wc.serotype / "*.fasta"))
            + glob(str(DENG_ALL_IN_DIR / wc.serotype / "*.fasta.gz"))
        )
    output:
        fasta = str(RES_DIR / "merged" / "dengue_allentries" / "within_serotype"  / "{serotype}.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "dengue_allentries" / "within_serotype"  / "{serotype}.out"),
        err = str(LOGS_DIR / "merged" / "dengue_allentries" / "within_serotype"  / "{serotype}.err")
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