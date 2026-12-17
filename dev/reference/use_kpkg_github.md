# Add the GitHub Actions workflows

Writes into `.github/workflows/` the workflows that call the reusable
workflows of kpkg.r, in its own folder `.github/workflows/`, at the
major tag of this version of kpkg.r, such as `v1`, which follows its
latest release (see
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)).

## Utilisation

``` r
use_kpkg_github(
  workflows = c("R-CMD-check", "pkgdown", "test-coverage", "lint"),
  overwrite = FALSE
)
```

## Arguments

- workflows:

  Workflows to add: the jobs of `CI`, and `lint`.

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

## Valeur de retour

The paths of the files written, invisibly.

## Détails

The CI works from the `Dockerfile` of the package (#90): written by
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
when the package has none, kept otherwise, even with `overwrite = TRUE`
(to replace it: `use_kpkg_docker(overwrite = TRUE)`). One workflow,
`CI`, as a pipeline of GitLab: its job `image` builds the image of the
`Dockerfile` once with the reusable workflow `r-image` (#32), then the
jobs asked for run in it, without installing the dependencies:

- `R-CMD-check`: `R CMD check` with R release on Ubuntu, on pushes to
  `main` and `dev` and on pull requests. With it, `R-CMD-check-os`: the
  same on macOS and Windows, on the runners, on pushes to `main` and
  `dev` only (or by hand), whose minutes cost more for rare failures
  (#39).

- `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
  branch, the site of `main` at the root and the site of `dev` in
  `/dev`. It runs `dev/build_site.R` when the package has it, for
  example to render Quarto reports; the script writes the site in the
  folder `KPKG_DEST`. Else
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

- `test-coverage`: test coverage with covr, uploaded to Codecov (secret
  `CODECOV_TOKEN`), for the coverage badge of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md).

`image-cleanup` deletes each week from ghcr.io the images of the deleted
branches (#23). Apart from `CI`, without the image: `R-CMD-check-os`,
and `lint`, where actionlint checks the workflows themselves (syntax,
expressions, inputs of the actions), on pushes to `main` and `dev` and
on pull requests (#72). `lint` alone writes no `Dockerfile`.

The workflows `R-CMD-check`, `pkgdown` and `test-coverage` that older
versions of kpkg.r wrote for a package without `Dockerfile` are removed
when `CI` is written.

## Voir également

`kpkg.r.inrae::use_kpkg_gitlab()` for the GitLab CI equivalent, on the
INRAE forge.

## Exemples

``` r
if (FALSE) { # \dontrun{
use_kpkg_github()
# Update the workflows after updating kpkg.r
use_kpkg_github(overwrite = TRUE)
} # }
```
