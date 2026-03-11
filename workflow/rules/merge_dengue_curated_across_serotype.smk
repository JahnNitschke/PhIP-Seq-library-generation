rule merge_dengue_curated_across_serotype:
    input:
        lambda wc: sorted(
            glob(str(DENG_CURATED_IN_DIR / "*.fasta"))
            + glob(str(DENG_CURATED_IN_DIR / "*.fasta.gz"))
        )
    output:
        fasta = str(RES_DIR / "merged" / "dengue_curated" / "across_serotype"  / "dengue_curated.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "dengue_curated" / "across_serotype"  / "dengue_curated.out"),
        err = str(LOGS_DIR / "merged" / "dengue_curated" / "across_serotype"  / "dengue_curated.err")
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