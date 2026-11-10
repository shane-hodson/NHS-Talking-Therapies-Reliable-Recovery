# Analysis Plan v1.1

**Project:** Flagship Research Project 2  
**Working title:** Variation in Reliable Recovery Across NHS Talking Therapies Providers in England, 2025–26  
**Plan version:** 1.1  
**Date:** 8 November 2026  
**Status:** Approved and locked (10 November 2026). 
**Study design:** Observational, cross-sectional secondary analysis of published aggregate administrative statistics  
**Study period:** 1 April 2025–31 March 2026  
**Target completion:** Summer 2027

---

## 1. Research rationale

NHS Talking Therapies provides psychological treatments for anxiety and depression in England. NHS England publishes routine statistics describing treatment activity, waiting times and clinical outcomes, including recovery, reliable improvement and reliable recovery.

These statistics offer an opportunity to investigate variation in reported psychological therapy outcomes across provider organisations.

Reliable recovery is particularly relevant because it combines movement below clinical caseness thresholds with symptom improvement meeting the relevant reliable-change criteria. It therefore provides a more stringent operational outcome than recovery alone.

However, reported treatment outcomes are influenced by the populations receiving and completing treatment, the completeness of clinical assessments, service characteristics and administrative reporting practices.

Consequently, variation in published provider outcomes cannot automatically be interpreted as variation in treatment quality or effectiveness.

This study will characterise between-provider variation in reliable recovery during 2025–26, examine the relationship between different published outcome definitions, and explore whether six-week waiting-time performance is associated with reported reliable recovery.

The study is descriptive and observational. It does not aim to identify the causal effects of waiting times or compare providers' underlying therapeutic effectiveness.

## 2. Research question and objectives

### 2.1 Primary research question

How does the reported reliable recovery rate vary across NHS Talking Therapies provider organisations in England during the 2025–26 financial year?

### 2.2 Primary objective

Characterise the distribution and magnitude of variation in published reliable recovery percentages across eligible provider organisations.

### 2.3 Secondary objectives

**Objective 1 — Outcome comparison**

Describe and compare the provider-level distributions of reliable recovery and reliable improvement.

The measures will be analysed according to their distinct published denominators. Differences between the two percentages will not be interpreted as a direct estimate of an individual patient's probability of improving without recovering.

**Objective 2 — Waiting-time association**

Explore the provider-level association between the published percentage of completed-treatment referrals beginning treatment within six weeks and the published reliable recovery percentage.

This objective is exploratory. It does not test whether shorter waiting times cause greater recovery.

### 2.4 Scope

The study will use one financial year and one primary outcome.

Historical comparisons, patient-level analyses, therapy-based experimental outcomes, provider performance rankings and extensive case-mix-adjusted modelling are excluded.

## 3. Data sources and provenance

### 3.1 Official publication

**Publisher:** NHS England  
**Publication:** NHS Talking Therapies, for anxiety and depression, Annual reports, 2025–26  
**Publication date:** 24 September 2026  
**Reporting period:** 1 April 2025–31 March 2026

Official publication:

https://digital.nhs.uk/data-and-information/publications/statistical/nhs-talking-therapies-for-anxiety-and-depression-annual-reports/2025-26

### 3.2 Source files

The core study will use:

| File | Purpose |
|---|---|
| `psych-ther-ann-rep-csv-2025-26-main.csv` | Provider-level outcome, activity and waiting-time measures |
| `psych-ther-ann-rep-csv-2025-26-dq.csv` | Provider-level data-quality information |
| `psych-ther-ann-2025-26-meta.xlsx` | Technical measure definitions, construction rules and reporting notes |

The main CSV contains 81,662 rows and 50 columns. Its provider-level reporting structure has been verified.

The data-quality CSV contains 5,460 records covering 39 measures for each of 140 provider codes.

The metadata workbook contains six worksheets, including the measure and variable definitions for the main annual dataset.

Other supplementary annual CSVs will not be incorporated unless an essential methodological problem requires reconsideration and the design change is approved.

### 3.3 Source-version record

The three source files were available for the study on 8 November 2026. Their original download date from NHS England was not recorded.

The available source package contains the individual source files rather than the original NHS ZIP archive; the ZIP manifest and archive-level integrity have not been independently verified.

