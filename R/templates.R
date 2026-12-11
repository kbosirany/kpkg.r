#' Templates shipped with kpkg.r
#'
#' Lists the files that the `use_kpkg_*()` functions copy into a package.
#' The templates are versioned with kpkg.r: every copied CI file starts with
#' a comment giving the kpkg.r version it comes from, so updating kpkg.r
#' then calling the `use_kpkg_*()` function again with `overwrite = TRUE`
#' updates the file.
#'
#' @return A data frame with the columns `template` (path in the
#'   `templates` folder of the installed package), `target` (path in the
#'   package created) and `fun` (function that copies it).
#' @export
#' @examples
#' kpkg_templates()
kpkg_templates <- function() {
  data.frame(
    template = c(
      "github/R-CMD-check.yaml",
      "github/pkgdown.yaml",
      "github/test-coverage.yaml",
      "gitlab/gitlab-ci.yml",
      "project/_pkgdown.yml",
      "project/README.Rmd",
      "project/lintr"
    ),
    target = c(
      ".github/workflows/R-CMD-check.yaml",
      ".github/workflows/pkgdown.yaml",
      ".github/workflows/test-coverage.yaml",
      ".gitlab-ci.yml",
      "_pkgdown.yml",
      "README.Rmd",
      ".lintr"
    ),
    fun = c(
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_gitlab",
      "use_kpkg_pkgdown",
      "use_kpkg_readme",
      "use_kpkg_lintr"
    ),
    stringsAsFactors = FALSE
  )
}

# Versions of the shared CI that the templates call: the tag of kpkg.r
# itself, whose `.github/workflows/` holds the reusable workflows (GitHub,
# #17), and the version of the components of kci.inrae (GitLab). A new
# version of them reaches a package through a new version of kpkg.r, then
# `use_kpkg_github(overwrite = TRUE)` or `use_kpkg_gitlab(overwrite = TRUE)`.
# `kpkg` is the tag of the next release: set it before tagging (a test
# checks it on a released version).
ci_versions <- c(kpkg = "v0.3.0", kci = "2.2.0")

#' Add the GitHub Actions workflows
#'
#' Writes into `.github/workflows/` the workflows that call the reusable
#' workflows of kpkg.r, in its own folder `.github/workflows/`, at the tag
#' of this version of kpkg.r (see `vignette("ci")`):
#'
#' * `R-CMD-check`: `R CMD check` with R release on macOS, Windows and
#'   Ubuntu, on pushes to `main` and `dev` and on pull requests.
#' * `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
#'   branch, the site of `main` at the root and the site of `dev` in `/dev`.
#'   It runs `dev/build_site.R` when the package has it, for example to
#'   render the Quarto reports with `quarto.r::build_site()`; the script
#'   writes the site in the folder `KPKG_DEST`. Else `pkgdown::build_site()`.
#' * `test-coverage`: test coverage with covr, uploaded to Codecov (secret
#'   `CODECOV_TOKEN`), for the coverage badge of [use_kpkg_readme()].
#'
#' @param workflows Workflows to add.
#' @param overwrite Whether to replace existing files, e.g. to update them
#'   to the templates of the installed kpkg.r version.
#'
#' @return The paths of the files written, invisibly.
#' @seealso [use_kpkg_gitlab()] for the GitLab CI equivalent.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_github()
#' # Update the workflows after updating kpkg.r
#' use_kpkg_github(overwrite = TRUE)
#' }
use_kpkg_github <- function(workflows = c("R-CMD-check", "pkgdown",
                                          "test-coverage"),
                            overwrite = FALSE) {
  workflows <- match.arg(workflows, several.ok = TRUE)
  usethis::use_build_ignore("^\\.github$", escape = FALSE)
  written <- vapply(workflows, function(w) {
    copy_template(
      file.path("github", paste0(w, ".yaml")),
      file.path(".github", "workflows", paste0(w, ".yaml")),
      data = list(kpkg = ci_versions[["kpkg"]]),
      overwrite = overwrite
    )
  }, character(1))
  invisible(written[!is.na(written)])
}

