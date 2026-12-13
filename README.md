# Structural learning in matrix mixtures

## Download the replication archive

Download [`AMBFA_Replication.zip`](AMBFA_Replication.zip), extract it to a new directory, and run the commands below from that extracted directory (the directory containing `verify.R`). The ZIP contains the R scripts, data, fitted parameters, reference tables and its own README. Do not mix this archive with previous versions.

Replication materials for *Automatic Structural Learning in Contaminated-Normal Mixtures of Matrix-Variate Bilinear Factor Analyzers*. Run the commands from the directory containing this file. No network connection, package installation or external data download is needed once R and the archive are available. The tested environment is 64-bit Linux with R 4.5.0 and single-threaded BLAS. The code uses R's standard distribution.

## Verify the manuscript calculations

Use a fresh output directory for each run. These examples use a POSIX shell. On other platforms set the thread variables before starting R.

```sh
export OPENBLAS_NUM_THREADS=1 OMP_NUM_THREADS=1 MKL_NUM_THREADS=1
Rscript --vanilla verify.R quick output/quick
Rscript --vanilla verify.R full output/full
```

The quick check verifies the input checksums, fits a small example and checks component support, covariance reconstruction, the singleton bound, the support ceiling, conditional moments, analytic derivatives, AECM, the search bound, both digit fits and five support trials. The full command also rebuilds the simulations and applications from stored fits, recomputes 25 reference summaries, checks 4,269 cells, verifies the principal selection counts and writes five PDF figures. On success it prints `Full replay completed from stored parameter vectors.` The output directory contains `session.txt`, `tables/` and, for the full check, `figures/`. A failed assertion causes a nonzero exit. The numerical tolerance for reference tables is an absolute 1e-7 plus a relative 1e-8.

The replay regenerates the data, recomputes likelihoods, projected scores, eligibility, allocations and test predictions from parameter vectors, and verifies stored selections against the eligible candidates. It uses a separate dense evaluator in `R/full_vector.R`. Some repeat optimizations retain only their returned solution. The replay uses saved timing observations. It does not rerun every optimization, measure fresh timings or typeset LaTeX. The article rounds the CSV values for display.

## Fit new data

Use a list of complete, equally sized numeric matrices. The row and column dimensions must each be at least five and at least twice the corresponding maximum rank plus one. Choose a scale appropriate to the parameter bounds in Section 3. Estimate any preprocessing on training data alone and apply it unchanged to new matrices.

```r
source("R/fit.R")
set.seed(918L)
Y <- lapply(1:100, function(i) matrix(rnorm(25) + if (i %% 2) 1.3 else -1.3, 5, 5))
m <- fit_ambfa(Y[1:90], Gmax=2, qmax=1, rmax=1, rule="support")
m$candidates
m$support
if (m$index > 0) {
  prediction <- predict_ambfa(m, Y[91:100])
  print(prediction$cluster)
  print(mean(prediction$log_density))
}
```

The four-start search uses CN by default. Other families are `Gaussian` and `T5`. The default `rule="BIC"` returns the end of the ordinary deletion path. Alternatives `support`, `mass2`, `mass5`, `mass10` and `deleted` rerank eligible visited candidates. The deliberate extra start belongs to the stress experiment only. A zero index indicates no admissible fit. Inspect `path_status` for unresolved neighbors. In the support table, `mass` sums posterior memberships, `case` identifies the most favorable training observation and `margin` is the sum of log density differences after omitting it. One component passes by convention. CN atypicality is the posterior probability of covariance inflation averaged over components.

## Repeat the optimization

Start small. These commands exercise an independent fresh search and assess the first support sample.

```sh
Rscript --vanilla refit.R refits support 1
Rscript --vanilla study/assess.R refits/validation output/first 1
Rscript --vanilla refit.R refits digits
Rscript --vanilla R/speech_fit.R output/continuation -1
```

The last command extends the four stored Japanese Vowels endpoints under the stated continuation budget. Its CSV reports the objective difference from the saved continuation when both fits are eligible.

```sh
Rscript --vanilla refit.R refits matched 1
Rscript --vanilla refit.R refits factorial
Rscript --vanilla refit.R refits all
```