The approved implementation workflow will preserve the received source files, record their checksums and document any later replacements or official corrections.

Recorded SHA-256 checksums for the source files are:

| File | SHA-256 |
|---|---|
| Main CSV | `65caaf9125aa8a13f6554ee18a07e57d78578991da33842547d4a6afd44d9c1e` |
| Data-quality CSV | `4f243931dffe7ab29c46299aa673b2e5d3d4448b286897a8cc78987e7da80d7e` |
| Metadata XLSX | `e47ec59cef7f26d1a815d9fe908376f23e98c2fbef2777f6729f0c7eb5854a75` |

These recorded checksums will be independently confirmed against the preserved source files during repository setup.

The publication webpage originally stated that SubICB data were not yet available. However, the 2025–26 main CSV contains 115 distinct SubICB codes, including an `UNKNOWN` code.

This discrepancy will be documented as a source-version consideration. No assumption will be made about when the additional records became available. SubICB records are excluded from the approved provider-level analysis.

## 4. Study design and analytical unit

### 4.1 Design

Observational, cross-sectional analysis of published NHS Talking Therapies annual provider-level statistics.

### 4.2 Analytical unit

The analytical unit is the **provider organisation**, identified by `OrgCode`.

Each eligible provider contributes one annual observation.

A provider organisation may operate more than one clinical service or team. Consequently, the analysis will not interpret provider-level observations as individual clinics, therapists or patients.

### 4.3 Reporting population

The primary outcome is based on referrals finishing a course of treatment during the financial year.

According to the annual metadata, a finished course of treatment requires a referral end date within the reporting period and at least two attended treatment appointments, excluding follow-up appointments.

Referrals received, referrals entering treatment and referrals completing treatment during the financial year are not necessarily the same cohort.

The study will not calculate completion proportions by dividing annual treatment completions by annual referrals received.

## 5. Provider selection and eligibility

### 5.1 Provider-level source records

Provider totals will be identified using these exact CSV fields and values:

| Field | Required value |
|---|---|
| `OrgType` | `Provider` |
| `VariableType` | `Total` |
| `VariableA` | `NULL` |
| `VariableB` | `NULL` |

`OrgCode` will identify organisations, while `OrgName` will be retained for provenance and quality assurance.

### 5.2 Inclusion criteria

A provider will be included in the primary analysis if:

1. It has a unique provider-level `Total` record.
2. Its `Percentage_ReliableRecovery` value is numeric and reportable.
3. The record belongs to the official 2025–26 annual publication.

A provider will not be excluded solely because one of the secondary indicators or supporting denominator components is suppressed.

### 5.3 Confirmed analytical samples

| Population | Provider observations |
|---|---:|
| All provider total records | 140 |
| Primary reliable recovery sample | 138 |
| Reliable recovery and improvement comparison | 138 |
| Reliable recovery and six-week waiting-time sample | 137 |
| All three proposed percentages available | 137 |

These counts were established through structural inspection of the source files before substantive outcome modelling.

The primary sample will not be unnecessarily restricted to providers with complete waiting-time or data-quality variables.

### 5.4 Exclusion documentation

All excluded records will be documented by organisational code and reason.

Suppressed outcomes, invalid identifiers, duplicated records and genuinely unavailable measurements will be distinguished.

No provider will be excluded because its observed reliable recovery percentage is unusually high or low.

## 6. Variable definitions and operationalisation

### 6.1 Primary outcome: reliable recovery

**CSV variable:** `Percentage_ReliableRecovery`

**Supporting numerator:** `Count_ReliableRecovery`

**Published denominator construction:**

`Count_FinishedCourseTreatment - Count_NotAtCaseness`

The published reliable recovery percentage is calculated as:

\[
100 \times \frac{\text{Count\_ReliableRecovery}}{\text{Count\_FinishedCourseTreatment}-\text{Count\_NotAtCaseness}}
\]

Reliable recovery requires recovery and reliable improvement according to the published NHS outcome construction.

The reported percentage, rather than a percentage reconstructed from rounded counts, will be used as the primary outcome.

### 6.2 Secondary outcome: reliable improvement

**CSV variables:**

- `Count_Improvement`
- `Percentage_Improvement`

