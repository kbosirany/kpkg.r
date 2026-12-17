# Conventions de développement

Cette vignette décrit les conventions que
[`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
et les templates `use_kpkg_*()` supposent.

## Créer un package

``` r
library(kpkg.r)
create_pkg("~/projets/monpkg", title = "Do Something Useful")
```

Le package est créé en version `0.0.0.9000`, avec :

- l’auteur de
  [`kpkg_author()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_author.md)
  et la licence AGPL (\>= 3) ;
- roxygen2 (markdown), testthat (3e édition), `README.md`, `NEWS.md` ;
- un `.lintr` qui limite les lignes à 80 caractères
  (`lintr::lint_package()` pour vérifier) ;
- un `_pkgdown.yml` ;
- les workflows GitHub Actions. Le `.gitlab-ci.yml` est écrit par
  `kpkg.r.inrae::use_kpkg_gitlab()` (forge INRAE).

## Mettre à jour un package existant

Après une mise à jour de kpkg.r, les fichiers d’un package déjà créé se
mettent à jour avec les fonctions `use_kpkg_*()` (`overwrite = TRUE`
pour remplacer un fichier existant). La licence suit la même logique :

``` r
use_kpkg_license()
```

La licence passe de `MIT + file LICENSE` à `AGPL (>= 3)` : `DESCRIPTION`
et `LICENSE.md` sont mis à jour et le fichier `LICENSE` (année et
titulaire du copyright de la licence MIT) est supprimé. Une autre
licence n’est remplacée qu’avec `use_kpkg_license(overwrite = TRUE)` :
changer la licence d’un package est une décision de ses titulaires de
droits. Les mentions de l’ancienne licence dans le reste du package
(README, en-têtes) sont à vérifier à la main.

## Badges et couverture de tests

