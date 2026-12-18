# Add the "Get started" vignette

Writes the introductory vignette of the package with
[`usethis::use_vignette()`](https://usethis.r-lib.org/reference/use_vignette.html),
titled "Get started with ", under the name pkgdown links as "Get
started" in the navbar: the package name with its dots replaced by
dashes, such as `vignettes/kplotly-r.Rmd` for kplotly.r (#120). Neither
`kplotly.Rmd` nor `kplotly.r.Rmd` would do: pkgdown looks for
`kplotly-r`, and usethis refuses dots in a vignette name.

## Usage

``` r
use_kpkg_vignette()
```

## Value

The path of the vignette, invisibly.

## Details

An existing vignette of that name is kept.

## Examples

``` r
if (FALSE) { # \dontrun{
use_kpkg_vignette()
} # }
```
