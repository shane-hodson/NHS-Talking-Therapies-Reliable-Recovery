
# NHS Talking Therapies 2025-26
# Figure 4: Six-week access and reliable recovery
# Approved Analysis Plan v1.1

stopifnot(
  requireNamespace("ggplot2", quietly = TRUE),
  requireNamespace("readr", quietly = TRUE)
)

# Load validated provider-level data
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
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

# Validate sample and percentages
stopifnot(
  nrow(provider_dataset) == 140,
  nrow(association_data) == 137,
  !anyDuplicated(association_data$OrgCode)
)

recovery <- association_data$Percentage_ReliableRecovery_numeric
waiting <- association_data$Percentage_SixWeeks_numeric

stopifnot(
  all(is.finite(recovery)),
  all(is.finite(waiting)),
  all(recovery >= 0 & recovery <= 100),
  all(waiting >= 0 & waiting <= 100)
)

# Calculate descriptive Spearman correlation
spearman_rho <- stats::cor(
  waiting,
  recovery,
  method = "spearman"
)

stopifnot(
  is.finite(spearman_rho),
  abs(spearman_rho - 0.400) < 0.001
)

# Retrieve the England national recovery benchmark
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
  is.finite(national_rate),
  national_rate == 47.3
)

# Consistent colour palette
provider_colour <- "#0072B2"
benchmark_colour <- "#D55E00"

# Create descriptive scatterplot
association_plot <- ggplot2::ggplot(
  association_data,
  ggplot2::aes(
    x = Percentage_SixWeeks_numeric,
    y = Percentage_ReliableRecovery_numeric
  )
) +
  ggplot2::geom_point(
    colour = provider_colour,
    alpha = 0.65,
    size = 2.5
  ) +
  ggplot2::geom_hline(
    yintercept = national_rate,
    linetype = "dashed",
    linewidth = 0.8,
    colour = benchmark_colour
  ) +
  ggplot2::scale_x_continuous(
    breaks = seq(0, 100, 10),
    labels = function(x) paste0(x, "%")
  ) +
  ggplot2::scale_y_continuous(
    breaks = seq(0, 100, 20),
    labels = function(x) paste0(x, "%")
  ) +
  ggplot2::coord_cartesian(
    xlim = c(0, 100),
    ylim = c(0, 100)
  ) +
  ggplot2::labs(
    title = "Six-week access among treatment completers and recovery",
    subtitle = "NHS Talking Therapies, England, 2025–26",
    x = "Finished-course referrals starting treatment
within six weeks (%)",
    y = "Published reliable recovery rate",
    caption = paste0(
      "n = ", nrow(association_data),
      " providers. Spearman's rho = ",
      sprintf("%.3f", spearman_rho),
      ". Each point represents one provider.\n",
      "Dashed line: England reliable recovery aggregate (",
      national_rate,
      "%). Published percentages are rounded.\n",
      "Exploratory provider-level association; no causal inference."
    )
  ) +
  ggplot2::theme_classic(
    base_size = 12
  ) +
  ggplot2::theme(
    plot.title = ggplot2::element_text(
      face = "bold"
    ),
    plot.caption = ggplot2::element_text(
      hjust = 0,
      size = 9
    )
  )

# Display in RStudio
if (interactive()) print(association_plot)

# Export high-resolution figure
figure_path <- "figures/04_waiting_recovery_association.png"

ggplot2::ggsave(
  filename = figure_path,
  plot = association_plot,
  width = 8,
  height = 5.5,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Verify export
stopifnot(
  file.exists(figure_path),
  file.info(figure_path)$size > 0
)

cat("\n=== WAITING-TIME ASSOCIATION FIGURE ===\n")

cat("Providers plotted:",
    nrow(association_data), "\n")

cat("Spearman rho:",
    sprintf("%.3f", spearman_rho), "\n")

cat("Median six-week access:",
    median(waiting), "%\n")

cat("England recovery benchmark:",
    national_rate, "%\n")

cat("Saved figure:", figure_path, "\n")

cat("\nWAITING-TIME ASSOCIATION FIGURE: PASS\n")
