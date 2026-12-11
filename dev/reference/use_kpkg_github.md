# Add the GitHub Actions workflows

Writes into `.github/workflows/` the workflows that call the reusable
workflows of kpkg.r, in its own folder `.github/workflows/`, at the tag
of this version of kpkg.r (see
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)):

## Usage

``` r
use_kpkg_github(
  workflows = c("R-CMD-check", "pkgdown", "test-coverage"),
  overwrite = FALSE,
  image = file.exists(file.path(usethis::proj_get(), "Dockerfile"))
)
```

## Arguments

- workflows:

  Workflows to add.

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

- image:

  Whether the jobs run in the image of the `Dockerfile` of the package.
  By default, when the package has a `Dockerfile`.

## Value

The paths of the files written, invisibly.

## Details

- `R-CMD-check`: `R CMD check` with R release on macOS, Windows and
  Ubuntu, on pushes to `main` and `dev` and on pull requests.

- `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
  branch, the site of `main` at the root and the site of `dev` in
  `/dev`. It runs `dev/build_site.R` when the package has it, for
  example to render the Quarto reports with `quarto.r::build_site()`;
  the script writes the site in the folder `KPKG_DEST`. Else
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

- `test-coverage`: test coverage with covr, uploaded to Codecov (secret
  `CODECOV_TOKEN`), for the coverage badge of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md).

With `image = TRUE`, each workflow first builds the image of the
`Dockerfile` of the package with the reusable workflow `r-image`, then
runs its job in it (for `R-CMD-check`, Ubuntu only): the image holds the
dependencies, see
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).

## See also

`kpkg.r.inrae::use_kpkg_gitlab()` for the GitLab CI equivalent, on the
INRAE forge.

## Examples

``` r
if (FALSE) { # \dontrun{
use_kpkg_github()
# Update the workflows after updating kpkg.r
use_kpkg_github(overwrite = TRUE)
} # }
```
