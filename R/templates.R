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
      "docker/Dockerfile",
      "docker/dockerignore",
      "docker/devcontainer.json",
      "github/CI.yaml",
      "github/R-CMD-check.yaml",
      "github/R-CMD-check-os.yaml",
      "github/image-cleanup.yaml",
      "github/pkgdown.yaml",
      "github/test-coverage.yaml",
      "project/_pkgdown.yml",
      "project/README.Rmd",
      "project/lintr"
    ),
    target = c(
      "Dockerfile",
      ".dockerignore",
      ".devcontainer/devcontainer.json",
      ".github/workflows/CI.yaml",
      ".github/workflows/R-CMD-check.yaml",
      ".github/workflows/R-CMD-check-os.yaml",
      ".github/workflows/image-cleanup.yaml",
      ".github/workflows/pkgdown.yaml",
      ".github/workflows/test-coverage.yaml",
      "_pkgdown.yml",
      "README.Rmd",
      ".lintr"
    ),
    fun = c(
      "use_kpkg_docker",
      "use_kpkg_docker",
      "use_kpkg_docker",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_github",
      "use_kpkg_pkgdown",
      "use_kpkg_readme",
      "use_kpkg_lintr"
    ),
    stringsAsFactors = FALSE
  )
}

# Version of the shared CI that the templates call: the tag of kpkg.r
# itself, whose `.github/workflows/` holds the reusable workflows (#17).
# A new version reaches a package through a new version of kpkg.r, then
# `use_kpkg_github(overwrite = TRUE)`. The GitLab CI is in kpkg.r.inrae
# (#24).
# `kpkg` is the tag of the next release: set it before tagging (a test
# checks it on a released version).
ci_versions <- c(kpkg = "v0.10.3")

