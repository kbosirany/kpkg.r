# kpkg.r

Site : <https://kbosirany.github.io/kpkg.r/> (version en développement :
[/dev](https://kbosirany.github.io/kpkg.r/dev/))

Un compagnon personnel de [usethis](https://usethis.r-lib.org) : créer
des packages R avec mes conventions (auteur, licence AGPL, roxygen2,
testthat, lignes de 80 caractères) et brancher l’intégration continue
partagée : les workflows réutilisables de kpkg.r lui-même sur GitHub
([`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)).
La CI GitLab est dans
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae) (forge
INRAE).

## Installation

``` r
# install.packages("pak")
pak::pak("kbosirany/kpkg.r")
```

## Utilisation

``` r
library(kpkg.r)

# Nouveau package : DESCRIPTION, licence AGPL, tests, README, NEWS,
# .lintr, _pkgdown.yml, workflows GitHub
create_pkg("~/projets/monpkg", title = "Do Something Useful")

# Package hébergé uniquement sur une forge GitLab
create_pkg(
  "~/projets/monpkg", github_owner = NULL, ci = character(),
  git_url = "https://forge.inrae.fr/mon.groupe/monpkg"
)

# Dans un package existant
use_kpkg_github()   # .github/workflows/ : CI dans l'image du Dockerfile
use_kpkg_pkgdown()  # _pkgdown.yml (site main à la racine, dev dans /dev)
use_kpkg_lintr()    # .lintr, lignes de 80 caractères au plus
use_kpkg_docker()   # Dockerfile seul (use_kpkg_github() l'écrit s'il manque)
use_kpkg_license()  # licence AGPL (>= 3) : DESCRIPTION et LICENSE.md
use_kpkg_readme()   # README.Rmd avec badges (pipeline, couverture, ...)
use_kpkg_badges()   # met à jour les badges d'un README existant
# Mettre à jour les fichiers après une mise à jour de kpkg.r
use_kpkg_github(overwrite = TRUE)

# Package créé avec une version antérieure (licence MIT) : passer à l'AGPL
use_kpkg_license()
```

Chaque fichier d’intégration continue copié commence par la version de
kpkg.r dont il provient (`# Template kpkg.r 1.0.0: ...`). Les workflows
copiés appellent la CI partagée au tag majeur de cette version (`@v1`),
qui suit la dernière release de kpkg.r : une version mineure ou
corrective atteint le package sans réécrire ses fichiers, une version
majeure demande `use_kpkg_github(overwrite = TRUE)` (voir
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)).
[`kpkg_templates()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_templates.md)
liste les templates disponibles.

Le site pkgdown est construit par `dev/build_site.R` quand le package en
a un, sinon par
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html)
(voir
[`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md)).

L’auteur par défaut est donné par
[`kpkg_author()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_author.md)
; pour en utiliser un autre, définir l’option `kpkg.r.author` (par
exemple dans `.Rprofile`) :

``` r
options(
  kpkg.r.author = person("Jane", "Doe", role = c("aut", "cre")),
  kpkg.r.github_owner = "janedoe"
)
```

Les conventions de branches, de versions et de publication sont décrites
dans
[`vignette("workflow", package = "kpkg.r")`](https://kbosirany.github.io/kpkg.r/dev/articles/workflow.md).
