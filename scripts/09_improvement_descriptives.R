
# NHS Talking Therapies 2025-26
# Secondary Analysis 1: Reliable improvement
# Approved Analysis Plan v1.1

# Load the validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Extract the two published outcome percentages
recovery <- provider_dataset$Percentage_ReliableRecovery_numeric
improvement <- provider_dataset$Percentage_Improvement_numeric

# Identify available observations
recovery_available <- !is.na(recovery)
improvement_available <- !is.na(improvement)

# Retain providers with both published percentages
paired_data <- provider_dataset[
  recovery_available & improvement_available,
  ,
  drop = FALSE
]

# Validate the approved analytical samples
stopifnot(
  nrow(provider_dataset) == 140,
  sum(recovery_available) == 138,
  sum(improvement_available) == 138,
  nrow(paired_data) == 138,
  !anyDuplicated(paired_data$OrgCode)
)

# Validate the published percentage ranges
stopifnot(
  all(recovery[recovery_available] >= 0 &
        recovery[recovery_available] <= 100),
  
  all(improvement[improvement_available] >= 0 &
        improvement[improvement_available] <= 100)
)

cat("\n=== SECONDARY OUTCOME SAMPLE VALIDATION ===\n")

cat("All providers:", nrow(provider_dataset), "\n")
cat("Reliable recovery available:",
    sum(recovery_available), "\n")
cat("Reliable improvement available:",
    sum(improvement_available), "\n")
cat("Providers with both outcomes:",
    nrow(paired_data), "\n")

cat("\nSECONDARY OUTCOME SAMPLE: PASS\n")

# Function to calculate comparable descriptive summaries
summarise_outcome <- function(x) {
  
  q <- stats::quantile(
    x,
    probs = c(0.10, 0.25, 0.75, 0.90),
    type = 7,
    names = FALSE
  )
  
  c(
    "Providers" = length(x),
    "Median (%)" = median(x),
    "25th percentile (%)" = q[2],
    "75th percentile (%)" = q[3],
    "IQR (percentage points)" = q[3] - q[2],
    "10th percentile (%)" = q[1],
    "90th percentile (%)" = q[4],
    "Minimum (%)" = min(x),
    "Maximum (%)" = max(x)
  )
}

# Calculate summaries using the same 138 providers
recovery_summary <- summarise_outcome(
  paired_data$Percentage_ReliableRecovery_numeric
)

improvement_summary <- summarise_outcome(
  paired_data$Percentage_Improvement_numeric
)

# Create a side-by-side comparison
outcome_comparison <- data.frame(
  Statistic = names(recovery_summary),
  "Reliable recovery" = as.numeric(recovery_summary),
  "Reliable improvement" = as.numeric(improvement_summary),
  check.names = FALSE
)

cat("\n=== SECONDARY OUTCOME DESCRIPTIVE RESULTS ===\n")

print(
  outcome_comparison,
  row.names = FALSE,
  digits = 4
)

# Retrieve published national benchmarks
main_source <- readr::read_csv(
  "data/raw/psych-ther-ann-rep-csv-2025-26-main.csv",
  col_types = readr::cols(
    .default = readr::col_character()
  ),
  na = character(),
  show_col_types = FALSE
)

national_row <- main_source[
  main_source$OrgType == "England" &
    main_source$OrgCode == "All" &
    main_source$OrgName == "All" &
    main_source$VariableType == "Total" &
    main_source$VariableA == "NULL" &
    main_source$VariableB == "NULL",
  ,
  drop = FALSE
]

stopifnot(nrow(national_row) == 1)

national_recovery <- as.numeric(
  national_row$Percentage_ReliableRecovery
)

national_improvement <- as.numeric(
  national_row$Percentage_Improvement
)

stopifnot(
  is.finite(national_recovery),
  is.finite(national_improvement),
  national_recovery == 47.3,
  national_improvement == 67.8
)

cat("\n=== ENGLAND NATIONAL BENCHMARKS ===\n")

cat("Reliable recovery:",
    national_recovery, "%\n")

cat("Reliable improvement:",
    national_improvement, "%\n")

cat("\nSECONDARY ANALYSIS 1: PASS\n")
