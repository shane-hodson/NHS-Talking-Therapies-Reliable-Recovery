
# Variation in Reliable Recovery Across NHS Talking Therapies Providers in England, 2025–26

A reproducible, cross-sectional analysis of published NHS Talking Therapies provider-level outcomes in England during the 2025–26 financial year.

The project examines variation in reported reliable recovery, with supplementary analyses of provider volume, reliable improvement and six-week access to first treatment.

## Research question

**How does the reported reliable recovery rate vary across NHS Talking Therapies provider organisations in England during the 2025–26 financial year?**

The study describes the distribution of published organisational outcomes. It does not estimate individual treatment effects, assess causal relationships or rank providers by clinical effectiveness.

## Data source

The analysis uses NHS England's official annual statistical release:

**NHS Talking Therapies, for anxiety and depression: Annual reports, 2025–26**

- Reporting period: 1 April 2025 to 31 March 2026
- Publication date: 24 September 2026
- Geographic coverage: England
- Unit of analysis: NHS Talking Therapies provider organisation

[Access the official NHS England publication](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports/2025-26)

The source data consist of the annual main data file, data-quality summary and associated metadata workbook.

### Source files

Download the publication's **Data Files ZIP**, **Data Quality Summary CSV** and **Metadata XLSX** from the NHS England publication page.

Place the following files in `data/raw/`:

```text
data/raw/
├── psych-ther-ann-rep-csv-2025-26-main.csv
├── psych-ther-ann-rep-csv-2025-26-dq.csv
└── psych-ther-ann-2025-26-meta.xlsx
```

The master reproduction script verifies the SHA-256 checksums of all three source files before executing the analytical scripts.

| File | SHA-256 |
|---|---|
| Main CSV | `65caaf9125aa8a13f6554ee18a07e57d78578991da33842547d4a6afd44d9c1e` |
| Data-quality CSV | `4f243931dffe7ab29c46299aa673b2e5d3d4448b286897a8cc78987e7da80d7e` |
| Metadata XLSX | `e47ec59cef7f26d1a815d9fe908376f23e98c2fbef2777f6729f0c7eb5854a75` |

If NHS England subsequently revises the files, their checksums may differ. Reproduction of this analysis requires the versions identified above.

Original and processed datasets are excluded from Git version control. The source data must be obtained separately from NHS England.

## Study design and measures

The study uses a cross-sectional, observational design with one annual record per provider organisation.

Each provider contributes equally to the descriptive distributions. The analysis does not weight provider percentages by treatment volume.

### Primary outcome

**Reliable recovery:** The NHS-published provider-level `Percentage_ReliableRecovery`.

The numerator comprises finished treatment courses meeting both recovery and reliable-improvement criteria.

The denominator is:

Finished treatment courses − courses not at initial caseness.

The analysis uses NHS-published percentages rather than reconstructing them from disclosure-rounded counts.

### Secondary and exploratory measures

**Reliable improvement:** The NHS-published `Percentage_Improvement`, using all finished treatment courses as its denominator.

**Six-week treatment access:** The published percentage of referrals completing treatment whose first attended treatment appointment occurred within six weeks of referral.

**Provider volume:** The published number of finished treatment courses, used for descriptive visualisation and a prespecified sensitivity analysis.

Data-quality indicators IDQ31, IDQ32 and IDQ33 are retained for contextual assessment of reporting availability.

## Analytical approach

The primary analysis summarises reliable recovery using:

- Median and interquartile range
- 10th and 90th percentiles
- Minimum and maximum
- Empirical cumulative distribution function
- Comparison with the official England aggregate

A prespecified sensitivity analysis excludes providers at or below the nearest-rank 10th percentile of finished-course volume.

Secondary analyses describe reliable improvement and examine the provider-level association between six-week treatment access and reliable recovery using Spearman's rank correlation.

The study does not fit patient-level models, infer causality or rank provider clinical effectiveness.

The methodological decisions are documented in the locked [`ANALYSIS_PLAN.md`](ANALYSIS_PLAN.md).

## Main findings

The original NHS publication contained 140 provider-total records.

| Measure | Result |
|---|---|
| Providers with numeric reliable recovery rates | 138 |
| Median reliable recovery | 48% |
| Reliable recovery IQR | 44–50% |
| 10th–90th percentile range | 40.7–51.3% |
| Observed reliable recovery range | 11–87% |
| England reliable recovery aggregate | 47.3% |
| Median reliable improvement | 68% |
| England reliable improvement aggregate | 67.8% |

### Volume sensitivity analysis

The prespecified nearest-rank 10th-percentile threshold was 230 finished treatment courses.

Excluding providers at or below this threshold retained 124 providers.

The median reliable recovery rate remained 48%, with an IQR of 44–50%.

The observed minimum and maximum were unchanged.

### Data-quality assessment and targeted sensitivity

Approximate median completeness calculated from published, disclosure-rounded valid counts and measure-specific denominators was 100% for IDQ31 and 99.45% for IDQ32, among 138 providers with numeric ratios for each indicator.

Provider `8JJ53` had the lowest published reliable recovery rate (11%) and approximate completeness of 58.62% for IDQ31 and 48.28% for IDQ32. These figures warrant caution when interpreting the observed minimum, but the data do not establish how much missing paired-score recording contributed to that rate.

