
# NHS Talking Therapies 2025-26
# Figure 1: Provider reliable recovery ECDF
# Approved Analysis Plan v1.1

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Required package ggplot2 is not installed.", call. = FALSE)
}

# Load the validated provider-level dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Select the primary analytical sample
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

# Retrieve the national benchmark from the NHS source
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

# Create the empirical cumulative distribution
ecdf_plot <- ggplot2::ggplot(
  primary_data,
  ggplot2::aes(
    x = Percentage_ReliableRecovery_numeric
  )
) +
  ggplot2::stat_ecdf(
    geom = "step",
    linewidth = 0.9
  ) +
  ggplot2::geom_vline(
    xintercept = national_rate,
    linetype = "dashed",
    linewidth = 0.7
  ) +
  ggplot2::scale_x_continuous(
    breaks = seq(0, 100, 10),
    labels = function(x) paste0(x, "%")
  ) +
  ggplot2::scale_y_continuous(
    breaks = seq(0, 1, 0.2),
    labels = function(x) paste0(round(x * 100), "%")
  ) +
  ggplot2::coord_cartesian(
    xlim = c(0, 100),
    ylim = c(0, 1)
  ) +
  ggplot2::labs(
    title = "Variation in reliable recovery across providers",
    subtitle = "NHS Talking Therapies, England, 2025–26",
    x = "Published reliable recovery rate",
    y = "Cumulative percentage of providers",
    caption = paste0(
      "138 providers, equally weighted. Published provider rates are rounded.\n",
      "Dashed line: England national aggregate (",
      national_rate,
      "%)."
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
      hjust = 0
    )
  )

# Display plot in interactive sessions
if (interactive()) print(ecdf_plot)

# Save a high-resolution research figure
figure_path <- "figures/01_reliable_recovery_ecdf.png"

ggplot2::ggsave(
  filename = figure_path,
  plot = ecdf_plot,
  width = 8,
  height = 5.5,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Verify output
stopifnot(
  file.exists(figure_path),
  file.info(figure_path)$size > 0
)

cat("\n=== PRIMARY ECDF FIGURE ===\n")
cat("Providers plotted:", nrow(primary_data), "\n")
cat("England benchmark:", national_rate, "%\n")
cat("Saved figure:", figure_path, "\n")
cat("\nPRIMARY ECDF FIGURE: PASS\n")