#' Add the GitLab CI configuration
#'
#' Writes a `.gitlab-ci.yml` that includes the CI/CD components of
#' [kci.inrae](https://forge.inrae.fr/kevin.orlando/kci.inrae) (forge
#' INRAE), at the version that this version of kpkg.r pins. It is the GitLab
#' CI equivalent of the workflows of [use_kpkg_github()]:
#'
#' * `check`: `R CMD check` with R release, on every branch, and
#'   `check-devel` with R devel, on `main` and `dev` without blocking the
#'   pipeline.
#' * `coverage`: test coverage with covr. GitLab reads the percentage in the
#'   log for the coverage badge of [use_kpkg_readme()].
#' * `pages`: pkgdown site with GitLab Pages, the site of `main` at the root
#'   and the site of `dev` in `/dev`. It runs `dev/build_site.R` when the
#'   package has it (folder of the site: `KPKG_DEST`), else
#'   `pkgdown::build_site()`.
#'
#' The reports and presentations are rendered by the component
#' `quarto-render` of [quarto.r](https://forge.inrae.fr/umr-g-eau/quarto.r),
#' to add by hand (see its README).
#'
#' @inheritParams use_kpkg_github
#' @return The path of the file written, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_gitlab()
#' }
use_kpkg_gitlab <- function(overwrite = FALSE) {
  usethis::use_build_ignore(".gitlab-ci.yml")
  written <- copy_template(
    "gitlab/gitlab-ci.yml", ".gitlab-ci.yml",
    data = list(kci = ci_versions[["kci"]]),
    overwrite = overwrite
  )
  invisible(written[!is.na(written)])
}

#' Add a pkgdown configuration
#'
#' Writes a `_pkgdown.yml` with Bootstrap 5, the language of the site and
#' the automatic development mode: a version such as `0.1.0.9000` (branch
#' `dev`) is built into `docs/dev/`, a released version into `docs/`.
#'
#' @param url URL of the site. By default, derived from the GitHub URL of
#'   the `URL` field of `DESCRIPTION`
#'   (`https://<owner>.github.io/<repo>/`); omitted if there is none.
#' @param lang Language of the site, e.g. `"fr"` or `"en"`.
#' @inheritParams use_kpkg_github
#' @return The path of the file written, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_pkgdown(lang = "en")
#' }
use_kpkg_pkgdown <- function(url = NULL, lang = "fr", overwrite = FALSE) {
  if (is.null(url)) {
    url <- github_pages_url(usethis::proj_get())
  }
  usethis::use_build_ignore(c("_pkgdown.yml", "docs", "pkgdown"))
  usethis::use_git_ignore("docs")
  written <- copy_template(
    "project/_pkgdown.yml", "_pkgdown.yml",
    data = list(url = url, lang = lang),
    overwrite = overwrite
  )
  invisible(written[!is.na(written)])
}

#' Add a lintr configuration
#'
#' Writes a `.lintr` with the default linters and a maximum line length of
#' 80 characters. Run `lintr::lint_package()` to check the code.
#'
#' @inheritParams use_kpkg_github
#' @return The path of the file written, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_lintr()
#' }
use_kpkg_lintr <- function(overwrite = FALSE) {
  usethis::use_build_ignore(".lintr")
  written <- copy_template(
    "project/lintr", ".lintr",
    overwrite = overwrite, header = FALSE
  )
  invisible(written[!is.na(written)])
}