The annual metadata explicitly confirms that these fields represent **reliable improvement**.

The numerator is constructed from referrals satisfying `ReliableImprovement_Flag = True`.

The percentage uses the following denominator:

`Count_FinishedCourseTreatment`

Thus:

\[
100 \times \frac{\text{Count\_Improvement}}{\text{Count\_FinishedCourseTreatment}}
\]

Reliable improvement is not equivalent to recovery, and the two percentages do not have identical denominators.

The study will retain the exact field names while describing the measures by their clinically meaningful names in figures and scientific writing.

### 6.3 Six-week waiting-time performance

The six-week waiting-time indicator is contained in a separate category row within the main CSV.

The required selection is:

| Field | Value |
|---|---|
| `OrgType` | `Provider` |
| `VariableType` | `Waiting Time` |
| `VariableA` | `First treatment` |
| `VariableB` | `<6 weeks` |

**Published percentage field:** `Percentage_Variable_withFCT`

**Corresponding category count:** `Count_FinishedCourseTreatment`

For this specific waiting-time row, the count represents completed-treatment referrals belonging to the under-six-week waiting-time category.

The percentage denominator is the provider's total number of referrals completing a course of treatment.

The waiting period is measured between the referral request received date and first therapeutic appointment.

This measure will be described as six-week waiting-time performance among treatment completers, rather than access among all people referred to the service.

### 6.4 Provider size

**CSV field:** `Count_FinishedCourseTreatment` from the provider `Total` row.

This measure will describe the reported volume of completed-treatment referrals.

It is not identical to the reliable recovery denominator.

Provider size will be used to contextualise the distribution of outcomes and evaluate sensitivity to smaller organisations.

Published provider counts will be treated as disclosure-rounded values, not exact counts.

### 6.5 Caseness denominator discrepancy

The metadata defines:

- `Count_AtCaseness`: completed-treatment referrals with `Caseness_Flag = True`.
- `Count_NotAtCaseness`: completed-treatment referrals with `NotCaseness_Flag = True`.

However, the published reliable recovery denominator is defined by subtracting `Count_NotAtCaseness` from `Count_FinishedCourseTreatment`.

These are not algebraically interchangeable.

In the provider-level source data, 56 of the 130 provider total records with all three required counts numeric have a discrepancy between:

`Count_FinishedCourseTreatment - Count_NotAtCaseness`

and:

`Count_AtCaseness`

At national level, the corresponding counts are:

- `Count_FinishedCourseTreatment`: 674,683.
- `Count_NotAtCaseness`: 30,545.
- `Count_AtCaseness`: 642,940.

The published denominator construction produces 644,138, rather than 642,940.

This discrepancy may reflect differences between the underlying classification flags, incomplete classification and rounding at subnational level. The current aggregate files do not establish the exact contribution of each explanation.

**Decision:** The study will follow the official denominator construction. It will not substitute `Count_AtCaseness` or claim that the two quantities are necessarily equivalent.

For provider-level analysis, the published percentages remain authoritative.

## 7. Missingness, suppression and disclosure control

### 7.1 Published disclosure rules

The metadata specifies that:

- Subnational counts below five referrals are suppressed using `*`.
- Subnational counts are rounded to the nearest five.
- Subnational percentages are rounded to whole percentage points.
- National percentages are reported to one decimal place.
- `NULL` indicates a value that was not calculated or was not logically applicable to the particular combination of measures and reporting variables.

These distinctions will be preserved during data preparation.

### 7.2 Missing-data handling

Suppressed or unavailable percentages will not be converted to zero.

The study will not impute reliable recovery or waiting-time percentages.

Each analysis will use its specified available-case population, with the number of observations reported.

Missingness will be described at the provider level, including whether suppressed secondary indicators reduce the available sample.

### 7.3 Rounded counts and denominators

No formal binomial likelihood, standard error or confidence interval will be calculated by treating rounded provider counts as exact observations.

Percentages reconstructed from rounded counts may differ from the official percentages.

Where supporting counts are used for descriptive checks, their rounding limitations will be stated.

Any approximate denominator constructed from published counts will be labelled as approximate and will not replace the published outcome rate.

### 7.4 Data-quality indicators

