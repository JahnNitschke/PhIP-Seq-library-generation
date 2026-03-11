rule add_prefix_suffix:
    input:
        fasta = str(RES_DIR / "pepsyn/all_deredund_56aa_tiles.fasta")
    output:
        fasta = str(RES_DIR / "pepsyn/all_deredund_56aa_tiles_flanked.fasta")
    params:
        prefix = config["tools"]["add_prefix_suffix"]["prefix"],
        suffix = config["tools"]["add_prefix_suffix"]["suffix"]
    run:
        prefix = params.prefix
        suffix = params.suffix

        with open(input.fasta) as fin, open(output.fasta, "w") as fout:
            for line in fin:
                if line.startswith(">"):
                    fout.write(line)
                else:
                    seq = line.strip()
                    fout.write(prefix + seq + suffix + "\n")