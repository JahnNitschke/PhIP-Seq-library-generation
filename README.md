# PhIP-Seq library workflow
This repository contains the snakemake workflow that generates the PhipSeq library ordered on 26.02.2026 at Twist. Input fasta files queried and downloaded from uniprot are deposited at [Zenodo](https://doi.org/10.5281/zenodo.18960042).

The final library as a tsv is generated in `results/library_documentation/tiles_and_oligos.tsv`. The library is available [here](https://docs.google.com/spreadsheets/d/1GLpqFHJd2DnXGFXrPquEhNIF_Pw0-BQh4enEzBgnqmM/edit?gid=1833167934#gid=1833167934), together with the queries used to download fasta sequences from uniprot.

The workflow requires conda to manage environments listed under `workflow/envs`. Run the snakefile directly or via `run_smk.sbatch`

The workflow was built based on the workflow documented in [Anahtar et al., 2025](https://doi.org/10.1101/2025.08.15.670562). It uses most of the controls established in this study, including most positive controls of virus sequences and 100 randomly generated sequences. The latter are appended to the library as a last step. The latter sequences have additionally been manually adapted flanking regions, to accomodate the commercial T7 phage used in this project.

Overall, the basic steps of the design are the following:
Borreliosis causing Borrelia: 
    Download all entries per species (B. burgdorferi, B. afzellii, B. garinii, B. bavariensis, B. valaisiana), filter out redundancy within each species, then filter out redundancy across species
    Download all entries for selected 27 Borrelia epitopes per species (B. burgdorferi, B. afzellii, B. garinii, B. bavariensis, B. valaisiana), filter out redundancy within species
Relapsing fever causing Borrelia:
    Download all entries of the GlpQ protein
    Download all entries for B. miyamotoi, since it has a similar host tropism as the Borreliosis causing species, and might be of rising concern. Filter out redundancy within species.
Tick borne encephalitis virus (tbev)
    Download all entries from Uniprot, filter out redundancy
    Download four selected vaccine strains from uniprot and ncbi: K23, Neudoerfl, Hypr, Sofjin,
Dengue
    Download all TrEMBL entries separately for serotypes 1-4, then filter out redundancy per serotype
    Manually curates all swissprot polyprotein entries into single mature chain entries
Rickettsia helvetica
    Download all Uniprot entries, filter out redundancy
Various controls
    Epitopes from T. pallidum, Diphteria, Pertussis, Tetanus and measles vaccien strains (Edmonston-Schwarz, -Moraten and -Zagreb)
Merging all components, which is sensitive to order, since subsequent cdhit filtering steps choose representative sequences by first occurence. Therefore, more important library components come first. The same ordering logic applies to the merging and filtering steps applied to Borreliosis causing Borrelia, where species were ordered by importance.

The amino acid sequences are tiles with pepsyn, once throughout the entire ORF, and once only the C-terminal ends, since ORF tiling of a protein sequence stops, once there are not enough amino acids for the next tile (ie the last, C-terminal tile). Whether a tile comes from ORF or Cterminal tiling is documented in its header. Both tile sets are filtered to remove exact duplicates, then both tile sets are merged. Tiles which are too short are padded with GGSG linkers, which is documented in the entry header. Then all amino acid tiles are reverse translated to DNA with the E. coli codon usage table, and short flanking regions matching the T7 phage are added. Then, all EcoRI and XhoI sites within the inserts are recoded, since these restriction enzymes are required when cloning the inserts into the T7 phage vector. Finally, a tsv is produced as an output, that lists the oligo library along with the originating amino acid sequece, the header, and a numeric "twist_index", which is required for the ordering process at the company. The whole workflow however is not deterministic, meaning re-runs will produce slightly varying results. Making it fully deterministic may be done in the future (seeds for pepsyn are already set, plus all steps are computed on one core, however some non-deterministic component remains).