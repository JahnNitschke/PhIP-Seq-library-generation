rule tile_pepsyn_orf:
    input:
        fasta = str(RES_DIR / "proteins_for_tiling" / "protein_for_tiling.fasta")
    output:
        fasta = str(RES_DIR / "pepsyn/tiles_orf.fasta")
    log:
        out = str(LOGS_DIR / "pepsyn/tiles.out"),
        err = str(LOGS_DIR / "pepsyn/tiles.err")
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
          | pepsyn x2ggsg - - \
          | pepsyn tile -l {params.length} -p {params.overlap} - - \
          | pepsyn disambiguateaa - - \
          > "{output.fasta}" \
          1> >(tee "{log.out}") 2> >(tee "{log.err}" >&2)    
        """