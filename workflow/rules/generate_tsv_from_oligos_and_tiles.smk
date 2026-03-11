rule generate_tsv_from_oligos_and_tiles:
    input:
        dna_fasta = str(RES_DIR / "oligos" / "Library_oligos_VS_ctrls.fasta"),
        aa_fasta  = str(RES_DIR / "pepsyn" / "tiles_pad_caps.fasta")
    output:
        tsv = str(RES_DIR / "library_documentation" / "tiles_and_oligos.tsv")
    log:
        out = str(LOGS_DIR / "fasta_to_tsv" / "fuse.out"),
        err = str(LOGS_DIR / "fasta_to_tsv" / "fuse.err")
    shell:
        r"""
        set -euo pipefail
        mkdir -p "$(dirname {output.tsv})" "$(dirname {log.out})"

        awk -v OFS="\t" '
          function flush(rec_type,   key) {{
            if (hdr == "") return
            gsub(/\r/, "", hdr)
            gsub(/\r/, "", seq)
            key = hdr

            if (rec_type == "dna") {{
              if (!(key in dna)) {{ dna_order[ndna_order++] = key }}
              dna[key] = seq
              ndna++
            }} else if (rec_type == "aa") {{
              if (!(key in aa))  {{ aa_order[naa_order++] = key }}
              aa[key] = seq
              naa++
            }}

            hdr=""; seq=""
          }}

          BEGIN {{
            hdr=""; seq=""
            naa=0; ndna=0
            naa_order=0; ndna_order=0
          }}

          # two input files: first DNA, second AA
          FNR==1 && NR==1 {{ pass="dna" }}
          FNR==1 && NR!=1 {{ flush(pass); pass="aa" }}

          /^>/ {{
            flush(pass)
            hdr = substr($0, 2)
            gsub(/\r/, "", hdr)
            seq = ""
            next
          }}
          {{
            gsub(/[ \t\r]/, "", $0)
            seq = seq $0
          }}

          END {{
            flush(pass)

            print "twist_index", "header", "aa_sequence", "dna_sequence" > out

            # 1) emit in AA order first
            aa_only=0; dna_only=0; matched=0
            idx=0
            for (i=0; i<naa_order; i++) {{
              h = aa_order[i]
              a = aa[h]
              d = (h in dna ? dna[h] : "")
              if (d == "") aa_only++
              else matched++
              seen[h] = 1
              idx++
              print idx, h, a, d >> out
            }}

            # 2) append DNA-only in DNA order
            for (j=0; j<ndna_order; j++) {{
              h = dna_order[j]
              if (h in seen) continue
              dna_only++
              idx++
              print idx, h, "", dna[h] >> out
            }}

            print "AA records:\t" naa > "/dev/stderr"
            print "DNA records:\t" ndna > "/dev/stderr"
            print "Matched:\t" matched > "/dev/stderr"
            print "AA-only:\t" aa_only > "/dev/stderr"
            print "DNA-only:\t" dna_only > "/dev/stderr"
          }}
        ' out="{output.tsv}" "{input.dna_fasta}" "{input.aa_fasta}" 1> "{log.out}" 2> "{log.err}"
        """