#' Copy a template into the active project
#'
#' Copies a file of the `templates` folder of an installed package into the
#' active project (see [usethis::proj_get()]). It is the function behind the
#' `use_kpkg_*()` functions, exported for the packages that ship templates
#' of their own in the same way, such as kpkg.r.inrae (#24).
#'
#' Unlike [usethis::use_template()], a `{{name}}` placeholder whose value is
#' `NULL` drops its line (and the blank line after it), and `${{ }}` of
#' GitHub Actions is left as is.
#'
#' @param template Path of the template in the `templates` folder of
#'   `package`, e.g. `"gitlab/gitlab-ci.yml"`.
#' @param target Path of the file to write, relative to the project.
#' @param data Named list: each `{{name}}` placeholder is replaced by
#'   `data$name`; a line whose placeholder is missing from `data` is dropped.
#' @param header If `TRUE`, the first line of the file written is a comment
#'   giving the package, its version and the template, e.g.
#'   `# Template kpkg.r 0.4.0: gitlab/gitlab-ci.yml`.
#' @param package Package whose `templates` folder holds `template`.
#' @inheritParams use_kpkg_github
#' @return The path of the file written, or `NA` if the file exists and
#'   `overwrite` is `FALSE`.
#' @export
#' @examples
#' \dontrun{
#' copy_template("project/lintr", ".lintr", header = FALSE)
#' }
copy_template <- function(template, target, data = list(), overwrite = FALSE,
                          header = TRUE, package = "kpkg.r") {
  # fs::path_package() and not system.file(): it also finds the templates of
  # a package loaded with pkgload::load_all() (devtools::test()), which
  # system.file() only finds from the code of that package (#24)
  src <- tryCatch(
    fs::path_package(package, "templates", template),
    error = function(e) {
      stop("Unknown template of ", package, ": ", template, call. = FALSE)
    }
  )
  path <- file.path(usethis::proj_get(), target)
  if (file.exists(path) && !overwrite) {
    message(
      "Kept existing ", target, " (use `overwrite = TRUE` to replace it)."
    )
    return(NA_character_)
  }
  lines <- readLines(src, encoding = "UTF-8", warn = FALSE)
  lines <- fill_placeholders(lines, data)
  if (header) {
    lines <- c(
      paste0(
        "# Template ", package, " ", utils::packageVersion(package), ": ",
        template
      ),
      lines
    )
  }
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  con <- file(path, open = "wb")
  on.exit(close(con))
  writeLines(enc2utf8(lines), con, useBytes = TRUE)
  message("Wrote ", target)
  path
}

fill_placeholders <- function(lines, data) {
  matches <- regmatches(lines, gregexpr("\\{\\{\\w+\\}\\}", lines))
  keys <- unique(unlist(matches))
  for (key in keys) {
    name <- gsub("[{}]", "", key)
    value <- data[[name]]
    has_key <- grepl(key, lines, fixed = TRUE)
    if (is.null(value)) {
      # Drop the line and the blank line after it
      drop <- which(has_key)
      blank <- drop + 1L
      blank <- blank[blank <= length(lines) & !nzchar(lines[blank])]
      lines <- lines[-c(drop, blank)]
    } else {
      lines <- gsub(key, value, lines, fixed = TRUE)
    }
  }
  lines
}

# https://<owner>.github.io/<repo>/ from the GitHub URL of DESCRIPTION
github_pages_url <- function(path) {
  desc_file <- file.path(path, "DESCRIPTION")
  if (!file.exists(desc_file)) {
    return(NULL)
  }
  urls <- read.dcf(desc_file, fields = "URL")[1, 1]
  if (is.na(urls)) {
    return(NULL)
  }
  urls <- trimws(strsplit(urls, ",")[[1]])
  pattern <- "^https://github\\.com/([^/]+)/([^/]+?)/?$"
  gh <- grep(pattern, urls, value = TRUE)
  if (length(gh) == 0) {
    return(NULL)
  }
  owner <- sub(pattern, "\\1", gh[1])
  repo <- sub(pattern, "\\2", gh[1])
  paste0("https://", tolower(owner), ".github.io/", repo, "/")
}
