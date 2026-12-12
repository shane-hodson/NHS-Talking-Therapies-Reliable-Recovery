
# NHS Talking Therapies: source import and validation
# Import and inspect NHS source data
# Analysis Plan v1.1

# Check required package
if (!requireNamespace("readr", quietly = TRUE)) {
  stop("Required package readr is not installed.", call. = FALSE)
}

# Source file paths
main_path <- "data/raw/psych-ther-ann-rep-csv-2025-26-main.csv"
dq_path <- "data/raw/psych-ther-ann-rep-csv-2025-26-dq.csv"

# Confirm both files exist
stopifnot(file.exists(main_path, dq_path))

# Import all fields as character values
# Preserves suppression symbols and original codes
main_raw <- readr::read_csv(
  main_path,
  col_types = readr::cols(.default = readr::col_character()),
  na = character(),
  show_col_types = FALSE
)

dq_raw <- readr::read_csv(
  dq_path,
  col_types = readr::cols(.default = readr::col_character()),
  na = character(),
  show_col_types = FALSE
)

# Report dataset dimensions
cat("=== SOURCE DATA IMPORT ===\n")
cat("Main dataset:", nrow(main_raw), "rows,",
    ncol(main_raw), "columns\n")
cat("Data-quality dataset:", nrow(dq_raw), "rows,",
    ncol(dq_raw), "columns\n")

# Inspect variable names
cat("\n=== MAIN DATASET VARIABLES ===\n")
print(names(main_raw))

cat("\n=== DATA-QUALITY VARIABLES ===\n")
print(names(dq_raw))

cat("\n=== IMPORT COMPLETE ===\n")

# Validate provider-level reporting structure

cat("\n=== PROVIDER STRUCTURE VALIDATION ===\n")

# Select provider-level total records
provider_totals <- main_raw[
  main_raw$OrgType == "Provider" &
    main_raw$VariableType == "Total" &
    main_raw$VariableA == "NULL" &
    main_raw$VariableB == "NULL",
]

# Count providers and check identifiers
cat("Provider total records:", nrow(provider_totals), "\n")

cat("Distinct provider codes:",
    length(unique(provider_totals$OrgCode)), "\n")

cat("Duplicated provider codes:",
    sum(duplicated(provider_totals$OrgCode)), "\n")

# Identify the six-week waiting-time records
waiting_six_weeks <- main_raw[
  main_raw$OrgType == "Provider" &
    main_raw$VariableType == "Waiting Time" &
    main_raw$VariableA == "First treatment" &
    main_raw$VariableB == "<6 weeks",
]

cat("\nSix-week waiting-time records:",
    nrow(waiting_six_weeks), "\n")

cat("Distinct waiting-time provider codes:",
    length(unique(waiting_six_weeks$OrgCode)), "\n")

# Confirm that every provider has a corresponding waiting-time row
cat("Unmatched provider codes:",
    sum(!provider_totals$OrgCode %in%
          waiting_six_weeks$OrgCode), "\n")

# Validate the expected structure
stopifnot(
  nrow(provider_totals) == 140,
  !anyDuplicated(provider_totals$OrgCode),
  nrow(waiting_six_weeks) == 140,
  !anyDuplicated(waiting_six_weeks$OrgCode),
  setequal(
    provider_totals$OrgCode,
    waiting_six_weeks$OrgCode
  )
)

cat("\nPROVIDER STRUCTURE VALIDATION: PASS\n")

# Validate analytical sample availability

cat("\n=== ANALYTICAL SAMPLE VALIDATION ===\n")

# Identify valid numeric percentage values without
# converting suppression symbols into zeros.
is_numeric_percentage <- function(x) {
  !is.na(x) & grepl("^[0-9]+(\\.[0-9]+)?$", x)
}

# Match waiting-time records to the provider totals.
# The previously validated provider codes are unique.
waiting_match <- match(
  provider_totals$OrgCode,
  waiting_six_weeks$OrgCode
)

stopifnot(!anyNA(waiting_match))

waiting_pct <- waiting_six_weeks$Percentage_Variable_withFCT[
  waiting_match
]

# Identify reportable percentages.
recovery_ok <- is_numeric_percentage(
  provider_totals$Percentage_ReliableRecovery
)

improvement_ok <- is_numeric_percentage(
  provider_totals$Percentage_Improvement
)

waiting_ok <- is_numeric_percentage(waiting_pct)

