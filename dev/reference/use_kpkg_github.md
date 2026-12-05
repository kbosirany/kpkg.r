# Add the GitHub Actions workflows

Writes into `.github/workflows/` the workflows that call the reusable
workflows of [kworkflows](https://github.com/kbosirany/kworkflows), at
the tag that this version of kpkg.r pins:

## Usage

``` r
use_kpkg_github(
  workflows = c("R-CMD-check", "pkgdown", "test-coverage"),
  overwrite = FALSE
)
```

## Arguments

- workflows:

  Workflows to add.

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

## Value

The paths of the files written, invisibly.

## Details

- `R-CMD-check`: `R CMD check` on macOS, Windows and Ubuntu (R devel,
  release and oldrel-1), on pushes to `main` and `dev` and on pull
  requests.

- `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
  branch, the site of `main` at the root and the site of `dev` in
  `/dev`. It runs `dev/build_site.R` when the package has it, for
  example to render the Quarto reports with `quarto.r::build_site()`;
  the script writes the site in the folder `KPKG_DEST`. Else
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

- `test-coverage`: test coverage with covr, uploaded to Codecov (secret
  `CODECOV_TOKEN`), for the coverage badge of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md).

## See also

[`use_kpkg_gitlab()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_gitlab.md)
for the GitLab CI equivalent.

## Examples

``` r
if (FALSE) { # \dontrun{
use_kpkg_github()
# Update the workflows after updating kpkg.r
use_kpkg_github(overwrite = TRUE)
} # }
```
