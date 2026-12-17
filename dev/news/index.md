# Changements

## kpkg.r (development version)

- Le workflow réutilisable `r-pkgdown` signale, après le déploiement, un
  site que personne ne sert : un avertissement si GitHub Pages est
  désactivé sur le dépôt ou si la branche `dev` manque, une note si
  `main` manque (avant la première version). Il n’échoue jamais et ne
  demande aucune permission de plus : les packages au tag `@v1` l’ont
  sans rien changer
  ([\#104](https://github.com/kbosirany/kpkg.r/issues/104)).

## kpkg.r 1.0.0

- Première version stable. Les workflows écrits par
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  appellent la CI partagée au tag majeur `@v1`, plus à la version exacte
  (`@v0.11.1`) : une version mineure ou corrective de kpkg.r atteint les
  packages sans les modifier ; seule une version majeure demande de
  réécrire leurs workflows. Le workflow `release-tag` déplace `vX` à
  chaque release `vX.Y.Z`. Un package passe à `@v1` une fois, par
  `use_kpkg_github(overwrite = TRUE)`
  ([\#99](https://github.com/kbosirany/kpkg.r/issues/99),
  [\#101](https://github.com/kbosirany/kpkg.r/issues/101)).

## kpkg.r 0.11.1

- Le commentaire du `_pkgdown.yml` écrit par
  [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md)
  nomme le job qui publie le site (`pkgdown` sur GitHub, `pages` sur
  GitLab) au lieu du workflow `pkgdown` et du `.gitlab-ci.yml`, que
  kpkg.r n’écrit plus
  ([\#96](https://github.com/kbosirany/kpkg.r/issues/96)).

## kpkg.r 0.11.0

- La CI part toujours du `Dockerfile` du package
  ([\#90](https://github.com/kbosirany/kpkg.r/issues/90)) :
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  écrit celui de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  quand il manque (sans jamais le remplacer), puis le seul workflow
  `CI`. Son argument `image` disparaît, avec les templates
  `R-CMD-check`, `pkgdown` et `test-coverage` ; un package qui les a
  encore les voit remplacés par `use_kpkg_github(overwrite = TRUE)`.
- Changement cassant pour qui appelle les workflows réutilisables :
  `r-coverage` et `r-pkgdown` exigent l’entrée `image` et n’ont plus de
  mode runner ; `r-coverage` perd son entrée `dockerfile`. `r-check`
  garde son mode runner pour macOS et Windows. `r-image` s’arrête avec
  un message clair sans `Dockerfile`.
- `r-image` donne l’image par son digest (`...@sha256:...`), plus par
  son tag : un push sur `dev` qui reconstruisait `:dev` pendant qu’une
  pull request démarrait pouvait lui laisser l’ancienne image, sans les
  nouvelles dépendances. Tous les jobs d’un run ont la même image
  ([\#91](https://github.com/kbosirany/kpkg.r/issues/91)).
- Le badge de check du README vise `CI`, même avant que
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  l’écrive ; `R-CMD-check` reste pour un package qui a encore ce
  workflow.

## kpkg.r 0.10.4

- L’image de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contient `git` : `codecov/codecov-action` s’arrêtait sans lui et le
  job `coverage` du workflow `CI` échouait. Réécrire le `Dockerfile` des
  packages existants avec `use_kpkg_docker(overwrite = TRUE)`
  ([\#86](https://github.com/kbosirany/kpkg.r/issues/86)).

## kpkg.r 0.10.3

- [`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  n’écrit plus de badge de couverture, qui restait vide, quand la CI du
  package n’en calcule pas : ni `test-coverage` ni `r-coverage` dans
  `CI` sur GitHub, ni `r-coverage` ni job `coverage` dans
  `.gitlab-ci.yml`. Sans CI encore, le badge reste
  ([\#81](https://github.com/kbosirany/kpkg.r/issues/81)).

## kpkg.r 0.10.2

- `r-pkgdown` ne pousse plus de force sur `gh-pages` : depuis 0.10.1,
  les déploiements de `main` et `dev` peuvent être simultanés, et le
  second effaçait le premier, avec un succès. Ils se rebasent désormais
  l’un sur l’autre
  ([\#78](https://github.com/kbosirany/kpkg.r/issues/78)).

## kpkg.r 0.10.1

- `r-pkgdown` déploie dans un groupe de concurrence par branche : le
  déploiement de `main` n’est plus annulé par celui de `dev` qui le suit
  (fin d’une release), ce qui laissait le site racine à l’ancienne
  version sans échec visible. Il ne déploie que depuis `main` et `dev` :
  un lancement à la main sur une autre branche écrasait le site racine.
  Les workflows `CI` et `pkgdown` ne se déclenchent plus sur une
  release, qui doublait la fusion dans `main` :
  `use_kpkg_github(overwrite = TRUE)`
  ([\#75](https://github.com/kbosirany/kpkg.r/issues/75)).

## kpkg.r 0.10.0

- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  écrit le workflow `lint` : actionlint vérifie les workflows du package
  à chaque push et pull request. À part de `CI`, il est écrit avec ou
  sans `Dockerfile`. Pour l’avoir dans un package existant :
  `use_kpkg_github("lint")`
  ([\#72](https://github.com/kbosirany/kpkg.r/issues/72)).
- Le `Dockerfile` de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  cite `kpkg.r#66` au lieu de `#66`, que GitHub liait à l’issue du
  package créé. Un test refuse ces renvois sans dépôt dans les templates
  ([\#70](https://github.com/kbosirany/kpkg.r/issues/70)).

## kpkg.r 0.9.1

- `r-pkgdown` ne publie plus `AGENTS.md` ni `CLAUDE.md`, les
  instructions des agents de code : ni page, ni entrée dans la recherche
  du site. Les pages déjà en ligne restent à supprimer une fois à la
  main dans `gh-pages`
  ([\#61](https://github.com/kbosirany/kpkg.r/issues/61)).
- L’image de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contient `curl` et `gpg` : `codecov/codecov-action` s’arrêtait sans
  eux et le job `coverage` du workflow `CI` échouait. Réécrire le
  `Dockerfile` des packages existants avec
  `use_kpkg_docker(overwrite = TRUE)`
  ([\#66](https://github.com/kbosirany/kpkg.r/issues/66)).
- [`vignette("workflow")`](https://kbosirany.github.io/kpkg.r/dev/articles/workflow.md)
  dit où voir les badges : README et site `/dev`. pkgdown ne les montre
  pas sur le site de `main`
  ([\#63](https://github.com/kbosirany/kpkg.r/issues/63)).

## kpkg.r 0.9.0

- L’image de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contient les packages de `Config/Needs/website`, comme l’annonçait
  l’aide. Sans eux, le site ne se construisait pas dans l’image, p. ex.
  avec un template pkgdown
  ([\#53](https://github.com/kbosirany/kpkg.r/issues/53)).
- Le `Dockerfile` de
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  ne réinstalle plus les dépendances quand seule la version du package
  change (release, retour en développement) : elles viennent du cache.
  Pour l’avoir dans un package : `use_kpkg_docker(overwrite = TRUE)`,
  avec `quarto = TRUE` et `quarto_version` s’il a Quarto
  ([\#50](https://github.com/kbosirany/kpkg.r/issues/50)).
- Les workflows réutilisables passent aux actions sur Node 24
  (`upload-artifact@v7`, `download-artifact@v8`, `docker/*` v4 et v7,
  `codecov-action@v7`) : GitHub retire Node 20 des runners
  ([\#48](https://github.com/kbosirany/kpkg.r/issues/48)).

## kpkg.r 0.8.0

- [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  écrit aussi `.devcontainer/devcontainer.json`, qui construit l’image
  du `Dockerfile` : VS Code, Positron ou la CLI `devcontainer` ouvrent
  le package dans l’image de la CI, pour la tester avant un push
  ([\#9](https://github.com/kbosirany/kpkg.r/issues/9)). kpkg.r a le
  sien.

## kpkg.r 0.7.0

- Cassant : `r-check` ne teste que R release ; son entrée `r` et le job
  des autres versions de R sur Ubuntu sont supprimés. Aucun modèle ne
  s’en servait, et le job ignoré s’affichait dans chaque pull request
  ([\#43](https://github.com/kbosirany/kpkg.r/issues/43)).
- Nouveau workflow réutilisable `r-image-cleanup` : supprime de ghcr.io
  les images des branches supprimées (et les versions sans tag laissées
  par une reconstruction), en gardant `main`, `dev`, les branches
  ouvertes et ce qu’elles référencent. Avec un `Dockerfile`,
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  écrit `image-cleanup`, qui l’appelle chaque semaine
  ([\#23](https://github.com/kbosirany/kpkg.r/issues/23)).
- `r-check` et `r-coverage` installent Quarto depuis son archive sur les
  runners, plus avec l’installeur de `quarto-actions/setup` : 3 s au
  lieu de 62 s sur macOS, 10 s au lieu de 39 s sur Windows
  ([\#22](https://github.com/kbosirany/kpkg.r/issues/22)).

## kpkg.r 0.6.0

- Cassant pour un package avec `Dockerfile` :
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  écrit un seul workflow, `CI`, comme un pipeline GitLab : le job
  `image` construit l’image une fois, puis check, couverture et site
  l’attendent. Avant, chaque workflow appelait `r-image` et l’image
  était construite trois fois par push
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32)). Les workflows
  `R-CMD-check`, `pkgdown` et `test-coverage` écrits avant par kpkg.r
  sont retirés ; le badge du README suit le workflow. Les statuts requis
  par les règles de branche sont à revoir (jobs de `CI`).
- `r-image` ne construit l’image que si `DESCRIPTION` ou le `Dockerfile`
  changent : sur `main` et `dev`, par rapport au push précédent (ou à la
  main, `workflow_dispatch`) ; dans une pull request, par rapport à la
  branche cible, dont elle reprend l’image sinon
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32)). Avant, `main`
  et `dev` la reconstruisaient à chaque run, et une pull request se
  comparait toujours à `dev`. Une nouvelle image de base ou un nouveau
  commit d’un remote ne la reconstruisent plus d’eux-mêmes : lancer `CI`
  à la main.
- Cassant : `R-CMD-check` (ou `CI`) ne teste plus qu’Ubuntu, à chaque
  push et pull request. macOS et Windows passent dans un workflow à
  part, `R-CMD-check-os`, lancé sur un push vers `main` ou `dev`, ou à
  la main : ils n’attendent plus l’image, et ne coûtent plus de minutes
  à chaque pull request
  ([\#39](https://github.com/kbosirany/kpkg.r/issues/39)). Leurs jobs ne
  doivent pas être des statuts requis sur les pull requests.
- CI de kpkg.r : un seul workflow `CI`, comme le modèle, avec le check
  Ubuntu et le site dans son image
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32),
  [\#35](https://github.com/kbosirany/kpkg.r/issues/35)) ; macOS et
  Windows dans `R-CMD-check-os`
  ([\#39](https://github.com/kbosirany/kpkg.r/issues/39)).

## kpkg.r 0.5.0

- Cassant : dans l’image du package (entrée `image`), `r-check`,
  `r-coverage` et `r-pkgdown` n’installent plus les dépendances :
  l’image les contient, avec rcmdcheck, covr, xml2 et pkgdown
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)). Environ 50 s
  de moins par job. Une image construite sans elles doit ajouter ces
  lignes avant de passer à cette version : voir
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).
- [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  écrit le `Dockerfile` de l’image de la CI et son `.dockerignore` ;
  `quarto = TRUE` y ajoute Quarto, à la dernière version lue sur
  quarto.org (ou `quarto_version`), fixée dans le fichier
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)).
- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  : avec un `Dockerfile` (`image = TRUE` par défaut dans ce cas), chaque
  workflow construit l’image avec `r-image` et y lance son job
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)).
- `r-pkgdown` a une entrée `rendered` (`false` par défaut) : les livres
  et présentations rendus avant, en parallèle, par des jobs du workflow
  appelant (artefacts `render-*`, par exemple `quarto-render` de
  kquarto.r) sont fusionnés dans le site, et `KPKG_RENDERED=true` dit à
  `dev/build_site.R` de ne pas les rendre à nouveau
  ([\#29](https://github.com/kbosirany/kpkg.r/issues/29)). Sans
  l’entrée, rien ne change.
- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  a un argument `git_url`, l’URL du dépôt sur une autre forge Git,
  ajoutée au champ `URL` : le README installe le package depuis elle
  (`pak::pak("git::<url>.git")`). Sans `github_owner` ni `git_url`, le
  README n’a plus de section Installation, au lieu d’un
  `pak::pak("<package>")` qui supposait le package sur CRAN. Le
  `NEWS.md` créé dit « Initial version. » et non « Initial CRAN
  submission. », et la description du README est coupée à 80 caractères
  ([\#26](https://github.com/kbosirany/kpkg.r/issues/26)).
- CI de kpkg.r : il construit sa propre image avec
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  et y lance le `R CMD check` Ubuntu de son workflow `R-CMD-check`,
  comme le modèle ; le workflow `test-image` est retiré.

## kpkg.r 0.4.0

- Cassant : la CI GitLab quitte kpkg.r pour kpkg.r.inrae (forge INRAE,
  [\#24](https://github.com/kbosirany/kpkg.r/issues/24)), qui ne garde
  que GitHub. `use_kpkg_gitlab()` et le template `gitlab/gitlab-ci.yml`
  sont retirés : utiliser `kpkg.r.inrae::use_kpkg_gitlab()`, dont le
  `.gitlab-ci.yml` appelle les mêmes composants (ceux de kci.inrae
  2.2.0) sans `check-devel`.
  [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  n’écrit plus que la CI GitHub (`ci = "github"` par défaut) ;
  `ci = "gitlab"` renvoie vers kpkg.r.inrae. Les badges GitLab de
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  restent.
- [`copy_template()`](https://kbosirany.github.io/kpkg.r/dev/reference/copy_template.md)
  est exportée, avec un argument `package` : un autre package copie ses
  propres templates de la même façon, et l’en-tête donne son nom et sa
  version (kpkg.r.inrae,
  [\#24](https://github.com/kbosirany/kpkg.r/issues/24)).

## kpkg.r 0.3.0

- Les workflows réutilisables GitHub (`r-check`, `r-coverage`,
  `r-pkgdown`, `r-image`) sont dans kpkg.r, et non plus dans
  `kbosirany/kworkflows` (repris de sa version 1.3.0,
  [\#17](https://github.com/kbosirany/kpkg.r/issues/17)). Ils sont
  appelés au tag de kpkg.r : une version de kpkg.r est aussi une version
  de sa CI. Nouvelle vignette
  [`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md).

- L’intégration continue n’est plus copiée dans chaque package, elle est
  appelée ([\#10](https://github.com/kbosirany/kpkg.r/issues/10)).
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  écrit des workflows qui appellent les workflows réutilisables de
  kpkg.r ([\#17](https://github.com/kbosirany/kpkg.r/issues/17)) ;
  `use_kpkg_gitlab()` écrit un `.gitlab-ci.yml` qui inclut les
  composants de `kci.inrae` (`2.2.0`, forge INRAE). Pour passer un
  package existant : `use_kpkg_github(overwrite = TRUE)` ou
  `use_kpkg_gitlab(overwrite = TRUE)`.

- `R-CMD-check` (GitHub) ne teste plus que R release, sur macOS, Windows
  et Ubuntu : ni R devel, dont le job durait plus de 7 minutes, ni R
  oldrel-1. Un package dont le `Dockerfile` déclare `ARG QUARTO_VERSION`
  a la même version de Quarto sur tous les systèmes
  ([\#13](https://github.com/kbosirany/kpkg.r/issues/13)).

- Cassant : `use_kpkg_site_scripts()` et les templates
  `dev/build_site.R` et `dev/render_reports.R` sont retirés
  ([\#10](https://github.com/kbosirany/kpkg.r/issues/10)). Les fonctions
  sont dans quarto.r : chaque package qui a des rapports écrit son
  `dev/build_site.R`, qui appelle `quarto.r::build_site()` et écrit le
  site dans `KPKG_DEST`. Sans ce script, la CI lance
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
  Les scripts déjà copiés dans un package continuent de fonctionner.

- Template `gitlab/gitlab-ci.yml` : le job `check` ne teste plus que la
  version publiée de R sur toutes les branches. R-devel est dans un job
  `check-devel` (lent : sans binaires, les paquets sont compilés), qui
  ne tourne que sur `dev` et `main` et ne bloque pas le pipeline
  (`allow_failure`). Le job `coverage` est inchangé.

## kpkg.r 0.2.0

- `dev/render_reports.R` installe, en CI, les paquets utilisés par le
  code des rapports ([`library()`](https://rdrr.io/r/base/library.html),
  [`require()`](https://rdrr.io/r/base/library.html), `pkg::`) qui ne
  sont pas installés ; hors CI, il avertit seulement. Plus besoin de les
  déclarer dans `Suggests` pour que le job `pages` rende les rapports.

- [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  ajoute un `README.Rmd` (et `README.md`) avec les badges principaux, et
  [`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  met à jour le bloc de badges d’un README existant : pipeline ou
  `R-CMD-check`, couverture de tests, cycle de vie et licence, selon les
  dépôts GitHub et GitLab de l’URL de `DESCRIPTION`.
  [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  ajoute le README.

- Couverture de tests avec covr : workflow GitHub `test-coverage`
  (Codecov) et job GitLab `coverage` (badge `coverage.svg` de GitLab).

- `use_kpkg_site_scripts()` ajoute `dev/build_site.R` et
  `dev/render_reports.R` : le site pkgdown est construit, puis les
  livres Quarto de `reports/` sont rendus dans `<site>/reports/<livre>/`
  (chemin absolu) avec l’entrée `Reports [fr]` dans la navbar. Cela
  corrige les liens vers les rapports qui donnaient une erreur 404 sur
  le site du package.

- Le workflow GitHub `pkgdown` et le job GitLab `pages` lancent
  `dev/build_site.R` (et installent le CLI Quarto et le package quarto
  quand `reports/` contient un livre).
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md),
  `use_kpkg_gitlab()` et
  [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md)
  ajoutent les scripts.

- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  utilise maintenant la licence AGPL (\>= 3) au lieu de MIT :
  `License: AGPL (>= 3)` et `LICENSE.md` (plus de fichier `LICENSE`).

- Nouvelle fonction
  [`use_kpkg_license()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_license.md)
  : applique la licence AGPL (\>= 3) à un package existant, par exemple
  créé avec une version antérieure de kpkg.r (licence MIT). Elle ne
  remplace que les licences posées par kpkg.r (`MIT + file LICENSE` ou
  le texte provisoire de usethis) sauf avec `overwrite = TRUE`.

- kpkg.r passe lui-même sous licence AGPL (\>= 3).

- La vignette `workflow` décrit les badges (GitHub et GitLab), la
  couverture de tests et le réglage manuel de Codecov.

## kpkg.r 0.1.0

- Première version.
- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  crée un package avec l’auteur de
  [`kpkg_author()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_author.md),
  la licence MIT, roxygen2, testthat (3e édition), `README.md`,
  `NEWS.md`, un `.lintr` et un `_pkgdown.yml`, et ajoute l’intégration
  continue GitHub et/ou GitLab.
- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  et `use_kpkg_gitlab()` ajoutent des templates d’intégration continue
  versionnés : `R CMD check` et site pkgdown (branche `main` à la
  racine, branche `dev` dans `/dev`).
- [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md),
  [`use_kpkg_lintr()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_lintr.md)
  et
  [`kpkg_templates()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_templates.md).
