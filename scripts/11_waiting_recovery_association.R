
# NHS Talking Therapies 2025-26
# Secondary Analysis 2: Waiting time and reliable recovery
# Approved Analysis Plan v1.1

# Load validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Identify providers with both published percentages
association_data <- provider_dataset[
  !is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ) &
    !is.na(
      provider_dataset$Percentage_SixWeeks_numeric
    ),
  ,
  drop = FALSE
]

# Validate the approved analytical sample
stopifnot(
  nrow(provider_dataset) == 140,
  nrow(association_data) == 137,
  !anyDuplicated(association_data$OrgCode)
)

# Extract published percentages
recovery <- association_data$Percentage_ReliableRecovery_numeric
waiting <- association_data$Percentage_SixWeeks_numeric

# Confirm valid percentage ranges
stopifnot(
  all(is.finite(recovery)),
  all(is.finite(waiting)),
  all(recovery >= 0 & recovery <= 100),
  all(waiting >= 0 & waiting <= 100),
  length(unique(recovery)) > 1,
  length(unique(waiting)) > 1
)

cat("\n=== WAITING-TIME ASSOCIATION SAMPLE ===\n")

cat("All providers:", nrow(provider_dataset), "\n")
cat("Providers with both percentages:",
    nrow(association_data), "\n")

cat("Providers excluded due to missing paired values:",
    nrow(provider_dataset) - nrow(association_data), "\n")

cat("\nWAITING-TIME ASSOCIATION SAMPLE: PASS\n")

# Inspect distributions before interpreting association
cat("\n=== VARIABLE DISTRIBUTION CHECK ===\n")

variable_check <- data.frame(
  Variable = c(
    "Reliable recovery (%)",
    "First treatment within six weeks (%)"
  ),
  Minimum = c(
    min(recovery),
    min(waiting)
  ),
  Median = c(
    median(recovery),
    median(waiting)
  ),
  Maximum = c(
    max(recovery),
    max(waiting)
  ),
  Distinct_Values = c(
    length(unique(recovery)),
    length(unique(waiting))
  )
)

print(variable_check, row.names = FALSE)

# Spearman rank correlation
# Ties are assigned average ranks automatically.
# This is a descriptive provider-level association.
spearman_rho <- stats::cor(
  waiting,
  recovery,
  method = "spearman"
)

stopifnot(
  length(spearman_rho) == 1,
  is.finite(spearman_rho),
  spearman_rho >= -1,
  spearman_rho <= 1
)

cat("\n=== SPEARMAN ASSOCIATION ===\n")

cat("Provider pairs:", length(recovery), "\n")

cat("Spearman rho:",
    sprintf("%.3f", spearman_rho), "\n")

cat("Correlation method: Spearman rank correlation\n")

cat("Observational level: Provider organisation\n")

cat("\nSECONDARY ANALYSIS 2: PASS\n")