The syntax is `refit.R DIRECTORY [MODULE [CASE]]`. An all-module run is a long serial computation. Allow substantial time and disk space for checkpoints. Repeat the same command after interruption. The program checks the R version, BLAS, input data, code and conditional speech reference before reusing a directory. Never run two writers against the same directory. To recompute a module's summary after individual cases, invoke the module without a case number. Use a new directory after changing the implementation.

| Module | Cases | What is fitted |
|---|---:|---|
| matched | 1–120 | Two families, four fixed covariance designs. Cases 1–16 form the pilot. |
| comparative | 1–30 | CN, Gaussian and scalar t with five degrees of freedom |
| factorial | 1–64 | Order ceilings two and three, complete grid, matched prefix and concentrated additions |
| rare | 1–36 | Pilot comparing minimum effective memberships |
| paired | 1–36 | Six feasibility pairs and thirty further comparisons of deletion directions |
| digits | 1 | Automatic selection for digits 3 and 8 |
| support | 1–300 | Five designs, two candidate pools, six ranking rules |
| speech | 1–116 | 96 training-fold starts, four full-data refits, 16 deletion starts |
| timing | all | New dense and modewise evaluation timings and four optimizer pairs |

Simulation seeds and case identifiers are defined in `R/tasks.R`, `R/designs.R` and `study/design.R`. The support study uses seed 73500000 plus the case number. See `study/plan.md` for planned and exploratory comparisons. Each path is optimized without test labels or test data. Search failures count as misses for order and rank recovery. Predictive comparisons use available pairs. The label `exact` means equality of the unordered rank pairs, including multiplicity. It says nothing about overlap with a particular population.

The fresh driver uses a common batched score. Changing BLAS, operating system, R version or summation order can change local solutions, especially near the projected-score threshold. Reports of numerical sensitivity in the supplement use the original and repeated fits in `results/`. A new run produces one set of results and preserves these references. Exact agreement of a fresh optimization with every historical endpoint is not assumed.

### Conditional speech experiment

The analysis begins with the two rank profiles in Section S2. They were fixed after exploratory work. It does not repeat the preceding exploratory order and rank screen. The official test set had been inspected. The three validation folds use seed 202612031 and fold-local scaling. The full refits use the penalties reported in the article. The four short continuations and the matched omission experiment start from the original full-training endpoints in `results/vowels.rds`. The masks are reconstructed and checked against the saved masks. This preserves the comparison when a new full-data fit changes the winning start. The supplementary permutation calculation uses reconstruction seed 3400721.

## Results and sources

| Article or supplement | Tables under the output directory |
|---|---|
| Tables 1–3 and Figure 1 | `fixed`, `alternative`, `prediction`, `optimization`, `matched`, `comparative` |
| Figure 2 and Sections S7–S8 | `enumeration`, `strata`, `factorial_challenge`, `factorial_summary`, `rare_summary` |
| Table 4 and Figure 3 | `study/recovery`, `study/decisions`, `study/candidates`, `rare_overlap` |
| Tables 5–6, Figure 4 and Figure S1 | `speech_*`, `dependence` |
| Sections S1, S4–S7 | `aecm_*`, `directions`, `initializers`, `detection`, `digits`, `computing`, `kernel_fits` |

The compact RDS files are read with `readRDS()`. Inputs and reference outputs are protected against inadvertent changes by `checksums.csv`. The simulation matrices are regenerated from seeds. All scientific plots are drawn in R from recomputed quantities. Numerical results are available under `results/tables/` without running the code.

The UCI datasets are distributed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The source data are included unchanged. The transformations below are performed in R.

- Mineichi Kudo, Jun Toyama and Masaru Shimbo (1999). [Japanese Vowels](https://doi.org/10.24432/C5NS47). UCI Machine Learning Repository. `data/vowels.zip` contains the official split. Linear interpolation onto seven equally spaced normalized times gives 12 by 7 matrices. Each coefficient is centered and scaled using the training portion of the split.
- E. Alpaydin and C. Kaynak (1998). [Optical Recognition of Handwritten Digits](https://doi.org/10.24432/C50P49). UCI Machine Learning Repository. `data/optdigits.tra` and `data/optdigits.tes` are the original files. We select digits 3 and 8, take a simple random sample of 240 training images with seed 833001, retain the central 6 by 6 block, divide by eight and evaluate all 357 qualifying test images.
