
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

# Step 23: Check numerator-denominator compatibility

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
