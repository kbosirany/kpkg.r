# Development conventions

This vignette describes the conventions that
[`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
and the `use_kpkg_*()` templates assume.

## Create a package

``` r
library(kpkg.r)
create_pkg("~/projects/mypkg", title = "Do Something Useful")
```

The package is created at version `0.0.0.9000`, with:

- the author from
  [`kpkg_author()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_author.md)
  and the AGPL (\>= 3) license;
- roxygen2 (markdown), testthat (3rd edition), `README.md`, `NEWS.md`;
- a `.lintr` that limits lines to 80 characters (`lintr::lint_package()`
  to check);
- a `_pkgdown.yml`;
- the GitHub Actions workflows. The `.gitlab-ci.yml` is written by
  `kpkg.r.inrae::use_kpkg_gitlab()` (INRAE forge).

## Update an existing package

After an update of kpkg.r, the files of an already created package are
updated with the `use_kpkg_*()` functions (`overwrite = TRUE` to replace
an existing file). The license follows the same logic:

``` r
use_kpkg_license()
```

The license moves from `MIT + file LICENSE` to `AGPL (>= 3)`:
`DESCRIPTION` and `LICENSE.md` are updated, and the `LICENSE` file (year
and copyright holder of the MIT license) is deleted. Another license is
replaced only with `use_kpkg_license(overwrite = TRUE)`: changing the
license of a package is a decision of its rights holders. Mentions of
the former license elsewhere in the package (README, headers) must be
checked by hand.

## Badges and test coverage

