rule tile_capitalize:
    input:
        fasta = str(RES_DIR / "pepsyn/tiles_pad.fasta")
    output:
        fasta = str(RES_DIR / "pepsyn/tiles_pad_caps.fasta")
    log:
        out = str(LOGS_DIR / "fasta_sanitize" / "tiles_capitalize.out"),
        err = str(LOGS_DIR / "fasta_sanitize" / "tiles_capitalize.err")
    shell:
        r"""
        set -euo pipefail
        awk 'BEGIN{{FS=" "}} {{if(!/>/){{print toupper($0)}} else {{print $1}}}}' \
          "{input.fasta}" > "{output.fasta}" \
          2> >(tee "{log.err}" >&2)

        echo "FASTA sanitized (uppercase seq + truncate headers at first space): {input.fasta} -> {output.fasta}" \
          | tee "{log.out}"
        """