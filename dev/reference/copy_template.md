# Copy a template into the active project

Copies a file of the `templates` folder of an installed package into the
active project (see
[`usethis::proj_get()`](https://usethis.r-lib.org/reference/proj_utils.html)).
It is the function behind the `use_kpkg_*()` functions, exported for the
packages that ship templates of their own in the same way, such as
kpkg.r.inrae (#24).

## Utilisation

``` r
copy_template(
  template,
  target,
  data = list(),
  overwrite = FALSE,
  header = TRUE,
  package = "kpkg.r"
)
```

## Arguments

- template:

  Path of the template in the `templates` folder of `package`, e.g.
  `"github/pkgdown.yaml"`.

- target:

  Path of the file to write, relative to the project.

- data:

  Named list: each `{{name}}` placeholder is replaced by `data$name`; a
  line whose placeholder is missing from `data` is dropped.

- overwrite:

  Whether to replace existing files, e.g. to update them to the
  templates of the installed kpkg.r version.

- header:

  If `TRUE`, the first line of the file written is a comment giving the
  package, its version and the template, e.g.
  `# Template kpkg.r 0.4.0: github/pkgdown.yaml`.

- package:

  Package whose `templates` folder holds `template`.

## Valeur de retour

The path of the file written, or `NA` if the file exists and `overwrite`
is `FALSE`.

## Détails

Unlike
[`usethis::use_template()`](https://usethis.r-lib.org/reference/use_template.html),
a `{{name}}` placeholder whose value is `NULL` drops its line (and the
blank line after it), and `${{ }}` of GitHub Actions is left as is.

## Exemples

``` r
if (FALSE) { # \dontrun{
copy_template("project/lintr", ".lintr", header = FALSE)
} # }
```