#' Add the GitHub Actions workflows
#'
#' Writes into `.github/workflows/` the workflows that call the reusable
#' workflows of kpkg.r, in its own folder `.github/workflows/`, at the tag
#' of this version of kpkg.r (see `vignette("ci")`):
#'
#' * `R-CMD-check`: `R CMD check` with R release on Ubuntu, on pushes to
#'   `main` and `dev` and on pull requests. With it, `R-CMD-check-os`: the
#'   same on macOS and Windows, on pushes to `main` and `dev` only (or by
#'   hand), whose minutes cost more for rare failures (#39).
#' * `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
#'   branch, the site of `main` at the root and the site of `dev` in `/dev`.
#'   It runs `dev/build_site.R` when the package has it, for example to
#'   render Quarto reports; the script writes the site in the folder
#'   `KPKG_DEST`. Else `pkgdown::build_site()`.
#' * `test-coverage`: test coverage with covr, uploaded to Codecov (secret
#'   `CODECOV_TOKEN`), for the coverage badge of [use_kpkg_readme()].
#' * `lint`: actionlint checks the workflows themselves (syntax,
#'   expressions, inputs of the actions), on pushes to `main` and `dev` and
#'   on pull requests (#72).
#'
#' With `image = TRUE`, these jobs go into one workflow, `CI`, as a pipeline
#' of GitLab: its job `image` builds the image of the `Dockerfile` of the
#' package once with the reusable workflow `r-image`, then the jobs run in
#' it: the image holds the dependencies, see [use_kpkg_docker()]. One
#' workflow, so that the image is built once by push (#32). The workflows
#' written before from the other templates of kpkg.r are removed, and the
#' other way round. `R-CMD-check-os` and `lint` stay apart: they do not
#' use the image. With the image, `image-cleanup` deletes each week from ghcr.io
#' the images of the deleted branches (#23).
#'
#' @param workflows Workflows to add (with `image = TRUE`, the jobs of
#'   `CI`).
#' @param image Whether the jobs run in the image of the `Dockerfile` of the
#'   package. By default, when the package has a `Dockerfile`.
#' @param overwrite Whether to replace existing files, e.g. to update them
#'   to the templates of the installed kpkg.r version.
#'
#' @return The paths of the files written, invisibly.
#' @seealso `kpkg.r.inrae::use_kpkg_gitlab()` for the GitLab CI
#'   equivalent, on the INRAE forge.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_github()
#' # Update the workflows after updating kpkg.r
#' use_kpkg_github(overwrite = TRUE)
#' }
use_kpkg_github <- function(workflows = c("R-CMD-check", "pkgdown",
                                          "test-coverage", "lint"),
                            overwrite = FALSE,
                            image = file.exists(
                              file.path(usethis::proj_get(), "Dockerfile")
                            )) {
  workflows <- match.arg(workflows, several.ok = TRUE)
  usethis::use_build_ignore("^\\.github$", escape = FALSE)
  separate <- file.path(".github", "workflows", paste0(
    c("R-CMD-check", "pkgdown", "test-coverage"), ".yaml"
  ))
  single <- file.path(".github", "workflows", "CI.yaml")
  cleanup <- file.path(".github", "workflows", "image-cleanup.yaml")

  # macOS and Windows: their own workflow, on main and dev only, with or
  # without the image (#39)
  os_written <- NULL
  if ("R-CMD-check" %in% workflows) {
    os_written <- copy_template(
      "github/R-CMD-check-os.yaml",
      file.path(".github", "workflows", "R-CMD-check-os.yaml"),
      data = list(kpkg = ci_versions[["kpkg"]]),
      overwrite = overwrite
    )
  }

  # actionlint: its own workflow, with or without the image, which it does
  # not need (#72)
  lint_written <- NULL
  if ("lint" %in% workflows) {
    lint_written <- copy_template(
      "github/lint.yaml", file.path(".github", "workflows", "lint.yaml"),
      overwrite = overwrite
    )
  }
  workflows <- setdiff(workflows, "lint")

  # lint alone: no CI to write (with the image, CI.yaml would only build it)
  if (length(workflows) == 0) {
    return(invisible(lint_written[!is.na(lint_written)]))
  }

  # With the image: one workflow, CI. "" keeps the lines of the jobs asked
  # for (marked `{{check}}`, `{{cov}}`, `{{pkgdown}}`), NULL drops them
  if (image) {
    keep <- function(w) if (w %in% workflows) ""
    written <- copy_template(
      "github/CI.yaml", single,
      data = list(
        kpkg = ci_versions[["kpkg"]],
        check = keep("R-CMD-check"),
        cov = keep("test-coverage"),
        pkgdown = keep("pkgdown")
      ),
      overwrite = overwrite
    )
    if (!is.na(written)) {
      remove_kpkg_workflows(separate)
    }

    # ghcr.io keeps the images of the deleted branches: delete them (#23)
    cleanup_written <- copy_template(
      "github/image-cleanup.yaml", cleanup,
      data = list(kpkg = ci_versions[["kpkg"]]),
      overwrite = overwrite
    )
    written <- c(written, os_written, lint_written, cleanup_written)
    return(invisible(written[!is.na(written)]))
  }

  # Without the image: one workflow by job
  written <- vapply(workflows, function(w) {
    copy_template(
      file.path("github", paste0(w, ".yaml")),
      file.path(".github", "workflows", paste0(w, ".yaml")),
      data = list(kpkg = ci_versions[["kpkg"]]),
      overwrite = overwrite
    )
  }, character(1))
  if (any(!is.na(written))) {
    remove_kpkg_workflows(c(single, cleanup))
  }
  written <- c(written, os_written, lint_written)
  invisible(written[!is.na(written)])
}

# Removes the workflows written from a template of kpkg.r (first line
# `# Template kpkg.r`), which the workflows just written replace: both would
# run the same jobs. A workflow edited without this line is kept.
remove_kpkg_workflows <- function(targets) {
  for (target in targets) {
    path <- file.path(usethis::proj_get(), target)
    if (!file.exists(path)) {
      next
    }
    first <- readLines(path, n = 1, warn = FALSE)
    if (length(first) == 1 && startsWith(first, "# Template kpkg.r")) {
      file.remove(path)
      message("Removed ", target, " (replaced)")
    } else {
      message("Kept ", target, ", not from kpkg.r: remove it if it is replaced")
    }
  }
}