The data-quality CSV provides 39 measures for each provider.

Initial quality assessment will prioritise:

- `IDQ31`: Assessment of Initial Caseness.
- `IDQ32`: Paired Score Completeness.
- `IDQ33`: ADSM Completeness.

These indicators will be inspected to assess the quality and completeness of relevant clinical reporting.

Their numerator and denominator populations must be read according to their own definitions; they will not be assumed to match the reliable recovery denominator.

No automatic provider-exclusion threshold based on these indicators is proposed.

### 7.5 Known reporting concerns

The 2025–26 NHS England publication identifies concerns affecting presenting-complaint reporting for six providers and gender reporting for one provider.

These notices will be documented.

They will not automatically trigger exclusion from the primary analysis because they do not, by themselves, establish errors in the overall reliable recovery outcome.

Any subsequent official correction materially affecting the included outcomes will require reassessment of the source data and a documented decision.

## 8. Primary descriptive analysis

### 8.1 Primary estimand

The primary estimand is the observed distribution of published 2025–26 reliable recovery percentages across provider organisations with reportable values.

This is a descriptive property of the included provider organisations and reporting period.

It is not an estimate of a causal provider effect or the average individual treatment benefit.

### 8.2 Descriptive statistics

The primary analysis will report:

1. Number of included provider organisations.
2. Median reliable recovery percentage.
3. Interquartile range.
4. Tenth and ninetieth percentiles.
5. Observed minimum and maximum, interpreted cautiously.
6. The NHS England national published reliable recovery percentage as a contextual benchmark.

The median and interquartile range will be emphasised because they characterise the distribution without assuming normality.

The full range will be reported but will not be treated as a definitive indicator of differences in provider performance.

No null-hypothesis significance test is required to answer the primary descriptive question.

### 8.3 Provider-size handling

The principal analysis will give each eligible provider one observation.

This corresponds to the research question concerning variation **across organisations**, rather than estimating a patient-weighted outcome rate.

The unweighted provider median will not be described as the national patient-level reliable recovery rate.

NHS England's directly published national percentage will be used as a separate contextual statistic.

Provider volume will be examined using `Count_FinishedCourseTreatment`, explicitly identified as a rounded volume measure rather than the exact recovery-eligible denominator.

Smaller organisations will not be excluded from the primary sample merely because of their size.

### 8.4 Scientific visualisation

The primary planned figures are:

**Figure 1 — Distribution of provider reliable recovery percentages**

An empirical cumulative distribution or comparable distributional visualisation showing the spread of reported reliable recovery rates.

The national published percentage may be included as a clearly labelled contextual reference.

**Figure 2 — Reliable recovery and provider volume**

A scatterplot of published reliable recovery percentage against reported completed-treatment referral volume.

A logarithmic volume axis may be used if necessary for readable presentation.

This figure will illustrate how the observed spread relates to provider size without assuming that smaller providers deliver inferior treatment.

Visualisations will not imply risk-adjusted rankings or statistically significant provider differences.

## 9. Secondary objective 1: outcome comparison

### 9.1 Analytical sample

The comparison will include provider organisations with numeric values for both:

- `Percentage_ReliableRecovery`.
- `Percentage_Improvement`.

The directly verified sample contains 138 provider organisations.

### 9.2 Analysis

The study will report the median, interquartile range and relevant distributional summaries for each outcome.

A comparative distribution plot will show both measures on the same percentage scale, with explicit acknowledgement of their different denominators.

A provider-level scatterplot may be included if it helps explain how the measures relate across organisations.

The interpretation will emphasise the conceptual differences between reliable improvement and reliable recovery.

### 9.3 Interpretation restrictions

Reliable improvement applies to the full completed-treatment cohort, whereas reliable recovery uses the published recovery-eligible denominator.

Therefore, the percentages cannot be treated as two interchangeable outcomes measured over an identical eligible population.

No inferential paired test comparing their provider-level means or medians is proposed.

The objective is descriptive comparison, not a hypothesis that one measure should exceed the other by a particular amount.

## 10. Secondary objective 2: waiting-time association

### 10.1 Analytical sample

Providers with numeric values for both:

- `Percentage_ReliableRecovery`.
- The selected six-week `Percentage_Variable_withFCT`.

