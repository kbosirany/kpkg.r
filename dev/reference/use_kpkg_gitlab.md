# Add the GitLab CI configuration

Writes a `.gitlab-ci.yml` that includes the CI/CD components of
[kci.inrae](https://forge.inrae.fr/kevin.orlando/kci.inrae) (forge
INRAE), at the version that this version of kpkg.r pins. It is the
GitLab CI equivalent of the workflows of
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md):

## Usage

``` r
use_kpkg_gitlab(overwrite = FALSE)
```

## Arguments

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

## Value

The path of the file written, invisibly.

## Details

- `check`: `R CMD check` with R release, on every branch, and
  `check-devel` with R devel, on `main` and `dev` without blocking the
  pipeline.

- `coverage`: test coverage with covr. GitLab reads the percentage in
  the log for the coverage badge of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md).

- `pages`: pkgdown site with GitLab Pages, the site of `main` at the
  root and the site of `dev` in `/dev`. It runs `dev/build_site.R` when
  the package has it (folder of the site: `KPKG_DEST`), else
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

The reports and presentations are rendered by the component
`quarto-render` of
[quarto.r](https://forge.inrae.fr/umr-g-eau/quarto.r), to add by hand
(see its README).

## Examples

``` r
if (FALSE) { # \dontrun{
use_kpkg_gitlab()
} # }
```
