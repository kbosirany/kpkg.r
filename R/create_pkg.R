#' Create a package with the kpkg.r conventions
#'
#' A wrapper around [usethis::create_package()] that also sets up:
#'
#' * the author ([kpkg_author()]) in `Authors@R`;
#' * the `URL` and `BugReports` fields for a GitHub repository, or the
#'   `URL` of a repository on another Git forge (`git_url`);
#' * the AGPL (>= 3) license ([use_kpkg_license()]);
#' * roxygen2 with markdown, testthat (3rd edition) and `NEWS.md`;
#' * a `README.Rmd` with the badges ([use_kpkg_readme()]);
#' * a `.lintr` limiting lines to 80 characters ([use_kpkg_lintr()]);
#' * a `_pkgdown.yml` ([use_kpkg_pkgdown()]);
#' * the "Get started" vignette, under the name pkgdown expects
#'   ([use_kpkg_vignette()]);
#' * the continuous integration for GitHub ([use_kpkg_github()]). For
#'   GitLab, call `kpkg.r.inrae::use_kpkg_gitlab()` after.
#'
#' The version of a new package is `0.0.0.9000`. See
#' `vignette("workflow", package = "kpkg.r")` for the branch and version
#' conventions.
#'
#' @param path Path of the new package. Its last component is the package
#'   name.
#' @param title,description `Title` and `Description` fields of
#'   `DESCRIPTION`. Left as placeholders to edit if `NULL`.
#' @param github_owner GitHub user or organisation hosting the package,
#'   used for the `URL`, `BugReports` and pkgdown site URL. `NULL` to leave
#'   them out. Defaults to the option `kpkg.r.github_owner`, or
#'   `"kbosirany"`.
#' @param git_url URL of the repository on another Git forge, e.g.
#'   `"https://forge.inrae.fr/<group>/<package>"`, added to the `URL` field:
#'   the README installs the package from it. `NULL` for none. Without
#'   `github_owner` nor `git_url`, the README has no installation section.
#' @param ci Continuous integration to add: `"github"` or none
#'   (`character()`).
#' @param lang Language of the pkgdown site: `"fr"` for a French audience.
#' @param git Whether to initialise a Git repository.
#' @param rstudio Whether to create an RStudio project file (`.Rproj`).
#' @param open Whether to open the new package, in a new RStudio session if
#'   possible.
#'
#' @return The path of the package, invisibly.
#' @export
#' @examples
#' \dontrun{
#' create_pkg("~/projets/monpkg", title = "Do Something Useful")
#'
#' # Package hosted on a GitLab forge only
#' create_pkg(
#'   "~/projets/monpkg",
#'   github_owner = NULL,
#'   git_url = "https://forge.inrae.fr/mon.groupe/monpkg",
#'   ci = character()
#' )
#' kpkg.r.inrae::use_kpkg_gitlab()
#' }
create_pkg <- function(path,
                       title = NULL,
                       description = NULL,
                       github_owner = getOption(
                         "kpkg.r.github_owner", "kbosirany"
                       ),
                       git_url = NULL,
                       ci = "github",
                       lang = "en",
                       git = TRUE,
                       rstudio = TRUE,
                       open = interactive()) {
  if (length(ci) > 0) {
    # The GitLab CI moved to kpkg.r.inrae (#24): say where, rather than
    # the generic error of match.arg()
    if ("gitlab" %in% ci) {
      stop(
        "The GitLab CI moved to kpkg.r.inrae: use ",
        "`ci = character()`, then kpkg.r.inrae::use_kpkg_gitlab().",
        call. = FALSE
      )
    }
    ci <- match.arg(ci, "github")
  }
  name <- basename(normalizePath(path, mustWork = FALSE))
  author <- kpkg_author()

  fields <- list(`Authors@R` = authors_field(author))
  if (!is.null(title)) {
    fields$Title <- title
  }
  if (!is.null(description)) {
    fields$Description <- description
  }
  urls <- character()
  if (!is.null(github_owner)) {
    repo <- paste0("https://github.com/", github_owner, "/", name)
    site <- paste0("https://", tolower(github_owner), ".github.io/", name)
    urls <- c(repo, paste0(site, "/"))
    fields$BugReports <- paste0(repo, "/issues")
  }
  if (!is.null(git_url)) {
    urls <- c(urls, sub("/+$", "", git_url))
  }
  if (length(urls) > 0) {
    fields$URL <- paste(urls, collapse = ", ")
  }

  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  path <- usethis::create_package(
    path,
    fields = fields,
    rstudio = rstudio,
    roxygen = TRUE,
    open = FALSE
  )
  usethis::local_project(path, quiet = TRUE)

  use_kpkg_license()
  usethis::use_testthat(3)
  usethis::use_news_md(open = FALSE)
  set_first_news(path)
  use_kpkg_lintr()
  use_kpkg_pkgdown(lang = lang)
  use_kpkg_readme()
  use_kpkg_vignette()
  if ("github" %in% ci) {
    use_kpkg_github()
  }
  # usethis reformats Authors@R on one long line: restore one argument per
  # line
  desc::desc_set(
    `Authors@R` = fields$`Authors@R`,
    file = path,
    normalize = FALSE
  )
  if (git) {
    usethis::use_git()
  }

  if (open) {
    usethis::proj_activate(path)
  }
  invisible(path)
}

# NEWS.md of usethis::use_news_md() says "Initial CRAN submission.": false
# for a package not on CRAN, which is the usual case here (#26)
set_first_news <- function(path) {
  news <- file.path(path, "NEWS.md")
  lines <- readLines(news, encoding = "UTF-8", warn = FALSE)
  lines <- sub(
    "^\\* Initial CRAN submission\\.$", "* Initial version.", lines
  )
  writeLines(enc2utf8(lines), news, useBytes = TRUE)
}