The directly verified sample contains 137 provider organisations.

### 10.2 Exploratory descriptive assessment

The initial analysis will use a scatterplot to examine the association between the two published percentages.

**Spearman's rank correlation remains the planned descriptive numerical summary.**

Spearman's correlation is appropriate for summarising a monotonic provider-level association without requiring a linear relationship and is less sensitive to extreme observations than Pearson's correlation.

Ties resulting from rounded percentages will be acknowledged.

The correlation coefficient, its direction, magnitude and analytical sample size will be reported.

The correlation will be treated as descriptive and exploratory. Statistical significance will not be the primary criterion for interpreting the relationship.

### 10.3 Conditional regression

A simple provider-level linear regression may be undertaken only if the observed relationship and relevant diagnostics support a reasonably interpretable linear model.

The proposed model is:

\[
RR_i=\beta_0+\beta_1W_i+\varepsilon_i
\]

where:

- \(RR_i\) is the published reliable recovery percentage for provider \(i\).
- \(W_i\) is the published six-week waiting-time percentage for provider \(i\).
- \(\beta_1\) is the provider-level association between the two percentages.

For interpretation, the slope may be expressed as the estimated percentage-point difference in reliable recovery associated with a ten-percentage-point difference in six-week waiting-time performance.

No additional explanatory variables will be introduced into the primary exploratory model.

**Regression retention decision rules**

The decision to retain the linear regression for substantive interpretation will be based on the following considerations:

1. **Functional form:** The observed association must be reasonably representable by a linear relationship over the observed range of waiting-time percentages. Substantial curvature or other systematic departures from linearity will weigh against retention.
2. **Residual behaviour:** Residual patterns must be examined for systematic structure, pronounced heteroskedasticity and departures that materially undermine interpretation.
3. **Influential observations:** The fitted relationship must not be rendered substantively misleading by a small number of influential providers.
4. **Outcome and predictor bounds:** The bounded and disclosure-rounded percentages must not make the linear approximation materially inappropriate over the observed range.
5. **Sensitivity:** Provider-volume and influence checks must be considered when judging the stability and interpretability of the fitted relationship.

Regression may be fitted provisionally to examine the necessary diagnostics.

The final decision to retain or omit it will be based on the adequacy of the linear representation and the diagnostic evidence.

**The decision must not depend on:**

- The statistical significance of the regression coefficient.
- The direction of the estimated association.
- Whether the coefficient supports a preferred hypothesis.
- Whether regression appears more impressive than descriptive analysis.

A weak or statistically non-significant association is not, by itself, grounds for omitting an otherwise interpretable linear model.

Conversely, a statistically significant association does not justify retaining a model with materially inadequate diagnostics.

If regression is not retained, the waiting-time association will remain described using the scatterplot and Spearman correlation.

The reason for omitting regression will be documented.

### 10.4 Required diagnostics and reporting

If regression is provisionally fitted, the following will be examined:

- Scatterplot shape and approximate linearity.
- Restriction of the observed percentages near their upper or lower bounds.
- Residual patterns and heteroskedasticity.
- Influential observations and leverage.
- Sensitivity to organisations with small treatment volumes.
- Whether the estimated association is dominated by a small number of providers.

If linear regression is retained, HC3 heteroskedasticity-robust standard errors and model-based confidence intervals are preferred to conventional homoskedastic standard errors.

The regression report will present the estimated coefficient, its practical interpretation, the analytical sample size, relevant diagnostics and the prespecified sensitivity findings.

Material diagnostic concerns will be disclosed even when the model is retained.

Evidence limiting the model's interpretability will not be omitted merely because the fitted association is statistically significant.

If severe nonlinearity, influential observations or other material diagnostic failures make regression inappropriate, the association will be reported descriptively using the scatterplot and rank correlation only.

Regression is **conditional**, not a required project deliverable.

### 10.5 Interpretation boundaries

The waiting-time measure is conditional on completing treatment and therefore excludes other people referred to the service.

The recovery measure also describes a selected treatment-completion population, with its own eligibility denominator.

Any observed association is an aggregate organisational relationship.

It cannot establish that reducing an individual's waiting time would increase their probability of reliable recovery.

