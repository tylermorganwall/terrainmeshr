args <- commandArgs(trailingOnly = TRUE)
stopifnot(
  length(args) == 2L,
  identical(as.character(utils::packageVersion("covr")), "4.1.0")
)

coverage <- covr::package_coverage(
  type = "tests",
  quiet = FALSE,
  clean = FALSE,
  install_path = args[[1L]],
  allow_failures = FALSE
)
print(coverage)
percent <- covr::percent_coverage(coverage)
stopifnot(is.finite(percent))

out <- args[[2L]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
badge <- file.path(out, "coverage.svg")
report <- file.path(out, "index.html")
covr::badge(coverage, badge)
covr::report(coverage, report, browse = FALSE)
stopifnot(
  all(file.info(c(badge, report))$size > 0),
  any(grepl(sprintf("coverage: %d%%", floor(percent)), readLines(badge), fixed = TRUE)),
  any(grepl("terrainmeshr", readLines(report, warn = FALSE), fixed = TRUE))
)

summary_file <- Sys.getenv("GITHUB_STEP_SUMMARY")
if (nzchar(summary_file)) {
  cat(
    sprintf("### terrainmeshr test coverage: %.2f%% (covr 4.1.0)\n\n", percent),
    sprintf("Commit: `%s`\n\n", Sys.getenv("GITHUB_SHA")),
    "Download the **coverage-report** artifact for the SVG badge and HTML report with its assets.\n",
    file = summary_file,
    append = TRUE
  )
}
