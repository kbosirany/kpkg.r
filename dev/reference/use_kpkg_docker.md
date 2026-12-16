# Add the Dockerfile of the CI image

Writes a `Dockerfile` and its `.dockerignore`: the image of the CI,
built by the reusable workflow `r-image` of kpkg.r and given to
`r-check`, `r-coverage` and `r-pkgdown` (see
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)).
The image holds R, pandoc, the dependencies of `DESCRIPTION` (with
`Suggests` and `Config/Needs/website`) and the packages of the CI jobs
(rcmdcheck, covr, xml2, pkgdown): the jobs that run in it do not install
them again. Keep these lines when editing the file, e.g. to add system
libraries.
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
calls it when the package has no `Dockerfile`: the CI works from it
(#90).

## Utilisation

``` r
use_kpkg_docker(quarto = FALSE, quarto_version = NULL, overwrite = FALSE)
```

## Arguments

- quarto:

  Whether to install the Quarto CLI, for a package that renders books or
  presentations. The jobs on macOS and Windows install the same version,
  read from `ARG QUARTO_VERSION`.

- quarto_version:

  Version of Quarto, e.g. `"1.11.9"`. By default the latest release,
  read on quarto.org when the file is written: the version stays fixed
  in the file, so that the image and the runners keep the same one. Call
  `use_kpkg_docker(quarto = TRUE, overwrite = TRUE)` to move to the
  latest release.

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

## Valeur de retour

The paths of the files written, invisibly.

## Détails

Also writes `.devcontainer/devcontainer.json`, which builds the same
image: VS Code, Positron or the `devcontainer` CLI open the package in
it, to run the checks of the CI before a push (#9).

## Exemples

``` r
if (FALSE) { # \dontrun{
use_kpkg_docker()
# A package with Quarto books
use_kpkg_docker(quarto = TRUE)
} # }
```
