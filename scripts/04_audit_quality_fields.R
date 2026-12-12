
# NHS Talking Therapies 2025-26
# Supporting data-quality field inspection
# Approved Analysis Plan v1.1

provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

stopifnot(
  nrow(provider_dataset) == 140,
  !anyDuplicated(provider_dataset$OrgCode)
)

# Identify the approved measures and original fields
measure_ids <- c("IDQ31", "IDQ32", "IDQ33")

quality_fields <- c(
  "Valid_Suppressed",
  "Default_Suppressed",
  "Invalid_Suppressed",
  "Missing_Suppressed",
  "Denominator_Suppressed"
)

# Classify published values without modifying them
audit_field <- function(measure, field) {
  
  column <- paste0(field, ".", measure)
  values <- provider_dataset[[column]]
  
  missing <- is.na(values) |
    values %in% c("", "NULL")
  
  suppressed <- !is.na(values) & values == "*"
  
  numeric <- !is.na(values) &
    grepl("^[0-9]+(\\.[0-9]+)?$", values)
  
  other <- !(missing | suppressed | numeric)
  
  data.frame(
    Measure = measure,
    Field = field,
    Numeric = sum(numeric),
    Suppressed = sum(suppressed),
    Missing = sum(missing),
    Other = sum(other)
  )
}

# Audit all 15 quality fields
quality_audit <- do.call(
  rbind,
  lapply(measure_ids, function(id) {
    do.call(
      rbind,
      lapply(quality_fields, function(field) {
        audit_field(id, field)
      })
    )
  })
)

# Confirm every provider is accounted for
stopifnot(
  all(
    rowSums(quality_audit[
      c("Numeric", "Suppressed", "Missing", "Other")
    ]) == 140
  )
)

cat("=== DATA-QUALITY VALUE INSPECTION ===\n")

print(quality_audit, row.names = FALSE)

cat("\nTotal unexpected-format values:",
    sum(quality_audit$Other), "\n")

cat("\nDATA-QUALITY VALUE INSPECTION COMPLETE\n")

# Check numerator-denominator compatibility

cat("\n=== QUALITY MEASURE PAIR VALIDATION ===\n")

# Convert only numeric published counts.
# Suppressed values remain NA.
to_numeric_count <- function(x) {
  valid <- !is.na(x) &
    grepl("^[0-9]+(\\.[0-9]+)?$", x)
  
  result <- rep(NA_real_, length(x))
  result[valid] <- as.numeric(x[valid])
  result
}

pair_audit <- do.call(
  rbind,
  lapply(measure_ids, function(id) {
    
    valid <- to_numeric_count(
      provider_dataset[[paste0("Valid_Suppressed.", id)]]
    )
    
    denominator <- to_numeric_count(
      provider_dataset[[paste0("Denominator_Suppressed.", id)]]
    )
    
    paired <- !is.na(valid) & !is.na(denominator)
    
    data.frame(
      Measure = id,
      Both_Numeric = sum(paired),
      Incomplete_Pairs = sum(!paired),
      Zero_or_Negative_Denominator =
        sum(paired & denominator <= 0),
      Numerator_Exceeds_Denominator =
        sum(paired & valid > denominator)
    )
  })
)

print(pair_audit, row.names = FALSE)

cat("\nQUALITY MEASURE PAIR INSPECTION COMPLETE\n")


# BEGIN DATA-QUALITY COMPLETENESS AND SENSITIVITY
# Analysis Plan v1.1, Sections 7.4 and 11.4.
# Ratios use disclosure-rounded published counts and are approximate.

cat("\n=== APPROXIMATE QUALITY-INDICATOR RATIOS ===\n")

quality_ratio <- function(id) {
  numerator <- to_numeric_count(
    provider_dataset[[paste0("Valid_Suppressed.", id)]]
  )

  denominator <- to_numeric_count(
    provider_dataset[[paste0("Denominator_Suppressed.", id)]]
  )

  result <- rep(NA_real_, nrow(provider_dataset))

  usable <- is.finite(numerator) &
    is.finite(denominator) &
    denominator > 0 &
    numerator >= 0 &
    numerator <= denominator

  result[usable] <- 100 * numerator[usable] /
    denominator[usable]

  result
}

# IDQ31 and IDQ32 are summarised separately.
# Their denominator populations must not be conflated.

e1_ratio31 <- quality_ratio("IDQ31")
e1_ratio32 <- quality_ratio("IDQ32")

summarise_ratio <- function(x, id) {
  x <- x[is.finite(x)]

  data.frame(
    Indicator = id,
    N = length(x),
    Median = median(x),
    Q1 = unname(quantile(x, 0.25)),
    Q3 = unname(quantile(x, 0.75)),
    Minimum = min(x)
  )
}

e1_quality_summary <- rbind(
  summarise_ratio(e1_ratio31, "IDQ31"),
  summarise_ratio(e1_ratio32, "IDQ32")
)

print(
  transform(
    e1_quality_summary,
    Median = round(Median, 2),
    Q1 = round(Q1, 2),
    Q3 = round(Q3, 2),
    Minimum = round(Minimum, 2)
  ),
  row.names = FALSE
)

cat("\n=== MINIMUM-RECOVERY PROVIDER ===\n")

e1_target <- which(provider_dataset$OrgCode == "8JJ53")

stopifnot(length(e1_target) == 1)

cat("Provider code: 8JJ53\n")
cat(
  "Published reliable recovery:",
  provider_dataset$Percentage_ReliableRecovery_numeric[e1_target],
  "%\n"
)
cat(
  "Approximate IDQ31:",
  round(e1_ratio31[e1_target], 2),
  "%\n"
)
cat(
  "Approximate IDQ32:",
  round(e1_ratio32[e1_target], 2),
  "%\n"
)

# Targeted sensitivity: remove the identified provider
# only for this comparison, not for the primary analysis.

e1_primary <- provider_dataset[
  is.finite(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ),
  ,
  drop = FALSE
]

e1_restricted <- e1_primary[
  e1_primary$OrgCode != "8JJ53",
  ,
  drop = FALSE
]

e1_describe <- function(data) {
  x <- data$Percentage_ReliableRecovery_numeric

  c(
    N = length(x),
    Median = median(x),
    Q1 = unname(quantile(x, 0.25)),
    Q3 = unname(quantile(x, 0.75)),
    P10 = unname(quantile(x, 0.10)),
    P90 = unname(quantile(x, 0.90)),
    Minimum = min(x),
    Maximum = max(x)
  )
}

e1_comparison <- rbind(
  Full_sample = e1_describe(e1_primary),
  Excluding_8JJ53 = e1_describe(e1_restricted)
)

cat("\n=== TARGETED DATA-QUALITY SENSITIVITY ===\n")
print(round(e1_comparison, 2))

stopifnot(
  nrow(e1_primary) == 138,
  nrow(e1_restricted) == 137,
  sum(is.finite(e1_ratio32)) == 138,
  sum(e1_ratio32 < 80, na.rm = TRUE) == 1,
  abs(e1_ratio31[e1_target] - 100 * 170 / 290) < 0.001,
  abs(e1_ratio32[e1_target] - 100 * 140 / 290) < 0.001,
  e1_comparison["Full_sample", "Median"] == 48,
  e1_comparison["Excluding_8JJ53", "Median"] == 48,
  e1_comparison["Full_sample", "Minimum"] == 11,
  e1_comparison["Excluding_8JJ53", "Minimum"] == 23
)

cat("\nE1 DATA-QUALITY ASSESSMENT: PASS\n")
# END DATA-QUALITY COMPLETENESS AND SENSITIVITY
