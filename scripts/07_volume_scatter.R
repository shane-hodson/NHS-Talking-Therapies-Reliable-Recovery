
# NHS Talking Therapies 2025-26
# Figure 2: Reliable recovery and provider volume
# Approved Analysis Plan v1.1

if (!requireNamespace("ggplot2", quietly = TRUE)) {
  stop("Required package ggplot2 is not installed.", call. = FALSE)
}

# Load validated provider dataset
provider_dataset <- readRDS(
  "data/processed/provider_dataset_2025-26.rds"
)

# Preserve the primary analysis sample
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

# Check provider volume before logarithmic plotting
volume <- primary_data$Count_FinishedCourseTreatment_numeric

stopifnot(
  all(is.na(volume) | (is.finite(volume) & volume > 0))
)

# Exclude missing volumes from this figure only.
# The primary analytical sample remains unchanged.
scatter_data <- primary_data[
  !is.na(volume),
  ,
  drop = FALSE
]

# Retrieve national benchmark from the NHS source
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
  national_rate == 47.3
)

# Define a consistent, colourblind-friendly palette
provider_colour <- "#0072B2"
benchmark_colour <- "#D55E00"

# Create descriptive scatterplot
volume_plot <- ggplot2::ggplot(
  scatter_data,
  ggplot2::aes(
    x = Count_FinishedCourseTreatment_numeric,
    y = Percentage_ReliableRecovery_numeric
  )
) +
  ggplot2::geom_point(
    size = 2.2,
    alpha = 0.7,
    colour = provider_colour
  ) +
  ggplot2::geom_hline(
    yintercept = national_rate,
    linetype = "dashed",
    linewidth = 0.8,
    colour = benchmark_colour
  ) +
  ggplot2::scale_x_log10(
    breaks = c(
      100, 300, 1000, 3000,
      10000, 30000, 100000
    ),
    labels = function(x) {
      format(
        x,
        big.mark = ",",
        scientific = FALSE,
        trim = TRUE
      )
    }
  ) +
  ggplot2::scale_y_continuous(
    breaks = seq(0, 100, 20),
    labels = function(x) paste0(x, "%")
  ) +
  ggplot2::coord_cartesian(
    ylim = c(0, 100)
  ) +
  ggplot2::labs(
    title = "Reliable recovery by provider treatment volume",
    subtitle = "NHS Talking Therapies, England, 2025–26",
    x = "Finished treatment courses (logarithmic scale)",
    y = "Published reliable recovery rate",
    caption = paste0(
      "n = ", nrow(scatter_data),
      " providers with available rates and volumes. ",
      "Each point represents one provider.\n",
      "Counts are disclosure-rounded. Dashed line: ",
      "England national aggregate (", national_rate, "%)."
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

# Display figure in interactive sessions
if (interactive()) print(volume_plot)

# Export high-resolution research figure
figure_path <- "figures/02_recovery_by_volume.png"

ggplot2::ggsave(
  filename = figure_path,
  plot = volume_plot,
  width = 8,
  height = 5.5,
  units = "in",
  dpi = 300,
  bg = "white"
)

# Confirm successful export
stopifnot(
  file.exists(figure_path),
  file.info(figure_path)$size > 0
)

cat("\n=== PROVIDER VOLUME FIGURE ===\n")

cat("Primary analysis providers:",
    nrow(primary_data), "\n")

cat("Providers plotted:",
    nrow(scatter_data), "\n")

cat("Providers with unavailable volume:",
    nrow(primary_data) - nrow(scatter_data), "\n")

cat("England benchmark:",
    national_rate, "%\n")

cat("Saved figure:", figure_path, "\n")

cat("\nPROVIDER VOLUME FIGURE: PASS\n")
