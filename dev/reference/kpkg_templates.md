# Templates shipped with kpkg.r

Lists the files that the `use_kpkg_*()` functions copy into a package.
The templates are versioned with kpkg.r: every copied CI file starts
with a comment giving the kpkg.r version it comes from, so updating
kpkg.r then calling the `use_kpkg_*()` function again with
`overwrite = TRUE` updates the file.

## Utilisation

``` r
kpkg_templates()
```

## Valeur de retour

A data frame with the columns `template` (path in the `templates` folder
of the installed package), `target` (path in the package created) and
`fun` (function that copies it).

## Exemples

``` r
kpkg_templates()
#>                      template                                target
#> 1           docker/Dockerfile                            Dockerfile
#> 2         docker/dockerignore                         .dockerignore
#> 3    docker/devcontainer.json       .devcontainer/devcontainer.json
#> 4              github/CI.yaml             .github/workflows/CI.yaml
#> 5     github/R-CMD-check.yaml    .github/workflows/R-CMD-check.yaml
#> 6  github/R-CMD-check-os.yaml .github/workflows/R-CMD-check-os.yaml
#> 7   github/image-cleanup.yaml  .github/workflows/image-cleanup.yaml
#> 8         github/pkgdown.yaml        .github/workflows/pkgdown.yaml
#> 9   github/test-coverage.yaml  .github/workflows/test-coverage.yaml
#> 10       project/_pkgdown.yml                          _pkgdown.yml
#> 11         project/README.Rmd                            README.Rmd
#> 12              project/lintr                                .lintr
#>                 fun
#> 1   use_kpkg_docker
#> 2   use_kpkg_docker
#> 3   use_kpkg_docker
#> 4   use_kpkg_github
#> 5   use_kpkg_github
#> 6   use_kpkg_github
#> 7   use_kpkg_github
#> 8   use_kpkg_github
#> 9   use_kpkg_github
#> 10 use_kpkg_pkgdown
#> 11  use_kpkg_readme
#> 12   use_kpkg_lintr
```