Unmeasured differences in case mix, clinical severity, referral pathways, engagement and reporting practices remain plausible alternative explanations.

## 11. Sensitivity analyses

The principal sensitivity checks will focus on the robustness of the descriptive findings and exploratory association.

### 11.1 Provider-volume sensitivity: prespecified lowest-decile rule

The study will assess whether its descriptive conclusions and exploratory association are sensitive to the inclusion of provider organisations with relatively small reported completed-treatment volumes.

The provider-volume measure is `Count_FinishedCourseTreatment` from the provider-level `Total` row.

**Reference population**

The threshold will be calculated once using the primary-analysis population: providers with an available numeric `Percentage_ReliableRecovery`.

Within that population, only providers with a numeric, non-negative `Count_FinishedCourseTreatment` will contribute to determining the volume cutoff.

Suppressed, `NULL` or otherwise unavailable volume values will not be assigned an artificial value or used to determine the threshold.

**Threshold calculation**

The cutoff will be calculated using the nearest-rank definition of the tenth percentile:

1. Order the eligible numeric provider-volume values from smallest to largest.
2. Let \(n\) be the number of providers contributing valid volume values.
3. Calculate \(k=\lceil0.10n\rceil\).
4. Define the cutoff as the \(k\)-th smallest reported provider-volume value.

Thus, the threshold will use the published, disclosure-rounded volume figures.

**Exclusion rule**

For the provider-volume sensitivity sample:

- Exclude every provider with a reported volume **less than or equal to** the cutoff.
- Retain providers with reported volume strictly greater than the cutoff.
- Exclude providers with suppressed or unavailable volume values from this particular sensitivity sample because their position relative to the cutoff cannot be determined.

Providers tied at the threshold will all be excluded.

Consequently, the proportion of providers excluded may exceed 10%. This will be reported transparently and will not trigger a change to the rule.

**Consistency across analyses**

The cutoff will be calculated once from the defined primary reference population and reused unchanged for every applicable provider-volume sensitivity analysis.

It will not be recalculated separately for the reliable improvement or waiting-time samples.

Each analysis will apply the same provider-volume cutoff to its own eligible observations.

The cutoff, number of tied observations, number excluded, number with unavailable volumes and final sensitivity sample size will be reported.

**Prespecification**

The threshold and exclusion procedure will not be altered after inspecting reliable recovery distributions, regression coefficients, statistical significance or sensitivity results.

The primary analysis will continue to include all 138 providers with reportable reliable recovery percentages, irrespective of provider-volume availability.

The size-restricted analysis is a robustness check, not a replacement primary analysis.

### 11.2 Missingness

The analysis will compare the coverage of the primary sample with the secondary-analysis samples.

The distribution of observable characteristics, especially provider volume where available, may be examined between included and excluded organisations.

No conclusions will be drawn about suppressed outcome values that cannot be observed.

### 11.3 Exploratory association

If the waiting-time association is assessed, sensitivity checks will include:

- Re-examining the association after applying the fixed provider-volume exclusion rule in Section 11.1.
- Checking whether influential observations materially change the direction or magnitude of the relationship.
- Comparing the descriptive rank association with the regression slope if regression is retained.

The volume threshold will not be recalculated within the waiting-time analytical sample.

Sensitivity findings will be reported transparently, including evidence of instability.

Results will not be selected or omitted according to statistical significance, effect direction or agreement with preferred interpretations.

### 11.4 Data-quality sensitivity

A targeted data-quality sensitivity analysis will be undertaken only if the quality indicators or official reporting notices identify an interpretable, outcome-relevant concern.

Unjustified provider exclusion based on a generic completeness threshold will be avoided.

## 12. Statistical uncertainty and multiple comparisons

### 12.1 Nature of the study population

This study is an observational analysis of the provider organisations with reportable outcomes in the published 2025–26 NHS Talking Therapies data.

These organisations do not constitute a conventional random sample drawn from a wider population of providers.

The primary descriptive statistics characterise the observed distribution of published provider percentages during the specified financial year.

They do not require sampling-based confidence intervals to describe that observed distribution.

The analysis must not imply that conventional random-sampling inference automatically applies simply because numerous provider organisations are included.

### 12.2 Disclosure control and outcome uncertainty