# Check that numeric percentages are within 0–100.
stopifnot(
  all(as.numeric(provider_totals$Percentage_ReliableRecovery[
    recovery_ok
  ]) >= 0 &
    as.numeric(provider_totals$Percentage_ReliableRecovery[
      recovery_ok
    ]) <= 100),
  
  all(as.numeric(provider_totals$Percentage_Improvement[
    improvement_ok
  ]) >= 0 &
    as.numeric(provider_totals$Percentage_Improvement[
      improvement_ok
    ]) <= 100),
  
  all(as.numeric(waiting_pct[waiting_ok]) >= 0 &
        as.numeric(waiting_pct[waiting_ok]) <= 100)
)

# Report sample sizes.
cat("All provider records:", nrow(provider_totals), "\n")
cat("Reliable recovery available:", sum(recovery_ok), "\n")
cat("Reliable improvement available:", sum(improvement_ok), "\n")
cat("Six-week waiting percentage available:", sum(waiting_ok), "\n")

cat("Recovery + improvement complete:",
    sum(recovery_ok & improvement_ok), "\n")

cat("Recovery + waiting complete:",
    sum(recovery_ok & waiting_ok), "\n")

cat("All three percentages complete:",
    sum(recovery_ok & improvement_ok & waiting_ok), "\n")

# Report suppression separately.
cat("\n=== SUPPRESSION CHECK ===\n")

cat("Recovery suppressed:",
    sum(provider_totals$Percentage_ReliableRecovery == "*",
        na.rm = TRUE), "\n")

cat("Improvement suppressed:",
    sum(provider_totals$Percentage_Improvement == "*",
        na.rm = TRUE), "\n")

cat("Waiting percentage suppressed:",
    sum(waiting_pct == "*", na.rm = TRUE), "\n")

# Confirm results against Analysis Plan v1.1.
stopifnot(
  nrow(provider_totals) == 140,
  sum(recovery_ok) == 138,
  sum(improvement_ok) == 138,
  sum(waiting_ok) == 137,
  sum(recovery_ok & improvement_ok) == 138,
  sum(recovery_ok & waiting_ok) == 137,
  sum(recovery_ok & improvement_ok & waiting_ok) == 137
)

cat("\nANALYTICAL SAMPLE VALIDATION: PASS\n")

# Validate the data-quality dataset

cat("\n=== DATA-QUALITY STRUCTURE VALIDATION ===\n")

# Identify distinct provider and measure codes
dq_codes <- unique(dq_raw$OrgCode)
dq_measures <- unique(dq_raw$MeasureID)

# Create a unique key for each provider-measure pair
dq_keys <- paste(dq_raw$OrgCode, dq_raw$MeasureID, sep = "::")

# Count quality measures per provider
measures_per_provider <- table(dq_raw$OrgCode)

cat("Data-quality records:", nrow(dq_raw), "\n")
cat("Distinct provider codes:", length(dq_codes), "\n")
cat("Distinct quality measures:", length(dq_measures), "\n")
cat("Duplicate provider-measure pairs:",
    sum(duplicated(dq_keys)), "\n")

cat("Minimum measures per provider:",
    min(measures_per_provider), "\n")

cat("Maximum measures per provider:",
    max(measures_per_provider), "\n")

# Check organisational alignment
cat("\n=== ORGANISATIONAL ALIGNMENT ===\n")

cat("Providers missing from data-quality file:",
    length(setdiff(provider_totals$OrgCode, dq_codes)), "\n")

cat("Data-quality codes absent from provider totals:",
    length(setdiff(dq_codes, provider_totals$OrgCode)), "\n")

# Inspect reported time periods
cat("\n=== REPORTING PERIOD ===\n")

periods <- unique(
  dq_raw[c(
    "ReportingPeriodStartDate",
    "ReportingPeriodEndDate"
  )]
)

print(periods, row.names = FALSE)

# Identify the three priority quality measures
cat("\n=== PRIORITY QUALITY MEASURES ===\n")

priority_ids <- c("IDQ31", "IDQ32", "IDQ33")

priority_measures <- unique(
  dq_raw[
    dq_raw$MeasureID %in% priority_ids,
    c("MeasureID", "MeasureName")
  ]
)

print(priority_measures, row.names = FALSE)

# Enforce the expected structural requirements
stopifnot(
  nrow(dq_raw) == 5460,
  length(dq_codes) == 140,
  length(dq_measures) == 39,
  !anyDuplicated(dq_keys),
  all(measures_per_provider == 39),
  setequal(dq_codes, provider_totals$OrgCode),
  nrow(periods) == 1,
  setequal(priority_measures$MeasureID, priority_ids)
)

cat("\nDATA-QUALITY STRUCTURE VALIDATION: PASS\n")
