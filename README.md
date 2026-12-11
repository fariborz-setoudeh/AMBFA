# Automatic structural learning in contaminated-normal mixtures of matrix-variate bilinear factor analyzers

Fariborz Setoudehtazangi, Mehrdad Naderi and Elham Mirfarah

## R code and reproducibility materials (V32)

This repository distributes the R implementation, simulation and Japanese Vowels data, saved fitted models, and numerical records needed for the reported analyses in the paper and supplement. The fitting routines and archived results are preserved from V32. The seven top-level R entry points organize the original routines by analysis.

## Download

Download the five archives below. They are separate ordinary ZIP files, not different versions of the analysis.

| File | Contents |
| --- | --- |
| [AMBFA_R_Code.zip](AMBFA_R_Code.zip?raw=true) | All final-paper R entry points, supporting routines, detailed instructions and integrity manifest |
| [AMBFA_Inputs_1.zip](AMBFA_Inputs_1.zip?raw=true) | Required data and saved results, part 1 |
| [AMBFA_Inputs_2.zip](AMBFA_Inputs_2.zip?raw=true) | Required data and saved results, part 2 |
| [AMBFA_Inputs_3.zip](AMBFA_Inputs_3.zip?raw=true) | Required data and saved results, part 3 |
| [AMBFA_Inputs_4.zip](AMBFA_Inputs_4.zip?raw=true) | Required data and saved results, part 4 |

Extract all five archives into the **same new directory**, preserving their internal paths (e.g. `C:/AMBFA` on Windows). Do not extract each archive into its own separate folder. The extracted directory should directly contain `REPRODUCE_ALL.R`, `supporting_functions/`, `03_Data/`, `04_Results/` and `results/`. The detailed README in the code archive documents the individual workflows and fitting drivers.

## Reproduce the reported numerical results

Base R is sufficient for the archived workflows. The reference computations used R 4.5.0. In RStudio on Windows, run:

```r
options(ambfa.output = file.path(Sys.getenv("USERPROFILE"), "AMBFA_output"))
source(file.choose())
```

Select `REPRODUCE_ALL.R` in the extracted directory. The launcher locates the bundled inputs automatically. Use a short local output path to avoid Windows path-length limitations. On other platforms, set `ambfa.output` to a suitable writable directory, or use `Rscript REPRODUCE_ALL.R` from a short extracted path.

The full workflow reproduces tables and figures from archived fitted models, verifies the printed numerical cells, checks likelihoods, scores and structural selection records, and verifies the paired experiment in Supplement S5. A run on an author's Windows computer completed the full workflow and reported 354 verified printed cells across 14 tables. This is a saved-result reproduction and numerical verification, **not a fresh refit of every historical candidate**.

## Individual workflows

- `01_Estimation.R`: estimation and formula checks.
- `02_Structural_Selection.R`: structural selection and deletion diagnostics.
- `03_Simulation.R`: simulation checks.
- `04_Real_Data.R`: Japanese Vowels analysis.
- `05_Supplementary_Experiments.R`: Supplement S5 checks and optional fresh paired experiment.
- `06_Tables_and_Figures.R`: table and figure reproduction.
- `REPRODUCE_ALL.R`: combined full verification.

Original fitting drivers, including the historical experiments reported in the paper, are retained under `supporting_functions/original/`. Consult the detailed instructions included in the code archive for fresh fits, checkpoint requirements and limitations. The manifest describes the complete extracted package, excluding the manifest itself.

## Data attribution and software licensing

Japanese Vowels (Mineichi Kudo, Jun Toyama and Masaru Shimbo) is available under CC BY 4.0 from the UCI Machine Learning Repository: <https://doi.org/10.24432/C5NS47>. The original attribution and preprocessing information are retained with the data. A software license should be added after agreement among the authors. The dataset license does not apply automatically to the R code.
