# PhIP-Seq library workflow
This repository contains the Snakemake workflow that generates the PhIP-Seq library ordered on **26.02.2026** at **Twist**.  
Input FASTA files queried and downloaded from UniProt are deposited at Zenodo:  
[https://doi.org/10.5281/zenodo.18960042](https://doi.org/10.5281/zenodo.18960042)

The final library (TSV) is generated at:

- `results/library_documentation/tiles_and_oligos.tsv`

The library is also available here (together with the UniProt queries used to download FASTA sequences):

- [Google Sheet](https://docs.google.com/spreadsheets/d/1GLpqFHJd2DnXGFXrPquEhNIF_Pw0-BQh4enEzBgnqmM/edit?gid=1833167934#gid=1833167934)

## Requirements / running

The workflow uses **conda** environments listed under `workflow/envs`.  
Run the workflow either directly with Snakemake or via the provided SLURM wrapper:

- `run_smk.sbatch`

## Background

This workflow was built based on the workflow documented in:

- Anahtar et al., 2025: [https://doi.org/10.1101/2025.08.15.670562](https://doi.org/10.1101/2025.08.15.670562)

It uses most controls established in that study, including:
- most positive control viral sequences
- **100 randomly generated sequences** (appended as a final step)

These random sequences were additionally manually adapted in their flanking regions to accommodate the commercial **T7 phage** used in this project.

Overall, the basic steps of the design are the following:

- **Borreliosis-causing *Borrelia***:
  - Download all entries per species (*B. burgdorferi, B. afzelii, B. garinii, B. bavariensis, B. valaisiana*), filter out redundancy within each species, then filter out redundancy across species.
  - Download all entries for selected 27 *Borrelia* epitopes per species (*B. burgdorferi, B. afzelii, B. garinii, B. bavariensis, B. valaisiana*), filter out redundancy within species.

- **Relapsing fever–causing *Borrelia***:
  - Download all entries of the **GlpQ** protein.
  - Download all entries for *B. miyamotoi* (similar host tropism as borreliosis-causing species; potentially rising concern). Filter out redundancy within species.

- **Tick-borne encephalitis virus (TBEV)**:
  - Download all entries from UniProt, filter out redundancy.
  - Download four selected vaccine strains from UniProt and NCBI: **K23, Neudoerfl, Hypr, Sofjin**.

- **Dengue**:
  - Download all TrEMBL entries separately for serotypes 1–4, then filter out redundancy per serotype.
  - Manually curate all Swiss-Prot polyprotein entries into single mature-chain entries.

- ***Rickettsia helvetica***:
  - Download all UniProt entries, filter out redundancy.

- **Various controls**:
  - Epitopes from *T. pallidum*, diphtheria, pertussis, tetanus, and measles vaccine strains (**Edmonston-Schwarz, Moraten, Zagreb**).

Finally, merge all components. This step is order-sensitive, because subsequent CD-HIT filtering chooses representative sequences by **first occurrence**. Therefore, more important library components come first. The same ordering logic applies to the merging/filtering steps for borreliosis-causing *Borrelia*, where species were ordered by importance.

The amino acid sequences are tiled with **pepsyn** in two ways:

- **ORF tiling:** tiles across the entire ORF.
- **C-terminal tiling:** tiles only from the C-terminus, since ORF tiling stops when there are not enough amino acids left for the final (C-terminal) tile.

Whether a tile comes from ORF or C-terminal tiling is documented in its header.

Processing steps:

1. Filter each tile set to remove exact duplicates.
2. Merge the two tile sets.
3. Pad tiles that are too short with **GGSG** linkers (documented in the entry header).
4. Reverse-translate all amino acid tiles to DNA using the **E. coli codon usage table**, and add short flanking regions matching the **T7 phage**.
5. Recode any **EcoRI** and **XhoI** sites within inserts (these restriction enzymes are required for cloning into the T7 phage vector).
6. Produce a **TSV** that lists:
   - the oligo library (DNA),
   - the originating amino acid sequence,
   - the header,
   - a numeric `twist_index` required for ordering.

**Note:** The workflow is currently **not fully deterministic**; reruns can produce slightly varying results. Making it fully deterministic may be done in the future (pepsyn seeds are set and all steps run on one core, but some non-deterministic component remains).