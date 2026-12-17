
<!-- README.md is generated from README.Rmd. Please edit that file,
then run devtools::build_readme(). -->

# kpkg.r

<!-- badges: start -->

[![CI](https://github.com/kbosirany/kpkg.r/actions/workflows/CI.yaml/badge.svg)](https://github.com/kbosirany/kpkg.r/actions/workflows/CI.yaml)
[![Codecov test
coverage](https://codecov.io/gh/kbosirany/kpkg.r/graph/badge.svg)](https://app.codecov.io/gh/kbosirany/kpkg.r)
[![Lifecycle:
experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
[![License: AGPL
v3](https://img.shields.io/badge/License-AGPL_v3-blue.svg)](https://www.gnu.org/licenses/agpl-3.0)

<!-- badges: end -->

Site: <https://kbosirany.github.io/kpkg.r/> (development version:
[/dev](https://kbosirany.github.io/kpkg.r/dev/))

A personal companion to [usethis](https://usethis.r-lib.org): create R
packages with my conventions (author, AGPL license, roxygen2, testthat,
80-character lines) and plug in the shared continuous integration: the
reusable workflows of kpkg.r itself on GitHub (`vignette("ci")`). The
GitLab CI lives in
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae) (INRAE
forge).

## Installation

``` r
# install.packages("pak")
pak::pak("kbosirany/kpkg.r")
```

## Usage

``` r
library(kpkg.r)

# New package: DESCRIPTION, AGPL license, tests, README, NEWS,
# .lintr, _pkgdown.yml, Get started vignette, GitHub workflows
create_pkg("~/projects/mypkg", title = "Do Something Useful")

# Package hosted only on a GitLab forge
create_pkg(
  "~/projects/mypkg", github_owner = NULL, ci = character(),
  git_url = "https://forge.inrae.fr/my.group/mypkg"
)

# In an existing package
use_kpkg_github()   # .github/workflows/: CI in the Dockerfile's image
use_kpkg_pkgdown()  # _pkgdown.yml (main site at the root, dev in /dev)
use_kpkg_lintr()    # .lintr, lines of 80 characters at most
use_kpkg_vignette() # Get started vignette, named for pkgdown (mypkg.Rmd)
use_kpkg_docker()   # Dockerfile alone (use_kpkg_github() writes it if missing)
use_kpkg_license()  # AGPL (>= 3) license: DESCRIPTION and LICENSE.md
use_kpkg_readme()   # README.Rmd with badges (pipeline, coverage, ...)
use_kpkg_badges()   # updates the badges of an existing README
# Update the files after an update of kpkg.r
use_kpkg_github(overwrite = TRUE)

# Package created with an earlier version (MIT license): move to the AGPL
use_kpkg_license()
```

Each copied continuous integration file starts with the version of
kpkg.r it comes from (`# Template kpkg.r 1.0.0: ...`). The copied
workflows call the shared CI at the major tag of that version (`@v1`),
which follows the latest release of kpkg.r: a minor or patch version
reaches the package without rewriting its files, a major version
requires `use_kpkg_github(overwrite = TRUE)` (see `vignette("ci")`).
`kpkg_templates()` lists the available templates.

The pkgdown site is built by `dev/build_site.R` when the package has
one, otherwise by `pkgdown::build_site()` (see `vignette("ci")`).

The default author is given by `kpkg_author()`; to use another one, set
the option `kpkg.r.author` (for example in `.Rprofile`):

``` r
options(
  kpkg.r.author = person("Jane", "Doe", role = c("aut", "cre")),
  kpkg.r.github_owner = "janedoe"
)
```

The conventions for branches, versions and releases are described in
`vignette("workflow", package = "kpkg.r")`.