Published percentages are rounded, and subnational counts are disclosure-controlled.

These restrictions prevent treating the publicly reported counts as exact underlying binomial observations.

Formal binomial uncertainty intervals for individual provider rates will therefore not be calculated from the rounded values under the current design.

The absence of exact denominators will be acknowledged when discussing apparent differences between providers, particularly smaller organisations.

### 12.3 Conditional model-based inference

If exploratory regression is retained, its confidence intervals or hypothesis tests will be interpreted explicitly as **conditional on the assumptions of the specified statistical model**.

These include assumptions concerning the functional relationship, residual dependence, the statistical properties of the provider-level observations and the suitability of the chosen uncertainty estimator.

Such intervals must not be interpreted as automatically providing random-sampling uncertainty for the complete population of NHS Talking Therapies providers.

If regression is retained, HC3 heteroskedasticity-robust standard errors will be preferred to conventional homoskedastic standard errors.

However, **HC3 standard errors do not correct for**:

- Ecological confounding.
- Selection into treatment completion.
- Disclosure rounding or suppressed observations.
- Systematic differences in clinical case mix.
- Administrative reporting or measurement error.
- Unmeasured differences between provider organisations.
- Causal identification problems.

HC3 addresses a specific aspect of model-based variance estimation under heteroskedasticity; it does not resolve deficiencies in the observational research design.

Any reported regression confidence interval or hypothesis test will therefore be accompanied by an explanation of its conditional nature and relevant limitations.

### 12.4 Interpretation of statistical evidence

The magnitude, direction, stability and substantive interpretation of observed associations will receive greater emphasis than statistical significance.

A small p-value will not be regarded as evidence that the association is clinically important, causally identified or free from confounding.

A non-significant association will not automatically be interpreted as evidence of no relationship.

The main conclusions will remain grounded in the provider-level descriptive evidence and the limitations of the published measurements.

### 12.5 Multiple comparisons

No provider-by-provider significance testing or ranking exercise is planned.

The secondary analyses are exploratory, limited in number and not intended to support confirmatory treatment-effect claims.

No formal multiple-testing adjustment is presently required for the descriptive primary analysis or the proposed single exploratory association.

Should additional hypothesis tests become necessary, their purpose and multiplicity treatment must be documented through a plan amendment before execution.

## 13. Data preparation and validation

Reproducible data preparation and structural validation will precede substantive analysis.

### 13.1 Source preservation

Original files will be retained without modification.

The workflow will record source filenames, official URLs, relevant publication dates, file checksums and software dependencies.

Any changes to source versions will be documented.

### 13.2 Structural checks

The workflow must verify:

1. Expected column names and file structure.
2. Correct identification of provider `Total` records.
3. Unique `OrgCode` values within the selected provider totals.
4. Correct identification of six-week waiting-time rows.
5. Exactly one selected six-week waiting-time row per provider code.
6. Organisational alignment between main and data-quality records.
7. Preservation of row counts through approved joins.
8. Explicit handling of suppression and `NULL` values.
9. Numerical percentages within valid bounds.
10. Non-negative reported counts where numeric.
11. Consistency with the relevant NHS metadata definitions.

Checks should fail clearly when an essential structural assumption is violated.

### 13.3 Outcome validation

The workflow will retain NHS England's published outcome rates.

Supporting count calculations may be used to evaluate whether the data are broadly consistent with the documented constructions, allowing for rounding and suppression.

Exact equality between reconstructed percentages and published percentages will not be required where rounding can explain discrepancies.

Any discrepancy exceeding plausible rounding effects will be investigated and documented before substantive analysis.

### 13.4 Reproducibility

The approved implementation will use R, RStudio, tidyverse, ggplot2, Quarto and Git/GitHub.

The final report must be reproducible from appropriately documented public source data and analysis code.

Software versions and package dependencies will be documented.

The public repository will include clear acquisition and reproduction instructions, appropriate NHS attribution and the applicable reuse/licensing notices.

Unnecessary embedded branding, decorative assets and unused generated report files will be avoided without removing necessary functionality or legal attribution.

## 14. Interpretation and reporting standards

The study will use language such as:

