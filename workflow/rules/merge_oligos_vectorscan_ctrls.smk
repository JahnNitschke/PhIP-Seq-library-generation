rule merge_oligos_vectorscan_ctrls:
    input:
        oligos  = str(RES_DIR / "oligos" / "Library_oligos.fasta"),
        vs_virus_ctrls = str(IN_DIR / "Anahtar_et_al_ctrls" / "positive_virus_ctrl" / "virus_ctrls_DNA_seqs_headers.fasta"),
        vs_random_ctrls = str(IN_DIR / "Anahtar_et_al_ctrls" / "random_ctrl" / "random_ctrls_DNA_seqs_with_header.fasta")
    output:
        fasta = str(RES_DIR / "oligos" / "Library_oligos_VS_ctrls.fasta")
    log:
        out = str(LOGS_DIR / "merged" / "oligos" / "oligos_merge_VS_ctrls.out"),
        err = str(LOGS_DIR / "merged" / "oligos" / "oligos_merge_VS_ctrls.err")
    shell:
        r"""
        set -euo pipefail

        # Merge into final oligo set (don't tee stdout; it would duplicate the fasta into logs)
        cat "{input.oligos}" "{input.vs_virus_ctrls}" "{input.vs_random_ctrls}" > "{output.fasta}" 2> >(tee "{log.err}" >&2)

        # Small stdout log
        echo "Merged oligos+VectorScan control oligos: {input.oligos} {input.vs_virus_ctrls} {input.vs_random_ctrls} -> {output.fasta}" | tee "{log.out}"
        """