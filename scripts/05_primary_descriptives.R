
# NHS Talking Therapies 2025-26
# Primary descriptive analysis
# Approved Analysis Plan v1.1

# Load validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Extract the published reliable recovery percentages
recovery <- provider_dataset$Percentage_ReliableRecovery_numeric

# Preserve the approved primary analytical sample
recovery <- recovery[!is.na(recovery)]

stopifnot(
  nrow(provider_dataset) == 140,
  length(recovery) == 138,
  all(recovery >= 0 & recovery <= 100)
)

# Retrieve the England national benchmark directly
# from the original NHS publication.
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

national_rate <- as.numeric(
  national_row$Percentage_ReliableRecovery
)

stopifnot(
  length(national_rate) == 1,
  is.finite(national_rate),
  national_rate >= 0,
  national_rate <= 100
)

# Calculate the prespecified distribution summaries.
# Quantiles use R's default type 7 method.
quartiles <- quantile(
  recovery,
  probs = c(0.25, 0.75),
  type = 7,
  names = FALSE
)

percentiles <- quantile(
  recovery,
  probs = c(0.10, 0.90),
  type = 7,
  names = FALSE
)

primary_summary <- data.frame(
  Statistic = c(
    "Providers included",
    "Median reliable recovery (%)",
    "25th percentile (%)",
    "75th percentile (%)",
    "Interquartile range (percentage points)",
    "10th percentile (%)",
    "90th percentile (%)",
    "Minimum (%)",
    "Maximum (%)",
    "England national benchmark (%)"
  ),
  Value = c(
    length(recovery),
    median(recovery),
    quartiles[1],
    quartiles[2],
    diff(quartiles),
    percentiles[1],
    percentiles[2],
    min(recovery),
    max(recovery),
    national_rate
  )
)

cat("\n=== PRIMARY DESCRIPTIVE RESULTS ===\n")

print(
  primary_summary,
  row.names = FALSE,
  digits = 4
)

cat("\nPrimary analysis providers:",
    length(recovery), "\n")

cat("Providers excluded due to unavailable rate:",
    nrow(provider_dataset) - length(recovery), "\n")

cat("\nPRIMARY DESCRIPTIVE ANALYSIS COMPLETE\n")

# Step 26: Inspect extreme published recovery rates

cat("\n=== EXTREME PROVIDER INSPECTION ===\n")

# Retain providers with a published reliable recovery rate
primary_records <- provider_dataset[
  !is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ),
  c(
    "OrgCode",
    "OrgName",
    "Percentage_ReliableRecovery_numeric",
    "Count_FinishedCourseTreatment_numeric"
  ),
  drop = FALSE
]

# Sort from lowest to highest reliable recovery
primary_records <- primary_records[
  order(
    primary_records$Percentage_ReliableRecovery_numeric,
    primary_records$OrgCode
  ),
  ,
  drop = FALSE
]

# Confirm the approved sample and observed range
stopifnot(
  nrow(primary_records) == 138,
  min(primary_records$Percentage_ReliableRecovery_numeric) == 11,
  max(primary_records$Percentage_ReliableRecovery_numeric) == 87
)

cat("\n=== FIVE LOWEST REPORTED RATES ===\n")
print(
  as.data.frame(head(primary_records, 5)),
  row.names = FALSE
)

cat("\n=== FIVE HIGHEST REPORTED RATES ===\n")
print(
  as.data.frame(tail(primary_records, 5)),
  row.names = FALSE
)

cat("\nEXTREME PROVIDER INSPECTION COMPLETE\n")