In the targeted sensitivity analysis excluding only `8JJ53`, 137 providers remained. Median recovery stayed at 48% and the IQR at 44–50%; the observed minimum increased to 23%. The interpolated 10th and 90th percentiles were 41.0% and 51.4%. The provider remains included in the primary analysis.


### Exploratory waiting-time association

Across 137 providers with both reliable recovery and six-week first-treatment access percentages among referrals completing treatment:

**Spearman's ρ = +0.400**

After applying the fixed volume threshold, 124 providers remained:

**Spearman's ρ = +0.370**

These associations are ecological and descriptive. They do not establish that faster access causes improved recovery.

A prespecified leave-one-out influence analysis recalculated the full-sample Spearman correlation after omitting each provider in turn. The 137 resulting correlations ranged from +0.387 to +0.420; every coefficient remained positive. This does not rule out ecological confounding or establish causality.

## Figures

Four figures were generated from the validated provider-level data.

| Figure | Description |
|---|---|
| 01 | Empirical cumulative distribution of reliable recovery |
| 02 | Reliable recovery by finished-course volume |
| 03 | Reliable recovery and reliable improvement distributions |
| 04 | Six-week first-treatment access among treatment completers and reliable recovery |

The figures are stored in [`figures/`](figures/).

The full research report is available as [HTML](report/provider_outcomes_report.html). To read it locally, download the HTML file and open it in a web browser. GitHub may display the HTML source rather than rendering it as a webpage.

## Reproducibility

The project was developed using R/RStudio and Quarto.

The validated R, Quarto and package versions are recorded in `session-info.txt`. This environment record is refreshed following the final successful reproduction.

### Project structure

```text
nhs-talking-therapies-provider-outcomes/
├── ANALYSIS_PLAN.md
├── README.md
├── .gitignore
├── .gitattributes
├── session-info.txt
├── nhs-talking-therapies-provider-outcomes.Rproj
├── data/
│   ├── raw/
│   └── processed/
├── scripts/
│   ├── 00_reproduce_all.R
│   ├── 01_import_validate.R
│   ├── 02_prepare_provider_data.R
│   ├── 03_integrate_quality_data.R
│   ├── 04_audit_quality_fields.R
│   ├── 05_primary_descriptives.R
│   ├── 06_primary_ecdf.R
│   ├── 07_volume_scatter.R
│   ├── 08_volume_sensitivity.R
│   ├── 09_improvement_descriptives.R
│   ├── 10_outcome_ecdf_comparison.R
│   ├── 11_waiting_recovery_association.R
│   ├── 12_waiting_recovery_scatter.R
│   └── 13_waiting_volume_sensitivity.R
├── figures/
│   ├── 01_reliable_recovery_ecdf.png
│   ├── 02_recovery_by_volume.png
│   ├── 03_outcome_distribution_comparison.png
│   └── 04_waiting_recovery_association.png
└── report/
    ├── provider_outcomes_report.qmd
    ├── fonts.scss
    └── provider_outcomes_report.html
```

### Reproduction procedure

**Software:** R, Quarto and the R packages `readr`, `ggplot2`, `knitr`, `rmarkdown` and `digest` are required. Install these before starting reproduction. Use a UTF-8 locale to handle the published source text and report consistently.

1. Download the three original NHS England source files and place them in `data/raw/`, preserving their filenames.
2. Open the RStudio project and install the required R packages. Quarto must also be installed.
3. Restart the R session to ensure a clean environment.
4. Run the following command from the project root:

```r
source("scripts/00_reproduce_all.R")
```

The master script verifies the project structure, input files and required software. It then rebuilds the processed dataset, runs the validated analysis scripts, regenerates all four figures and renders the HTML research report.

The report also checks the SHA-256 hashes of the original source files, analytical sample sizes and selected numerical results.

Successful reproduction ends with:

```text
FULL REPRODUCTION: PASS
```

The process does not download data, install packages, modify the locked analysis plan or perform Git operations. Generated outputs are overwritten during reproduction.

## Reporting and interpretation limitations

NHS England suppresses subnational counts below five and rounds all published subnational counts to the nearest five. Provider percentages are calculated using unrounded underlying data but published as whole percentages.

The observed rates therefore have limited numerical precision.

Furthermore, provider outcomes may be influenced by case mix, referral patterns, service configuration, treatment characteristics and reporting completeness. These factors cannot be adequately separated using the annual aggregate data analysed here.

The study is limited to one reporting year and cannot establish longitudinal trends.

Reliable recovery additionally depends on clinical caseness and reliable-change thresholds; it is not a comprehensive measure of treatment benefit or functional improvement. Published caseness-related counts are not always administratively interchangeable. The report explains these measurement and denominator limitations in detail.

**Provider-level differences should not be interpreted as risk-adjusted comparisons of clinical effectiveness.**

## Research outputs

The project produces a reproducible HTML research report, four statistical figures, documented analysis scripts and a locked analysis plan.

These outputs describe independent secondary analysis of publicly released aggregate data. They do not constitute peer-reviewed publication or independent validation by NHS England.

## Attribution

Data source: NHS England (2026), *NHS Talking Therapies, for anxiety and depression: Annual reports, 2025–26*.

[Official publication and resources](https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports/2025-26)

Contains information from NHS England, licenced under the current version of the Open Government Licence. [Open Government Licence v3.0](https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/).

This is an independent secondary analysis and is not endorsed by NHS England.
