
# NHS Talking Therapies 2025-26
# Figure 3: Reliable recovery and improvement distributions
# Approved Analysis Plan v1.1

# Check required packages
stopifnot(
  requireNamespace("ggplot2", quietly = TRUE),
  requireNamespace("readr", quietly = TRUE)
)

# Load validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Select providers with both published outcomes
paired_data <- provider_dataset[
  !is.na(
    provider_dataset$Percentage_ReliableRecovery_numeric
  ) &
    !is.na(
      provider_dataset$Percentage_Improvement_numeric
    ),
  ,
  drop = FALSE
]

# Validate analytical sample
stopifnot(
  nrow(provider_dataset) == 140,
  nrow(paired_data) == 138,
  !anyDuplicated(paired_data$OrgCode)
)

# Prepare long-format data for plotting
outcome_data <- data.frame(
  Outcome = rep(
    c("Reliable recovery", "Reliable improvement"),
    each = nrow(paired_data)
  ),
  Rate = c(
    paired_data$Percentage_ReliableRecovery_numeric,
    paired_data$Percentage_Improvement_numeric
  )
)

outcome_data$Outcome <- factor(
  outcome_data$Outcome,
  levels = c(
    "Reliable recovery",
    "Reliable improvement"
  )
)

stopifnot(
  nrow(outcome_data) == 276,
  all(is.finite(outcome_data$Rate)),
  all(outcome_data$Rate >= 0 & outcome_data$Rate <= 100)
)

# Read official England national benchmarks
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

# Prepare benchmark reference lines
benchmark_data <- data.frame(
  Outcome = factor(
    c("Reliable recovery", "Reliable improvement"),
    levels = levels(outcome_data$Outcome)
  ),
  Benchmark = c(
    national_recovery,
    national_improvement
  )
)

# Consistent colourblind-friendly palette
outcome_colours <- c(
  "Reliable recovery" = "#0072B2",
  "Reliable improvement" = "#D55E00"
)

# Create comparative ECDF figure
comparison_plot <- ggplot2::ggplot(
  outcome_data,
  ggplot2::aes(
    x = Rate,
    colour = Outcome
  )
) +
  ggplot2::stat_ecdf(
    geom = "step",
    linewidth = 1
  ) +
  ggplot2::geom_vline(
    data = benchmark_data,
    mapping = ggplot2::aes(
      xintercept = Benchmark,
      colour = Outcome
    ),
    linetype = "dashed",
    linewidth = 0.75,
    inherit.aes = FALSE,
    show.legend = FALSE
  ) +
  ggplot2::scale_colour_manual(
    values = outcome_colours
  ) +
  ggplot2::scale_x_continuous(
    breaks = seq(0, 100, 10),
    labels = function(x) paste0(x, "%")
  ) +
  ggplot2::scale_y_continuous(
    breaks = seq(0, 1, 0.2),
    labels = function(x) {
      paste0(round(x * 100), "%")
    }
  ) +
  ggplot2::coord_cartesian(
    xlim = c(0, 100),
    ylim = c(0, 1)
  ) +
  ggplot2::labs(
    title = "Provider distributions of reliable recovery and improvement",
    subtitle = "NHS Talking Therapies, England, 2025–26",
    x = "Published provider outcome rate",
    y = "Cumulative percentage of providers",
    colour = "Outcome",
    caption = paste0(
      "138 providers with both outcomes; each provider is equally weighted.\n",
      "Dashed lines show the England aggregates: recovery ",
      national_recovery,
      "%; improvement ",
      national_improvement,
      "%. Published provider rates are rounded.\n",
      "Outcomes have different denominators; cumulative percentages ",
      "refer to providers, not patients."
    )
  ) +
  ggplot2::theme_classic(
    base_size = 12
  ) +
  ggplot2::theme(
    plot.title = ggplot2::element_text(
      face = "bold"
    ),
    legend.position = "top",
    legend.title = ggplot2::element_blank(),
    plot.caption = ggplot2::element_text(
      hjust = 0,
      size = 9
    )
  )

# Display figure in RStudio
if (interactive()) print(comparison_plot)

# Export high-resolution PNG
figure_path <- "figures/03_outcome_distribution_comparison.png"

ggplot2::ggsave(
  filename = figure_path,
  plot = comparison_plot,
  width = 8,
  height = 5.5,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Verify successful export
stopifnot(
  file.exists(figure_path),
  file.info(figure_path)$size > 0
)

cat("\n=== OUTCOME DISTRIBUTION FIGURE ===\n")
cat("Providers per outcome:", nrow(paired_data), "\n")
cat("Recovery benchmark:", national_recovery, "%\n")
cat("Improvement benchmark:", national_improvement, "%\n")
cat("Saved figure:", figure_path, "\n")

cat("\nOUTCOME DISTRIBUTION FIGURE: PASS\n")
