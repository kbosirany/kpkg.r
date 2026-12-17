#' Add the "Get started" vignette
#'
#' Writes the introductory vignette of the package with
#' [usethis::use_vignette()], titled "Get started with <package>", under
#' the name pkgdown links as "Get started" in the navbar: the package name
#' with its dots replaced by dashes, such as `vignettes/kplotly-r.Rmd` for
#' kplotly.r (#120). Neither `kplotly.Rmd` nor `kplotly.r.Rmd` would do:
#' pkgdown looks for `kplotly-r`, and usethis refuses dots in a vignette
#' name.
#'
#' An existing vignette of that name is kept.
#'
#' @return The path of the vignette, invisibly.
#' @export
#' @examples
#' \dontrun{
#' use_kpkg_vignette()
#' }
use_kpkg_vignette <- function() {
  project <- usethis::proj_get()
  package <- desc::desc_get_field("Package", file = project)
  name <- intro_vignette_name(package)
  path <- file.path("vignettes", paste0(name, ".Rmd"))

  if (file.exists(file.path(project, path))) {
    message("Kept ", path, ": it exists")
    return(invisible(path))
  }

  # use_vignette() opens the file in an interactive session: not wanted
  # in the middle of create_pkg()
  old <- options(rlang_interactive = FALSE)
  on.exit(options(old), add = TRUE)
  usethis::use_vignette(name, title = paste("Get started with", package))
  invisible(path)
}

# Name of the vignette that pkgdown takes as "Get started": the package
# name with "." replaced by "-" (pkgdown:::article_is_intro(), pkgdown
# 2.2.1). A test checks the rule against pkgdown.
intro_vignette_name <- function(package) {
  gsub(".", "-", package, fixed = TRUE)
}
