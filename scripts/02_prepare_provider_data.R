
# NHS Talking Therapies 2025-26
# Provider-level data preparation
# Approved Analysis Plan v1.1

# Run the validated source-data import
source("scripts/01_import_validate.R")

cat("\n=== PROVIDER DATA PREPARATION ===\n")

# Convert published values to numeric safely.
# Preserve suppression and unavailable values as NA.
published_numeric <- function(x, field_name) {
  
  missing <- is.na(x) | x %in% c("*", "NULL", "")
  
  valid <- !missing &
    grepl("^[0-9]+(\\.[0-9]+)?$", x)
  
  if (any(!missing & !valid)) {
    stop(
      "Unexpected value in ", field_name, ": ",
      paste(unique(x[!missing & !valid]), collapse = ", ")
    )
  }
  
  result <- rep(NA_real_, length(x))
  result[valid] <- as.numeric(x[valid])
  
  return(result)
}

# Match the verified six-week waiting-time records
waiting_index <- match(
  provider_totals$OrgCode,
  waiting_six_weeks$OrgCode
)

stopifnot(!anyNA(waiting_index))

# Retain original published values.
# Provider volume comes from the Total row.
provider_data <- provider_totals[
  ,
  c(
    "OrgCode",
    "OrgName",
    "Percentage_ReliableRecovery",
    "Percentage_Improvement",
    "Count_FinishedCourseTreatment",
    "Count_ReliableRecovery",
    "Count_Improvement",
    "Count_AtCaseness",
    "Count_NotAtCaseness"
  )
]

# Add the selected waiting-time percentage
provider_data$Percentage_SixWeeks <-
  waiting_six_weeks$Percentage_Variable_withFCT[
    waiting_index
  ]

# Create numeric versions while preserving the
# original published strings.
numeric_fields <- setdiff(
  names(provider_data),
  c("OrgCode", "OrgName")
)

for (field in numeric_fields) {
  provider_data[[paste0(field, "_numeric")]] <-
    published_numeric(provider_data[[field]], field)
}

# Validate the prepared structure
stopifnot(
  nrow(provider_data) == 140,
  !anyDuplicated(provider_data$OrgCode),
  sum(!is.na(
    provider_data$Percentage_ReliableRecovery_numeric
  )) == 138,
  sum(!is.na(
    provider_data$Percentage_Improvement_numeric
  )) == 138,
  sum(!is.na(
    provider_data$Percentage_SixWeeks_numeric
  )) == 137
)

# Validate numeric percentage ranges
percentage_fields <- c(
  "Percentage_ReliableRecovery_numeric",
  "Percentage_Improvement_numeric",
  "Percentage_SixWeeks_numeric"
)

stopifnot(all(vapply(
  provider_data[percentage_fields],
  function(x) all(is.na(x) | (x >= 0 & x <= 100)),
  logical(1)
)))

# Report structural results only
cat("Provider records:", nrow(provider_data), "\n")

cat("Distinct provider codes:",
    length(unique(provider_data$OrgCode)), "\n")

cat("Reliable recovery available:",
    sum(!is.na(
      provider_data$Percentage_ReliableRecovery_numeric
    )), "\n")

cat("Reliable improvement available:",
    sum(!is.na(
      provider_data$Percentage_Improvement_numeric
    )), "\n")

cat("Six-week waiting available:",
    sum(!is.na(
      provider_data$Percentage_SixWeeks_numeric
    )), "\n")

cat("\nPROVIDER DATA PREPARATION: PASS\n")
