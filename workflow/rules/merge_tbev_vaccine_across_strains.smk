rule merge_tbev_vaccine_across_strains:
    input:
        fasta = lambda wc: sorted(
            glob(str(RES_DIR / "clean_headers" / "TBEV" / "entries_by_vaccinestrain" / "*.fasta"))
            + glob(str(RES_DIR / "clean_headers" / "TBEV" / "entries_by_vaccinestrain" / "*.fasta.gz"))
        )
    output:
        fasta = str(RES_DIR / "merged" / "tbev" / "across_strains"  / "all_vaccine_strains.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "tbev" / "across_strains"  / "all_vaccine_strains.out"),
        err = str(LOGS_DIR / "merged" / "tbev" / "across_strains"  / "all_vaccine_strains.err")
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