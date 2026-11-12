
# NHS Talking Therapies 2025-26
# Waiting-time association: provider-volume sensitivity
# Approved Analysis Plan v1.1

# Load validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Reconstruct the primary sample used to define
# the prespecified volume cutoff.
primary_data <- provider_dataset[
  !is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ),
  ,
  drop = FALSE
]

stopifnot(nrow(primary_data) == 138)

primary_volumes <-
  primary_data$Count_FinishedCourseTreatment_numeric

stopifnot(
  all(is.finite(primary_volumes)),
  all(primary_volumes > 0)
)

# Nearest-rank 10th percentile:
# cutoff determined from the primary sample only.
sorted_volumes <- sort(primary_volumes)

cutoff_rank <- ceiling(
  0.10 * length(sorted_volumes)
)

volume_cutoff <- sorted_volumes[cutoff_rank]

stopifnot(
  cutoff_rank == 14,
  volume_cutoff == 230
)

# Select providers with both published percentages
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

stopifnot(
  nrow(association_data) == 137,
  !anyDuplicated(association_data$OrgCode)
)

# Calculate the full-sample Spearman association
full_rho <- stats::cor(
  association_data$Percentage_SixWeeks_numeric,
  association_data$Percentage_ReliableRecovery_numeric,
  method = "spearman"
)

# Apply the original, fixed volume cutoff
restricted_data <- association_data[
  !is.na(
    association_data$Count_FinishedCourseTreatment_numeric
  ) &
    association_data$Count_FinishedCourseTreatment_numeric >
    volume_cutoff,
  ,
  drop = FALSE
]

stopifnot(
  nrow(restricted_data) > 2,
  !anyDuplicated(restricted_data$OrgCode),
  all(
    restricted_data$Count_FinishedCourseTreatment_numeric >
      volume_cutoff
  )
)

# Calculate restricted-sample Spearman correlation
restricted_rho <- stats::cor(
  restricted_data$Percentage_SixWeeks_numeric,
  restricted_data$Percentage_ReliableRecovery_numeric,
  method = "spearman"
)

stopifnot(
  is.finite(full_rho),
  is.finite(restricted_rho)
)

cat("\n=== WAITING-TIME VOLUME SENSITIVITY ===\n")

cat("Original primary sample:", nrow(primary_data), "\n")

cat("Fixed volume cutoff:", volume_cutoff, "\n")

cat("Full association sample:",
    nrow(association_data), "\n")

cat("Restricted association sample:",
    nrow(restricted_data), "\n")

cat("Providers removed:",
    nrow(association_data) - nrow(restricted_data),
    "\n")

cat("\n=== SPEARMAN COMPARISON ===\n")

cat("Full-sample rho:",
    sprintf("%.3f", full_rho), "\n")

cat("Restricted-sample rho:",
    sprintf("%.3f", restricted_rho), "\n")

cat("Change in rho:",
    sprintf("%.3f", restricted_rho - full_rho),
    "\n")

cat("\nWAITING-TIME VOLUME SENSITIVITY: PASS\n")