[`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
(new package) and
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
(existing package, even without `README.Rmd`) write the README badge
block between `<!-- badges: start -->` and `<!-- badges: end -->`. The
badges depend on the repositories in the URL of `DESCRIPTION`:

| Forge | Badges | Fed by |
|----|----|----|
| GitHub | `R-CMD-check` (or `CI`), Codecov | `R-CMD-check` and `test-coverage` workflows, or `CI` with a `Dockerfile` |
| GitLab (any other host) | pipeline, coverage | `check` and `coverage` jobs of `.gitlab-ci.yml` |
| both | lifecycle, license | `lifecycle` and the `License` field |

``` r
# Existing package: add coverage and update the badges
use_kpkg_github("test-coverage")
use_kpkg_badges()
```

The coverage badge is written only if the package’s CI computes one, or
if it has no CI yet: run
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
again after adding coverage. A badge without the matching integration
stays empty: the GitHub coverage badge requires the `test-coverage`
workflow **and** the manual Codecov setting below. On GitLab, no setting
is needed: the `coverage` job publishes the percentage read from its
log.

Where to see them: at the top of the README on the forge, and in the
sidebar (“Development status”) of the `dev` site, under `/dev`. The
`main` site, at the root, shows none: pkgdown always removes the badges
from the page body and shows them in the sidebar only in `devel` mode
([`?pkgdown::build_home`](https://pkgdown.r-lib.org/reference/build_home.html),
“Dev badges”). This is intended: the site of a released version does not
describe the state of development (#63).

## Branches and versions

- `main` holds only released versions (`0.1.0`, `0.1.1`, …).
- `dev` holds the development version, with the `.9000` suffix
  (`0.1.0.9000`). All new work starts from `dev` and returns to it
  through a pull request (GitHub) or a merge request (GitLab).
- The pkgdown site of `main` is published at the root, that of `dev` in
  `/dev` (pkgdown’s `auto` development mode).

Version numbers are managed with
[`usethis::use_version()`](https://usethis.r-lib.org/reference/use_version.html),
which updates `DESCRIPTION` and `NEWS.md`:

``` r
usethis::use_version("patch") # 0.1.0.9000 -> 0.1.1
usethis::use_version("minor") # 0.1.0.9000 -> 0.2.0
usethis::use_version("dev")   # 0.1.1      -> 0.1.1.9000
```

## Release a version

1.  On `dev`, `usethis::use_version("patch")` (or `"minor"`, `"major"`),
    complete `NEWS.md`, commit and push. For kpkg.r, `ci_versions` in
    `R/templates.R` must give the major tag of this version (`vX`): the
    workflows written by
    [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
    call it, and a test checks it. It changes only with a major version.
2.  Open a pull request `dev` -\> `main` and merge it with **Create a
    merge commit** (never *squash* or *rebase*, so that `main` and `dev`
    keep a common history).
3.  On GitHub, **Releases** \> **Draft a new release**: tag `vX.Y.Z`
    created on `main`, title `kpkg.r X.Y.Z` (package name), notes taken
    from `NEWS.md`, then **Publish release**. The release does not rerun
    the CI: the merge into `main` already published the site (#75).
4.  On `dev`, update `main` locally then `usethis::use_version("dev")`,
    commit and push.

## Manual settings on GitHub

To do once per repository, after the first push of the pkgdown workflow:

1.  **Settings** \> **Pages** \> **Build and deployment**: *Source* =
    **Deploy from a branch**, *Branch* = **gh-pages** and **/(root)**,
    then **Save**. The `gh-pages` branch is created by the first run of
    the pkgdown workflow on `main` or `dev`. After each deployment, the
    `pkgdown` job of `CI` checks this setting and the branches, without
    ever failing: a warning if Pages is disabled or if `dev` is missing,
    a notice if `main` is missing (normal before the first version). It
    does not see the chosen source (`gh-pages`, `/(root)`): reading it
    requires the `pages: read` permission, which packages do not grant
    (#104).
2.  **Settings** \> **General** \> **Pull Requests**: keep **Allow merge
    commits** checked.
3.  Optional, **Settings** \> **Rules** \> **Rulesets** \> **New
    ruleset** \> **New branch ruleset** on `main` (and `dev`): *Require
    a pull request before merging* and *Require status checks to pass*
    (add the jobs of `CI`; not those of `R-CMD-check-os`, which do not
    run on pull requests: they would block the merge).
4.  On the repository home page, gear of **About**: check **Use your
    GitHub Pages website** to show the site address.
5.  Test coverage (Codecov badge): sign in to <https://app.codecov.io>
    with GitHub, add the repository, then copy its token into
    **Settings** \> **Secrets and variables** \> **Actions** \> **New
    repository secret**, name `CODECOV_TOKEN`. While the secret is
    missing, the `test-coverage` job fails on pushes to `main` and `dev`
    (but not on pull requests) and the badge stays empty.

## Manual settings on GitLab

The `.gitlab-ci.yml` does the same work on a GitLab forge (for example
after importing the GitHub repository). It is written by
`kpkg.r.inrae::use_kpkg_gitlab()` and includes the components of
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae)
through `$CI_SERVER_FQDN`: it therefore works only on the INRAE forge,
where these components are published. Their README describes the inputs
and the jobs.

- the `check` job runs `R CMD check` with R release, in the
  `rocker/r-ver` Docker image; it therefore needs a runner with the
  Docker executor;
- the `pages` job builds the site of the branch and takes over that of
  the other branch (GitLab Pages keeps only the latest deployment), then
  publishes it with GitLab Pages, `main` at the root and `dev` in
  `/dev`.

Settings to check once per project:

1.  **Settings** \> **CI/CD** \> **Runners**: a runner (shared or group)
    must be available for the project.
2.  **Deploy** \> **Pages**: the site address appears there after the
    first run of the `pages` job. It is in the `CI_PAGES_URL` variable,
    which a `dev/build_site.R` can give to pkgdown instead of the `url`
    of `_pkgdown.yml`.
3.  **Settings** \> **General** \> **Visibility, project features,
    permissions** \> **Pages**: choose who can see the site.
4.  **Settings** \> **Merge requests** \> **Merge method**: **Merge
    commit**.
