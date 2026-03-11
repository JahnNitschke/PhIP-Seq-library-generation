rule merge_tiles_orf_cterm:
    input:
        # NOTE: order matters for downstream greedy clustering; keep ORF reps first (or swap if you prefer)
        orf   = str(RES_DIR / "cdhit" / "tiles" / "tiles_orf.deredund.fasta"),
        cterm = str(RES_DIR / "cdhit" / "tiles" / "tiles_cterm.deredund.fasta"),
    output:
        fasta = str(RES_DIR / "merged" / "tiles" / "tiles.deredund.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "tiles" / "orf_cterm_merge.out"),
        err = str(LOGS_DIR / "merged" / "tiles" / "orf_cterm_merge.err")
    shell:
        r"""
        set -euo pipefail
        mkdir -p "$(dirname {output.fasta})" "$(dirname {log.out})"

        # Merge into final tile set (do NOT tee stdout, it would duplicate the fasta into logs)
        cat {input.orf} {input.cterm} > {output.fasta} 2> >(tee {log.err} >&2)

        # Small human-readable stdout log
        echo "Merged ORF+CTERM tiles: {input.orf} {input.cterm} -> {output.fasta}" | tee {log.out}
        """
