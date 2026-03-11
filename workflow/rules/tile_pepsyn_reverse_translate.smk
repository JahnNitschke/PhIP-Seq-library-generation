rule tile_pepsyn_reverse_translate:
    input:
        fasta = str(RES_DIR / "pepsyn/tiles_pad_caps.fasta")
    output:
        fasta = str(RES_DIR / "oligos" / "Library_oligos.fasta")
    log:
        out = str(LOGS_DIR / "pepsyn_reverse_translate" / "oligos.out"),
        err = str(LOGS_DIR / "pepsyn_reverse_translate" / "oligos.err")
    params:
        freqthresh = config["tools"]["pepsyn"]["codon_freq_threshold"],
        prefix     = config["tools"]["add_prefix_suffix"]["prefix"],
        suffix     = config["tools"]["add_prefix_suffix"]["suffix"],
        pkgdir     = str(PKG_DIR)
    conda:
        str(ENVS_DIR / "pepsyn.yml")
    shell:
        r"""
        set -euo pipefail
        export PYTHONHASHSEED=0
        mkdir -p "$(dirname {output.fasta})" "$(dirname {log.out})"

        # Install local wheel if pepsyn not already installed
        if ! python -c "import pepsyn" 2>/dev/null; then
            pip install "{params.pkgdir}/pepsyn-0.4.1-py3-none-any.whl"
        fi

        PREFIX="{params.prefix}"
        SUFFIX="{params.suffix}"
        PREFIXLEN="${{#PREFIX}}"
        SUFFIXLEN="${{#SUFFIX}}"

        cat "{input.fasta}" \
          | pepsyn revtrans --codon-freq-threshold "{params.freqthresh}" --amber-only - - \
          | pepsyn prefix -p "$PREFIX" - - \
          | pepsyn suffix -s "$SUFFIX" - - \
          | pepsyn recodesite \
              --site EcoRI --site XhoI \
              --clip-left "$PREFIXLEN" --clip-right "$SUFFIXLEN" \
              --codon-freq-threshold "{params.freqthresh}" --amber-only - - \
          > "{output.fasta}" \
          2> >(tee "{log.err}" >&2)

        echo "Oligos generated: {input.fasta} -> {output.fasta}" | tee "{log.out}"
        """
    