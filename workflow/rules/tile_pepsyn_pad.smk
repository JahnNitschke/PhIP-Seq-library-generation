rule tile_pepsyn_pad:
    input:
        fasta = str(RES_DIR / "merged" / "tiles" / "tiles.deredund.fasta")
    output:
        fasta = str(RES_DIR / "pepsyn/tiles_pad.fasta")
    log:
        out = str(LOGS_DIR / "pepsyn_pad/tiles.out"),
        err = str(LOGS_DIR / "pepsyn_pad/tiles.err")
    params:
        length  = config["tools"]["pepsyn"]["length"],
        overlap = config["tools"]["pepsyn"]["overlap"],
        pkgdir = str(PKG_DIR)
    threads: config["tools"]["pepsyn"]["threads"]
    resources:
        mem_mb_per_cpu = config["tools"]["pepsyn"]["mem_per_cpu"],
        runtime = config["tools"]["pepsyn"]["time_min"]
    conda:
        str(ENVS_DIR / "pepsyn.yml")
    shell:
        r"""
        export PYTHONHASHSEED=0

         # Install local wheels if pepsyn not already installed
        if ! python -c "import pepsyn" 2>/dev/null; then
            pip install {params.pkgdir}/pepsyn-0.4.1-py3-none-any.whl
        fi

        cat "{input.fasta}" \
          | pepsyn pad -l {params.length} --c-term - - \
          > "{output.fasta}" \
          2> >(tee "{log.err}" >&2)

        echo "pepsyn pad done: {input.fasta} -> {output.fasta}" | tee "{log.out}"  
        """