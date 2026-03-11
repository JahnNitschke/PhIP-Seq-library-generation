rule merge_library_components:
    input:
        #note: Order matters! cdhit clustering and filtering will pick cluster representatives from order. curated must-have entries are therefore always first
        borrelia_epitopes   = str(RES_DIR / "merged" / "borrelia_epitopes" / "across_species" / "borrelia_all_species.fasta"),
        borrelia_allentries = str(RES_DIR / "cdhit" / "borrelia_allentries" / "across_species" / "borrelia_all_species.deredund.fasta"),
        tbev_strains = str(RES_DIR / "merged" / "tbev" / "across_strains"  / "all_vaccine_strains.fasta"),
        tbev_allentries = str(RES_DIR / "cdhit" / "tbev" / "all_entries"  / "tbev_allentries.deredund.fasta"),
        dengue_curated = str(RES_DIR / "merged" / "dengue_curated" / "across_serotype"  / "dengue_curated.fasta"),
        dengue_allentries = str(RES_DIR / "merged" / "dengue_allentries" / "across_serotype"  / "dengue_all_serotypes.fasta"),
        rf_borrelia_glpq = str(RES_DIR / "clean_headers" / "RF_Borrelia_GlpQ" / "uniprotkb_glpq_AND_organism_name_Borrel_2025_12_16.fasta"),
        bmiyamotoi = str(RES_DIR / "cdhit" / "bmiyamotoi" / "bmiyamotoi_allentries.deredund.fasta"),
        rhelvetica = str(RES_DIR / "cdhit" / "rhelvetica" / "rhelvetica_allentries.deredund.fasta"),
        treponema = str(RES_DIR / "clean_headers" / "Treponema_pallidum" / "Treponema_epitopes.fasta"),
        bac_pos_ctrls = str(RES_DIR / "clean_headers" / "Bacterial_positive_controls" / "Tetanus_Diphteria_Pertussis.fasta" ),
        measles = str(RES_DIR / "merged" / "measles" / "all_vaccine_strains.fasta")
    output:
        fasta = str(
            RES_DIR
            / "proteins_for_tiling"
            / "protein_for_tiling.fasta"
        )
    log:
        out = str(
            LOGS_DIR
            / "merged"
            / "proteins_for_tiling"
            / "proteins_for_tiling.out"
        ),
        err = str(
            LOGS_DIR
            / "merged"
            / "proteins_for_tiling"
            / "proteins_for_tiling.err"
        )
    shell:
        r"""
        set -euo pipefail
        mkdir -p "$(dirname {output.fasta})" "$(dirname {log.out})"

        # write merged fasta
        cat {input.borrelia_epitopes} \
            {input.borrelia_allentries} \
            {input.tbev_strains} \
            {input.tbev_allentries} \
            {input.dengue_curated} \
            {input.dengue_allentries} \
            {input.rf_borrelia_glpq} \
            {input.bmiyamotoi} \
            {input.rhelvetica} \
            {input.treponema} \
            {input.bac_pos_ctrls} \
            {input.measles} \
        > {output.fasta} \
        2> >(tee {log.err} >&2)

        # keep an explicit "ok" marker in log.out (optional)
        echo "merge_library_components: wrote {output.fasta}" | tee {log.out}
        """