- Reported reliable recovery varied between provider organisations.
- Provider-level reliable recovery was associated with the published waiting-time indicator.
- The observed distribution may reflect differences in populations, reporting and service characteristics.

The study will avoid unsupported statements such as:

- Certain providers deliver superior psychological therapy.
- Shorter waiting times caused better treatment outcomes.
- Individual patients were more likely to recover because of a particular provider characteristic.
- Published reliable recovery measures the long-term effectiveness of psychotherapy.

The report will discuss:

1. Selection into treatment completion.
2. Clinical outcome measurement and the limitations of caseness thresholds.
3. Differences in provider populations and case mix.
4. Aggregate-data and ecological inference limitations.
5. Disclosure rounding and suppression.
6. Potential administrative reporting inconsistencies.
7. The absence of causal identification.
8. The restriction to one annual reporting period.

The study will be described accurately as an independent secondary analysis of publicly available statistics.

No claim of institutional supervision, NHS endorsement, ethical approval, journal review or peer-reviewed publication will be made.

## 15. Planned scientific outputs

The final project will produce:

- A complete Quarto research report.
- A documented provider-level analytical dataset derived reproducibly from official files.
- Descriptive tables and scientific figures.
- A transparent account of exclusions and missingness.
- The approved exploratory association analysis, if methodologically justified.
- Readable, documented R code.
- Data-provenance and reproducibility instructions.
- A concise GitHub README.
- A final repository-wide quality-assurance review.

The report will follow conventional scientific structure: Introduction, Methods, Results, Discussion, Limitations and References.

## 16. Prespecified methodological decisions

| Question | Recommended decision |
|---|---|
| Should provider-level rates or national patient-weighted outcomes be primary? | Provider-level distribution, consistent with the research question |
| Should small providers be excluded from the primary analysis? | No; apply the fixed lowest-decile rule only in sensitivity analyses |
| How will the lowest volume decile be defined? | Nearest-rank tenth percentile of numeric volumes within the primary sample, with all cutoff ties excluded |
| How will unavailable volume values be handled? | Retain them in the primary analysis where the outcome is available; exclude them only from volume-restricted sensitivity samples |
| Should the volume threshold differ between secondary analyses? | No; calculate it once and apply it consistently |
| Should rounded counts be used to reconstruct exact denominators? | No; published rates remain authoritative |
| Should `Count_AtCaseness` replace the published recovery denominator? | No; retain the NHS metadata construction |
| Should missing waiting-time rates exclude providers from the primary sample? | No; use analysis-specific available cases |
| Should provider data-quality measures automatically determine eligibility? | No; use quality indicators for assessment and targeted sensitivity checks |
| Should the waiting-time association require regression? | No; retain regression only if the observed relationship and diagnostics support an interpretable linear model |
| Can regression retention depend on statistical significance or direction? | No |
| How should regression confidence intervals be interpreted? | As conditional model-based uncertainty, not conventional random-sampling inference over providers |
| Does HC3 address ecological confounding or disclosure rounding? | No |
| Should additional case-mix variables be included? | No, not in the approved design |
| Should confidence intervals be fitted to rounded provider counts? | No, not as though the counts were exact |
| Should historical or therapy-based outcomes be added? | No |
| How should the SubICB publication discrepancy be handled? | Preserve file-version evidence and document the unresolved chronology |

These decisions form part of the approved analysis plan and govern its implementation.

## 17. Analysis-plan governance

Version 1.1 specifies conditional regression retention, limitations of model-based uncertainty, and the prespecified provider-volume sensitivity procedure.

The approved research question, primary outcome, secondary objectives, analytical unit, analytical samples and overall study design remain unchanged.

Analysis Plan v1.1 is the controlling methodological document for implementation.

Material changes to the research question, eligible population, outcome definitions, statistical models, sensitivity thresholds or interpretation rules must be documented through a versioned amendment.

Such amendments will distinguish corrections of errors from new exploratory analyses.

Analyses not covered by the approved plan must be identified as post hoc or exploratory rather than presented as prespecified.

Substantive statistical analysis will follow completion of the required source-file integrity and structural-validation checks under this locked plan.

The research design will remain proportionate to an independent psychology research portfolio project and the summer 2027 completion target.

---

**End of Analysis Plan v1.1 — Approved and locked.**