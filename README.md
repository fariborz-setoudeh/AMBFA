# AMBFA — V33 reproducibility update

This update preserves the original V33 replication package byte for byte at the file level while reusing unchanged files in the V32 repository. The V33 delta archives are ordinary ZIP files; the file map identifies each original V33 path and its source archive, and records the size and MD5 checksum. The map is necessary because some older code paths were reorganized for V32 distribution.

## Download and reconstruct

1. Download the five existing archives from the [repository root](../): `AMBFA_R_Code.zip`, `AMBFA_Inputs_1.zip`, `AMBFA_Inputs_2.zip`, `AMBFA_Inputs_3.zip`, and `AMBFA_Inputs_4.zip`.
2. Download all `V33_Delta_*.zip` files, `V33_file_map.csv`, and `REBUILD_V33.R` from this folder. Put all downloaded files in one directory, without extracting the ZIPs individually.
3. In RStudio, run `source(file.choose())` and select `REBUILD_V33.R`. It reconstructs the original replication tree in a new `AMBFA_V33_Rebuilt` folder in your home directory and checks every file against the map. Do not mix the V32 and V33 working trees.
4. From the reconstructed directory, run `Rscript VERIFY_V33.R verified_v33` in a terminal. See its original README for the separate fresh-fit commands.

## Scope of verification

The archived V33 verification completed successfully in R on an author's Windows computer. This covered the historical analyses, paired experiment, 64-dataset factorial benchmark, writer-independent digit predictions and table generator. Fresh CN and Gaussian handwritten-digit optimizations also reproduced the manuscript values at their printed precision. A fresh timing and score benchmark under R 4.5.1 confirmed near-machine-precision agreement of the two score implementations at the tested parameters and a speed advantage for the largest matrices. One of the eight fixed-structure optimizer runs was ineligible under the original threshold; eligibility reversed between implementations for that configuration relative to the reference experiment. The historical and factorial replays are not fresh cold refits of all candidates. Timing results depend on hardware and numerical libraries.

The original data, code, licensing and attribution records are retained unchanged in the reconstructed V33 tree. Software licensing and public release require author agreement. The V32 files remain available for reproducing the earlier version.
