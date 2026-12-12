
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


# BEGIN LEAVE-ONE-OUT INFLUENCE ASSESSMENT
# Analysis Plan v1.1, Section 11.3.
# Each provider is removed once from the complete-case
# association sample. The volume cutoff is not recalculated.

cat("\n=== LEAVE-ONE-OUT SPEARMAN INFLUENCE ===\n")

stopifnot(
  nrow(association_data) == 137,
  !anyDuplicated(association_data$OrgCode),
  all(is.finite(
    association_data$Percentage_SixWeeks_numeric
  )),
  all(is.finite(
    association_data$Percentage_ReliableRecovery_numeric
  ))
)

loo_rho <- vapply(
  seq_len(nrow(association_data)),
  function(i) {

    remaining <- association_data[
      -i,
      ,
      drop = FALSE
    ]

    stats::cor(
      remaining$Percentage_SixWeeks_numeric,
      remaining$Percentage_ReliableRecovery_numeric,
      method = "spearman"
    )

  },
  numeric(1)
)

loo_results <- data.frame(
  Excluded_OrgCode = association_data$OrgCode,
  Remaining_N = nrow(association_data) - 1L,
  Spearman_rho = loo_rho,
  Change_from_full = loo_rho - full_rho
)

loo_min <- which.min(loo_rho)
loo_max <- which.max(loo_rho)

cat(
  "Full-sample rho:",
  sprintf("%.3f", full_rho),
  "\n"
)

cat(
  "Leave-one-out iterations:",
  length(loo_rho),
  "\n"
)

cat(
  "Providers retained per iteration:",
  unique(loo_results$Remaining_N),
  "\n"
)

cat(
  "Minimum leave-one-out rho:",
  sprintf("%.3f", loo_rho[loo_min]),
  "\n"
)

cat(
  "Provider excluded at minimum:",
  loo_results$Excluded_OrgCode[loo_min],
  "\n"
)

cat(
  "Maximum leave-one-out rho:",
  sprintf("%.3f", loo_rho[loo_max]),
  "\n"
)

cat(
  "Provider excluded at maximum:",
  loo_results$Excluded_OrgCode[loo_max],
  "\n"
)

cat(
  "Maximum absolute change in rho:",
  sprintf(
    "%.3f",
    max(abs(loo_results$Change_from_full))
  ),
  "\n"
)

# Verify the independently calculated results against
# the expected results for this data release.

stopifnot(
  length(loo_rho) == 137,
  all(is.finite(loo_rho)),
  all(loo_results$Remaining_N == 136),
  round(full_rho, 3) == 0.400,
  isTRUE(all.equal(
    as.numeric(round(range(loo_rho), 3)),
    c(0.387, 0.420)
  )),
  all(loo_rho > 0)
)

cat("\nE2 LEAVE-ONE-OUT INFLUENCE: PASS\n")
# END LEAVE-ONE-OUT INFLUENCE ASSESSMENT
