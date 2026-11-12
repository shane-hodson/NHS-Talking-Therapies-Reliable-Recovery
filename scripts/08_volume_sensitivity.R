
# NHS Talking Therapies 2025-26
# Provider-volume sensitivity: cutoff validation
# Approved Analysis Plan v1.1

# Load validated provider dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Preserve the approved primary sample
primary_data <- provider_dataset[
  !is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ),
  ,
  drop = FALSE
]

stopifnot(
  nrow(primary_data) == 138,
  !anyDuplicated(primary_data$OrgCode)
)

# Extract published completed-course volumes
volume <- primary_data$Count_FinishedCourseTreatment_numeric

# Identify usable volumes
volume_available <- !is.na(volume)

stopifnot(
  all(is.finite(volume[volume_available])),
  all(volume[volume_available] > 0)
)

# Sort available volumes from smallest to largest
sorted_volumes <- sort(volume[volume_available])

# Prespecified nearest-rank 10th percentile
n_volumes <- length(sorted_volumes)

stopifnot(n_volumes > 0)

rank_10 <- ceiling(0.10 * n_volumes)

volume_cutoff <- sorted_volumes[rank_10]

# Exclude all providers at or below the cutoff,
# including ties at the boundary.
low_volume <- volume_available & volume <= volume_cutoff

sensitivity_included <- volume_available &
  volume > volume_cutoff

# Verify mutually exclusive groups
stopifnot(
  !any(low_volume & sensitivity_included),
  sum(low_volume) +
    sum(sensitivity_included) +
    sum(!volume_available) == nrow(primary_data),
  all(volume[sensitivity_included] > volume_cutoff)
)

cat("\n=== VOLUME SENSITIVITY CUTOFF ===\n")

cat("Primary analysis providers:",
    nrow(primary_data), "\n")

cat("Providers with numeric volumes:",
    n_volumes, "\n")

cat("Providers with missing volumes:",
    sum(!volume_available), "\n")

cat("Nearest-rank position:",
    rank_10, "\n")

cat("10th-percentile volume cutoff:",
    volume_cutoff, "\n")

cat("Providers below cutoff:",
    sum(volume_available & volume < volume_cutoff),
    "\n")

cat("Providers tied at cutoff:",
    sum(volume_available & volume == volume_cutoff),
    "\n")

cat("Total providers excluded by cutoff:",
    sum(low_volume), "\n")

cat("Providers retained for sensitivity analysis:",
    sum(sensitivity_included), "\n")

cat("\nVOLUME SENSITIVITY CUTOFF VALIDATION: PASS\n")

# Step 30: Compare full and volume-restricted distributions

cat("\n=== VOLUME SENSITIVITY RESULTS ===\n")

# Published reliable recovery percentages
full_rates <- primary_data$Percentage_ReliableRecovery_numeric

# Apply the already validated volume restriction
restricted_rates <- full_rates[sensitivity_included]

# Confirm sample integrity
stopifnot(
  length(full_rates) == 138,
  length(restricted_rates) == 124,
  !anyNA(full_rates),
  !anyNA(restricted_rates),
  all(full_rates >= 0 & full_rates <= 100),
  all(restricted_rates >= 0 & restricted_rates <= 100),
  all(volume[sensitivity_included] > volume_cutoff)
)

# Use the same descriptive methods for both samples
summarise_recovery <- function(x) {
  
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

# Calculate full and restricted summaries
full_summary <- summarise_recovery(full_rates)

restricted_summary <- summarise_recovery(restricted_rates)

# Present changes consistently:
# restricted sample minus full sample
comparison <- data.frame(
  "Statistic" = names(full_summary),
  "Full sample" = as.numeric(full_summary),
  "Restricted sample" = as.numeric(restricted_summary),
  "Change" = as.numeric(
    restricted_summary - full_summary
  ),
  check.names = FALSE
)

print(
  comparison,
  row.names = FALSE,
  digits = 4
)

cat("\n=== SENSITIVITY SAMPLE VERIFICATION ===\n")

cat("Full sample:", length(full_rates), "\n")

cat("Restricted sample:", length(restricted_rates), "\n")

cat("Volume cutoff:", volume_cutoff, "\n")

cat("Providers excluded:",
    length(full_rates) - length(restricted_rates),
    "\n")

cat("\nVOLUME SENSITIVITY COMPARISON: PASS\n")
