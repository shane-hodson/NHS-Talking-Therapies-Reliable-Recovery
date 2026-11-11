
# NHS Talking Therapies 2025-26
# Provider data-quality integration
# Approved Analysis Plan v1.1

# Load validated provider-level data
source("scripts/02_prepare_provider_data.R")

cat("\n=== DATA-QUALITY INTEGRATION ===\n")

# Three quality measures specified in the analysis plan
priority_ids <- c("IDQ31", "IDQ32", "IDQ33")

# Preserve the original published quality fields
quality_fields <- c(
  "Valid_Suppressed",
  "Default_Suppressed",
  "Invalid_Suppressed",
  "Missing_Suppressed",
  "Denominator_Suppressed"
)

# Select only the approved quality measures
dq_selected <- as.data.frame(
  dq_raw[
    dq_raw$MeasureID %in% priority_ids,
    c("OrgCode", "MeasureID", quality_fields)
  ]
)

# Verify three measures for each provider
dq_key <- paste(
  dq_selected$OrgCode,
  dq_selected$MeasureID,
  sep = "::"
)

stopifnot(
  nrow(dq_selected) == 420,
  !anyDuplicated(dq_key),
  all(table(dq_selected$OrgCode) == 3),
  setequal(dq_selected$OrgCode, provider_data$OrgCode)
)

# Convert long-format quality records into wide format:
# one row per provider and separate columns per measure
dq_wide <- reshape(
  dq_selected,
  idvar = "OrgCode",
  timevar = "MeasureID",
  direction = "wide"
)

# Verify that all expected quality columns exist
expected_quality_columns <- as.vector(
  outer(quality_fields, priority_ids, paste, sep = ".")
)

stopifnot(
  nrow(dq_wide) == 140,
  !anyDuplicated(dq_wide$OrgCode),
  all(expected_quality_columns %in% names(dq_wide))
)

# Align quality records with the original provider order
dq_wide <- dq_wide[
  match(provider_data$OrgCode, dq_wide$OrgCode),
  ,
  drop = FALSE
]

stopifnot(
  identical(dq_wide$OrgCode, provider_data$OrgCode)
)

# Combine without duplicating provider identifiers
provider_dataset <- cbind(
  as.data.frame(provider_data),
  dq_wide[, expected_quality_columns, drop = FALSE]
)

# Verify final dataset structure and sample preservation
stopifnot(
  nrow(provider_dataset) == 140,
  !anyDuplicated(provider_dataset$OrgCode),
  
  identical(
    provider_dataset$OrgCode,
    provider_data$OrgCode
  ),
  
  sum(!is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  )) == 138,
  
  sum(!is.na(
    provider_dataset$Percentage_Improvement_numeric
  )) == 138,
  
  sum(!is.na(
    provider_dataset$Percentage_SixWeeks_numeric
  )) == 137
)

# Print structural results only
cat("Provider records:", nrow(provider_dataset), "\n")

cat("Distinct provider codes:",
    length(unique(provider_dataset$OrgCode)), "\n")

cat("Quality measures included:",
    length(priority_ids), "\n")

cat("Quality data columns added:",
    length(expected_quality_columns), "\n")

cat("Reliable recovery available:",
    sum(!is.na(
      provider_dataset$Percentage_ReliableRecovery_numeric
    )), "\n")

cat("Six-week waiting available:",
    sum(!is.na(
      provider_dataset$Percentage_SixWeeks_numeric
    )), "\n")

cat("\nDATA-QUALITY INTEGRATION: PASS\n")

# Step 5: Final combined-dataset integrity checks

cat("\n=== FINAL DATASET INTEGRITY VALIDATION ===\n")

# Confirm provider identifiers and published outcomes
# were preserved exactly.
stopifnot(
  identical(provider_dataset$OrgCode,
            provider_totals$OrgCode),
  
  identical(provider_dataset$OrgName,
            provider_totals$OrgName),
  
  identical(
    provider_dataset$Percentage_ReliableRecovery,
    provider_totals$Percentage_ReliableRecovery
  ),
  
  identical(
    provider_dataset$Percentage_Improvement,
    provider_totals$Percentage_Improvement
  ),
  
  identical(
    provider_dataset$Percentage_SixWeeks,
    waiting_six_weeks$Percentage_Variable_withFCT[
      match(provider_dataset$OrgCode,
            waiting_six_weeks$OrgCode)
    ]
  )
)

cat("Provider and outcome alignment: PASS\n")

# Independently verify all integrated quality fields
# against the original NHS quality records.
for (id in priority_ids) {
  
  original <- dq_raw[
    dq_raw$MeasureID == id,
    ,
    drop = FALSE
  ]
  
  index <- match(
    provider_dataset$OrgCode,
    original$OrgCode
  )
  
  stopifnot(!anyNA(index))
  
  for (field in quality_fields) {
    
    column <- paste0(field, ".", id)
    
    stopifnot(identical(
      provider_dataset[[column]],
      original[[field]][index]
    ))
  }
}

cat("All 15 quality fields aligned: PASS\n")

# Confirm the final analytical samples.
recovery <- !is.na(
  provider_dataset$Percentage_ReliableRecovery_numeric
)

improvement <- !is.na(
  provider_dataset$Percentage_Improvement_numeric
)

waiting <- !is.na(
  provider_dataset$Percentage_SixWeeks_numeric
)

stopifnot(
  nrow(provider_dataset) == 140,
  sum(recovery) == 138,
  sum(recovery & improvement) == 138,
  sum(recovery & waiting) == 137
)

cat("Primary sample:", sum(recovery), "\n")
cat("Outcome comparison sample:",
    sum(recovery & improvement), "\n")
cat("Waiting-time association sample:",
    sum(recovery & waiting), "\n")

cat("\nFINAL DATASET INTEGRITY VALIDATION: PASS\n")

# Step 6: Save and verify the prepared dataset

cat("\n=== PROCESSED DATA EXPORT ===\n")

processed_path <- "data/processed/provider_dataset_2025-26.rds"

# Ensure the output directory exists
stopifnot(dir.exists("data/processed"))

# Save the validated dataset
saveRDS(
  provider_dataset,
  file = processed_path,
  version = 3
)

# Confirm the output file exists
stopifnot(file.exists(processed_path))

# Reload the file independently
provider_reloaded <- readRDS(processed_path)

# Confirm that saving and reloading preserved
# the complete dataset without alterations
stopifnot(
  identical(provider_dataset, provider_reloaded),
  nrow(provider_reloaded) == 140,
  !anyDuplicated(provider_reloaded$OrgCode)
)

cat("Output file:", processed_path, "\n")
cat("Provider records:", nrow(provider_reloaded), "\n")
cat("Dataset columns:", ncol(provider_reloaded), "\n")
cat("Save/reload integrity: PASS\n")

cat("\nPROCESSED DATA EXPORT: PASS\n")