[`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
(nouveau package) et
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
(package existant, même sans `README.Rmd`) écrivent le bloc de badges du
README entre `<!-- badges: start -->` et `<!-- badges: end -->`. Les
badges dépendent des dépôts de l’URL de `DESCRIPTION` :

| Forge | Badges | Alimentés par |
|----|----|----|
| GitHub | `R-CMD-check` (ou `CI`), Codecov | workflows `R-CMD-check` et `test-coverage`, ou `CI` avec un `Dockerfile` |
| GitLab (tout autre hôte) | pipeline, coverage | jobs `check` et `coverage` du `.gitlab-ci.yml` |
| les deux | cycle de vie, licence | `lifecycle` et champ `License` |

``` r
# Package existant : ajouter la couverture et mettre à jour les badges
use_kpkg_github("test-coverage")
use_kpkg_badges()
```

Le badge de couverture n’est écrit que si la CI du package en calcule
une, ou s’il n’a pas encore de CI : relancer
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
après avoir ajouté la couverture. Un badge sans l’intégration
correspondante reste vide : le badge de couverture GitHub demande le
workflow `test-coverage` **et** le réglage manuel de Codecov ci-dessous.
Sur GitLab, aucun réglage n’est nécessaire : le job `coverage` publie le
pourcentage lu dans son journal.

Où les voir : en tête du README sur la forge, et dans la barre latérale
(« Statut de développement ») du site de `dev`, sous `/dev`. Le site de
`main`, à la racine, n’en montre aucun : pkgdown retire toujours les
badges du corps de la page et ne les affiche dans la barre latérale
qu’en mode `devel`
([`?pkgdown::build_home`](https://pkgdown.r-lib.org/reference/build_home.html),
« Dev badges »). C’est voulu : un site de version publiée ne décrit pas
l’état du développement (#63).

## Branches et versions

- `main` ne contient que des versions publiées (`0.1.0`, `0.1.1`, …).
- `dev` contient la version en développement, avec le suffixe `.9000`
  (`0.1.0.9000`). Tout nouveau travail part de `dev` et y revient par
  une pull request (GitHub) ou une merge request (GitLab).
- Le site pkgdown de `main` est publié à la racine, celui de `dev` dans
  `/dev` (mode de développement `auto` de pkgdown).

Les numéros de version se gèrent avec
[`usethis::use_version()`](https://usethis.r-lib.org/reference/use_version.html),
qui met à jour `DESCRIPTION` et `NEWS.md` :

``` r
usethis::use_version("patch") # 0.1.0.9000 -> 0.1.1
usethis::use_version("minor") # 0.1.0.9000 -> 0.2.0
usethis::use_version("dev")   # 0.1.1      -> 0.1.1.9000
```

## Publier une version

1.  Sur `dev`, `usethis::use_version("patch")` (ou `"minor"`,
    `"major"`), compléter `NEWS.md`, commit et push. Pour kpkg.r,
    `ci_versions` de `R/templates.R` doit donner le tag majeur de cette
    version (`vX`) : les workflows écrits par
    [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
    l’appellent, et un test le vérifie. Il ne change qu’avec une version
    majeure.
2.  Ouvrir une pull request `dev` -\> `main` et la fusionner avec
    **Create a merge commit** (jamais *squash* ni *rebase*, pour que
    `main` et `dev` gardent un historique commun).
3.  Sur GitHub, **Releases** \> **Draft a new release** : tag `vX.Y.Z`
    créé sur `main`, titre `kpkg.r X.Y.Z` (nom du package), notes
    reprises de `NEWS.md`, puis **Publish release**. La release ne
    relance pas la CI : la fusion dans `main` a déjà publié le site
    (#75).
4.  Sur `dev`, mettre `main` à jour localement puis
    `usethis::use_version("dev")`, commit et push.

## Réglages manuels côté GitHub

À faire une fois par dépôt, après le premier push du workflow pkgdown :

1.  **Settings** \> **Pages** \> **Build and deployment** : *Source* =
    **Deploy from a branch**, *Branch* = **gh-pages** et **/(root)**,
    puis **Save**. La branche `gh-pages` est créée par le premier
    passage du workflow pkgdown sur `main` ou `dev`. Après chaque
    déploiement, le job `pkgdown` de `CI` vérifie ce réglage et les
    branches, sans jamais échouer : un avertissement si Pages est
    désactivé ou si `dev` manque, une note si `main` manque (normal
    avant la première version). Il ne voit pas la source choisie
    (`gh-pages`, `/(root)`) : la lire demande la permission
    `pages: read`, que les packages n’accordent pas (#104).
2.  **Settings** \> **General** \> **Pull Requests** : garder **Allow
    merge commits** coché.
3.  Facultatif, **Settings** \> **Rules** \> **Rulesets** \> **New
    ruleset** \> **New branch ruleset** sur `main` (et `dev`) : *Require
    a pull request before merging* et *Require status checks to pass*
    (ajouter les jobs de `CI` ; pas ceux de `R-CMD-check-os`, qui ne
    tournent pas sur les pull requests : ils bloqueraient la fusion).
4.  Sur la page d’accueil du dépôt, roue dentée de **About** : cocher
    **Use your GitHub Pages website** pour afficher l’adresse du site.
5.  Couverture de tests (badge Codecov) : se connecter à
    <https://app.codecov.io> avec GitHub, ajouter le dépôt, puis copier
    son jeton dans **Settings** \> **Secrets and variables** \>
    **Actions** \> **New repository secret**, nom `CODECOV_TOKEN`. Tant
    que le secret manque, le job `test-coverage` échoue sur les push
    vers `main` et `dev` (mais pas sur les pull requests) et le badge
    reste vide.

## Réglages manuels côté GitLab

Le `.gitlab-ci.yml` fait le même travail sur une forge GitLab (par
exemple après import du dépôt GitHub). Il est écrit par
`kpkg.r.inrae::use_kpkg_gitlab()` et inclut les composants de
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae) par
`$CI_SERVER_FQDN` : il ne fonctionne donc que sur la forge INRAE, où ces
composants sont publiés. Leur README décrit les entrées et les jobs.

- le job `check` lance `R CMD check` avec R release, dans l’image Docker
  `rocker/r-ver` ; il demande donc un runner avec l’exécuteur Docker ;
- le job `pages` construit le site de la branche et reprend celui de
  l’autre branche (GitLab Pages ne garde que le dernier déploiement),
  puis le publie avec GitLab Pages, `main` à la racine et `dev` dans
  `/dev`.

Réglages à vérifier une fois par projet :

1.  **Settings** \> **CI/CD** \> **Runners** : un runner (partagé ou de
    groupe) doit être disponible pour le projet.
2.  **Deploy** \> **Pages** : l’adresse du site y apparaît après le
    premier passage du job `pages`. Elle est dans la variable
    `CI_PAGES_URL`, qu’un `dev/build_site.R` peut donner à pkgdown à la
    place de l’`url` de `_pkgdown.yml`.
3.  **Settings** \> **General** \> **Visibility, project features,
    permissions** \> **Pages** : choisir qui peut voir le site.
4.  **Settings** \> **Merge requests** \> **Merge method** : **Merge
    commit**.
