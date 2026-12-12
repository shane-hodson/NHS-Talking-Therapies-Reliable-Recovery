
# ============================================================
# NHS TALKING THERAPIES PROVIDER OUTCOMES, 2025–26
# MASTER REPRODUCTION SCRIPT
# ============================================================
#
# Purpose:
# Reproduce the validated provider-level analysis,
# figures and final Quarto HTML research report.
#
# Run from the project root:
#
# source("scripts/00_reproduce_all.R")
#
# The script does not download data, install packages,
# modify the locked analysis plan or perform Git actions.
#
# ============================================================

local({

  cat("\n")
  cat("====================================================\n")
  cat("NHS TALKING THERAPIES — FULL REPRODUCTION\n")
  cat("====================================================\n")

  # ----------------------------------------------------------
  # 1. VERIFY PROJECT ROOT
  # ----------------------------------------------------------

  cat("\n[1/6] VERIFYING PROJECT ROOT\n")

  root_files <- c(
    "ANALYSIS_PLAN.md",
    "README.md",
    "session-info.txt",
    "nhs-talking-therapies-provider-outcomes.Rproj"
  )

  if (!all(file.exists(root_files))) {
    stop(
      "Required project files are missing. ",
      "Open the RStudio project and run from its root.",
      call. = FALSE
    )
  }

  cat("Project root:", getwd(), "\n")
  cat("PROJECT ROOT: PASS\n")


  # ----------------------------------------------------------
  # 2. VERIFY SOURCE DATA AND SOFTWARE
  # ----------------------------------------------------------

  cat("\n[2/6] VERIFYING INPUTS AND SOFTWARE\n")

  raw_files <- c(
    "data/raw/psych-ther-ann-rep-csv-2025-26-main.csv",
    "data/raw/psych-ther-ann-rep-csv-2025-26-dq.csv",
    "data/raw/psych-ther-ann-2025-26-meta.xlsx"
  )

  missing_raw <- raw_files[!file.exists(raw_files)]

  if (length(missing_raw) > 0) {
    stop(
      "Missing NHS source files:\n",
      paste(missing_raw, collapse = "\n"),
      call. = FALSE
    )
  }

  required_packages <- c(
    "readr",
    "ggplot2",
    "knitr",
    "rmarkdown",
    "digest"
  )

  available <- vapply(
    required_packages,
    requireNamespace,
    logical(1),
    quietly = TRUE
  )

  if (!all(available)) {
    stop(
      "Missing required R packages: ",
      paste(
        required_packages[!available],
        collapse = ", "
      ),
      call. = FALSE
    )
  }

  quarto_path <- Sys.which("quarto")

  if (!nzchar(quarto_path)) {
    stop(
      "Quarto executable was not found.",
      call. = FALSE
    )
  }


  # EARLY SHA-256 SOURCE VERIFICATION
  # Analysis Plan v1.1: fixed NHS source release.
  # Verify source integrity before running any analysis.

  expected_sha256 <- c(
    "65caaf9125aa8a13f6554ee18a07e57d78578991da33842547d4a6afd44d9c1e",
    "4f243931dffe7ab29c46299aa673b2e5d3d4448b286897a8cc78987e7da80d7e",
    "e47ec59cef7f26d1a815d9fe908376f23e98c2fbef2777f6729f0c7eb5854a75"
  )

  actual_sha256 <- vapply(
    raw_files,
    function(path) {
      digest::digest(
        object = path,
        algo = "sha256",
        file = TRUE
      )
    },
    character(1)
  )

  valid_hashes <- unname(actual_sha256) == expected_sha256

  if (!all(valid_hashes)) {
    stop(
      "NHS source checksum mismatch: ",
      paste(
        raw_files[!valid_hashes],
        collapse = ", "
      ),
      call. = FALSE
    )
  }

  cat("Original NHS SHA-256 checksums: VERIFIED\n")
  # END EARLY SHA-256 SOURCE VERIFICATION

  cat("Original NHS files: PRESENT\n")
  cat("Required R packages: AVAILABLE\n")
  cat("Quarto executable: FOUND\n")

  cat("INPUT AND SOFTWARE CHECK: PASS\n")


  # ----------------------------------------------------------
  # 3. VERIFY ANALYSIS SCRIPTS
  # ----------------------------------------------------------

  cat("\n[3/6] VERIFYING ANALYSIS SCRIPTS\n")

  preparation_scripts <- c(
    "scripts/01_import_validate.R",
    "scripts/02_prepare_provider_data.R"
  )

  execution_scripts <- c(
    "scripts/03_integrate_quality_data.R",
    "scripts/04_audit_quality_fields.R",
    "scripts/05_primary_descriptives.R",
    "scripts/06_primary_ecdf.R",
    "scripts/07_volume_scatter.R",
    "scripts/08_volume_sensitivity.R",
    "scripts/09_improvement_descriptives.R",
    "scripts/10_outcome_ecdf_comparison.R",
    "scripts/11_waiting_recovery_association.R",
    "scripts/12_waiting_recovery_scatter.R",
    "scripts/13_waiting_volume_sensitivity.R"
  )

  all_scripts <- c(
    preparation_scripts,
    execution_scripts
  )

  missing_scripts <- all_scripts[
    !file.exists(all_scripts)
  ]

  if (length(missing_scripts) > 0) {
    stop(
      "Missing analysis scripts:\n",
      paste(missing_scripts, collapse = "\n"),
      call. = FALSE
    )
  }

  cat(
    length(all_scripts),
    "required analysis scripts found.\n"
  )

  cat("ANALYSIS SCRIPT CHECK: PASS\n")


  # ----------------------------------------------------------
  # 4. REBUILD DATA AND REPRODUCE ANALYSES
  # ----------------------------------------------------------

  cat("\n[4/6] REBUILDING DATA AND ANALYSES\n")

  # Script 03 is the established entry point for
  # the validated preparation workflow and sources
  # the import and preparation scripts.
  #
  # Scripts 04–13 then run in their validated order.
  #
  # Source into the global R environment because the
  # original scripts share intermediate objects.

  for (script_path in execution_scripts) {

    cat("\n------------------------------------------------\n")
    cat("RUNNING:", script_path, "\n")
    cat("------------------------------------------------\n")

    tryCatch(

      {
        base::source(
          script_path,
          local = .GlobalEnv,
          chdir = FALSE,
          echo = FALSE,
          print.eval = FALSE,
          encoding = "UTF-8"
        )
      },

      error = function(e) {

        stop(
          "\nREPRODUCTION FAILED IN: ",
          script_path,
          "\nReason: ",
          conditionMessage(e),
          call. = FALSE
        )

      }

    )

    cat("\nSCRIPT COMPLETED:", script_path, "\n")

  }

  cat("\nANALYSIS REBUILD: PASS\n")


  # ----------------------------------------------------------
  # 5. VERIFY ANALYSIS OUTPUTS
  # ----------------------------------------------------------

  cat("\n[5/6] VERIFYING GENERATED OUTPUTS\n")

  processed_file <- paste0(
    "data/processed/",
    "provider_dataset_2025-26.rds"
  )

  if (!file.exists(processed_file)) {
    stop(
      "Processed provider dataset was not generated.",
      call. = FALSE
    )
  }

  provider_check <- readRDS(processed_file)

  stopifnot(
    nrow(provider_check) == 140,
    ncol(provider_check) == 33,
    !anyDuplicated(provider_check$OrgCode)
  )

  recovery_n <- sum(
    !is.na(
      provider_check$Percentage_ReliableRecovery_numeric
    )
  )

  stopifnot(recovery_n == 138)

  cat("Provider records:", nrow(provider_check), "\n")
  cat("Primary outcome providers:", recovery_n, "\n")

  figure_files <- c(
    "figures/01_reliable_recovery_ecdf.png",
    "figures/02_recovery_by_volume.png",
    "figures/03_outcome_distribution_comparison.png",
    "figures/04_waiting_recovery_association.png"
  )

  if (!all(file.exists(figure_files))) {
    stop(
      "One or more research figures are missing.",
      call. = FALSE
    )
  }

  figure_sizes <- file.info(figure_files)$size

  if (anyNA(figure_sizes) || any(figure_sizes <= 0)) {
    stop(
      "One or more figure files are empty or unreadable.",
      call. = FALSE
    )
  }

  cat("Processed dataset: VALIDATED\n")
  cat("Research figures:", length(figure_files), "\n")

  cat("GENERATED OUTPUT CHECK: PASS\n")


  # ----------------------------------------------------------
  # 6. RENDER AND VERIFY THE FINAL REPORT
  # ----------------------------------------------------------

  cat("\n[6/6] RENDERING QUARTO REPORT\n")

  qmd_path <- "report/provider_outcomes_report.qmd"

  html_path <- "report/provider_outcomes_report.html"

  if (!file.exists(qmd_path)) {
    stop(
      "Quarto report source is missing.",
      call. = FALSE
    )
  }

  render_status <- system2(
    quarto_path,
    c(
      "render",
      qmd_path,
      "--to",
      "html"
    )
  )

  if (!isTRUE(render_status == 0)) {
    stop(
      "Quarto rendering failed.",
      call. = FALSE
    )
  }

  if (
    !file.exists(html_path) ||
    is.na(file.info(html_path)$size) ||
    file.info(html_path)$size <= 0
  ) {
    stop(
      "Rendered HTML report is missing or empty.",
      call. = FALSE
    )
  }

  cat("\nQUARTO RENDER: PASS\n")
  cat("Report:", html_path, "\n")


  # ----------------------------------------------------------
  # FINAL STATUS
  # ----------------------------------------------------------

  cat("\n")
  cat("====================================================\n")
  cat("FULL REPRODUCTION: PASS\n")
  cat("====================================================\n")

  cat("\nVerified outputs:\n")
  cat("- 140-provider processed dataset\n")
  cat("- 138-provider primary analytical sample\n")
  cat("- Four research figures\n")
  cat("- Complete rendered Quarto HTML report\n")

  cat("\nAll reproduction stages completed.\n\n")

})
