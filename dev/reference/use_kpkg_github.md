# Add the GitHub Actions workflows

Writes into `.github/workflows/` the workflows that call the reusable
workflows of kpkg.r, in its own folder `.github/workflows/`, at the tag
of this version of kpkg.r (see
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)):

## Utilisation

``` r
use_kpkg_github(
  workflows = c("R-CMD-check", "pkgdown", "test-coverage", "lint"),
  overwrite = FALSE,
  image = file.exists(file.path(usethis::proj_get(), "Dockerfile"))
)
```

## Arguments

- workflows:

  Workflows to add (with `image = TRUE`, the jobs of `CI`).

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

- image:

  Whether the jobs run in the image of the `Dockerfile` of the package.
  By default, when the package has a `Dockerfile`.

## Valeur de retour

The paths of the files written, invisibly.

## Détails

- `R-CMD-check`: `R CMD check` with R release on Ubuntu, on pushes to
  `main` and `dev` and on pull requests. With it, `R-CMD-check-os`: the
  same on macOS and Windows, on pushes to `main` and `dev` only (or by
  hand), whose minutes cost more for rare failures (#39).

- `pkgdown`: builds the pkgdown site and deploys it on the `gh-pages`
  branch, the site of `main` at the root and the site of `dev` in
  `/dev`. It runs `dev/build_site.R` when the package has it, for
  example to render Quarto reports; the script writes the site in the
  folder `KPKG_DEST`. Else
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).

- `test-coverage`: test coverage with covr, uploaded to Codecov (secret
  `CODECOV_TOKEN`), for the coverage badge of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md).

- `lint`: actionlint checks the workflows themselves (syntax,
  expressions, inputs of the actions), on pushes to `main` and `dev` and
  on pull requests (#72).

With `image = TRUE`, these jobs go into one workflow, `CI`, as a
pipeline of GitLab: its job `image` builds the image of the `Dockerfile`
of the package once with the reusable workflow `r-image`, then the jobs
run in it: the image holds the dependencies, see
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).
One workflow, so that the image is built once by push (#32). The
workflows written before from the other templates of kpkg.r are removed,
and the other way round. `R-CMD-check-os` and `lint` stay apart: they do
not use the image. With the image, `image-cleanup` deletes each week
from ghcr.io the images of the deleted branches (#23).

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
