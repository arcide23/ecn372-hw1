# Package-loading utilities

ensure_default_cran_mirror <- function(url = "https://cloud.r-project.org") {
  repos <- getOption("repos")
  if (!is.character(repos)) repos <- character()

  cran <- unname(repos["CRAN"])
  if (is.na(cran) || cran %in% c("", "@CRAN@")) {
    repos["CRAN"] <- url
    options(repos = repos)
  }
}

load_lecture_packages <- function(pkgs = c("tidyverse", "ggplot2", "gapminder")) {
  missing <- pkgs[!vapply(pkgs, requireNamespace, logical(1), quietly = TRUE)]
  if (length(missing) > 0) {
    install.packages(missing, dependencies = TRUE)
  }
  for (p in pkgs) {
    library(p, character.only = TRUE)
  }
}