#' Add the Dockerfile of the CI image
#'
#' Writes a `Dockerfile` and its `.dockerignore`: the image of the CI,
#' built by the reusable workflow `r-image` of kpkg.r and given to
#' `r-check`, `r-coverage` and `r-pkgdown` (see `vignette("ci")`). The image
#' holds R, pandoc, the dependencies of `DESCRIPTION` (with `Suggests` and
#' `Config/Needs/website`) and the packages of the CI jobs (rcmdcheck, covr,
#' xml2, pkgdown): the jobs that run in it do not install them again. Keep
#' these lines when editing the file, e.g. to add system libraries.
#'
#' Also writes `.devcontainer/devcontainer.json`, which builds the same
#' image: VS Code, Positron or the `devcontainer` CLI open the package in
#' it, to run the checks of the CI before a push (#9).
#'
#' @param quarto Whether to install the Quarto CLI, for a package that
#'   renders books or presentations. The jobs on macOS and Windows install
#'   the same version, read from `ARG QUARTO_VERSION`.
#' @param quarto_version Version of Quarto, e.g. `"1.11.9"`. By default the
#'   latest release, read on quarto.org when the file is written: the
#'   version stays fixed in the file, so that the image and the runners
#'   keep the same one. Call `use_kpkg_docker(quarto = TRUE, overwrite =
#'   TRUE)` to move to the latest release.
#' @inheritParams use_kpkg_github
#' @return The paths of the files written, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_docker()
#' # A package with Quarto books
#' use_kpkg_docker(quarto = TRUE)
#' }
use_kpkg_docker <- function(quarto = FALSE, quarto_version = NULL,
                            overwrite = FALSE) {
  package <- desc::desc_get_field("Package", file = usethis::proj_get())

  # The Quarto block is a template of its own, inserted at `{{quarto}}`:
  # without Quarto, the placeholder drops its line
  quarto_block <- NULL
  if (quarto) {
    # Not %||%: base R only from 4.4.0
    if (is.null(quarto_version)) {
      quarto_version <- latest_quarto_version()
    }
    quarto_file <- fs::path_package("kpkg.r", "templates", "docker", "quarto")
    quarto_lines <- readLines(quarto_file, encoding = "UTF-8", warn = FALSE)
    quarto_lines <- fill_placeholders(
      quarto_lines, list(quarto_version = quarto_version)
    )
    quarto_block <- paste(quarto_lines, collapse = "\n")
  }

  usethis::use_build_ignore(c("Dockerfile", ".dockerignore", ".devcontainer"))
  written <- c(
    copy_template(
      "docker/Dockerfile", "Dockerfile",
      data = list(package = package, quarto = quarto_block),
      overwrite = overwrite
    ),
    copy_template("docker/dockerignore", ".dockerignore",
                  overwrite = overwrite),
    # No header: `#` is not a comment in JSON; the template has its own
    copy_template(
      "docker/devcontainer.json",
      file.path(".devcontainer", "devcontainer.json"),
      data = list(package = package), overwrite = overwrite, header = FALSE
    )
  )
  message(
    "Call `use_kpkg_github(overwrite = TRUE)` to run the CI in the image."
  )
  invisible(written[!is.na(written)])
}

# Latest release of Quarto, from the file behind the download page of
# quarto.org (field "version", e.g. "1.11.9")
latest_quarto_version <- function(
    url = "https://quarto.org/docs/download/_download.json") {
  json <- tryCatch(
    readLines(url, warn = FALSE),
    error = function(e) character(0),
    warning = function(w) character(0)
  )
  version <- regmatches(
    json, regexpr('"version": *"[0-9][0-9.]*"', json)
  )
  if (length(version) == 0) {
    stop(
      "Cannot read the latest version of Quarto from ", url,
      ": give `quarto_version`.",
      call. = FALSE
    )
  }
  sub('.*"([0-9.]+)"$', "\\1", version[1])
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
#'   `package`, e.g. `"github/pkgdown.yaml"`.
#' @param target Path of the file to write, relative to the project.
#' @param data Named list: each `{{name}}` placeholder is replaced by
#'   `data$name`; a line whose placeholder is missing from `data` is dropped.
#' @param header If `TRUE`, the first line of the file written is a comment
#'   giving the package, its version and the template, e.g.
#'   `# Template kpkg.r 0.4.0: github/pkgdown.yaml`.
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
