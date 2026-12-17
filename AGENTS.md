# kpkg.r : contexte du projet

Ce que le code et git ne disent pas : le but, les décisions en vigueur. Mettre
ce fichier à jour dans la même PR que le changement : remplacer la ligne
périmée, dater, citer l'issue. L'historique va dans `NEWS.md` et les issues.

## But

Un compagnon personnel de usethis : créer un package R avec mes conventions
(auteur, AGPL, roxygen2, testthat, `.lintr`, README et badges,
`_pkgdown.yml`) et brancher l'intégration continue partagée.

Test d'un ajout : sert-il à créer ou configurer un package ? La CI vit
dans le package qui écrit les fichiers qui l'appellent : les workflows
GitHub dans `.github/workflows/` de kpkg.r, les composants GitLab et
`use_kpkg_gitlab()` dans `kpkg.r.inrae` (forge INRAE, #24). Le rendu des
rapports n'a pas sa place ici.

Attributs de qualité, par ordre (proposés le 2026-12-05, **à valider**) :
simplicité de maintenance, une seule source par fonction, stabilité pour
les packages créés.

## Workflow

Issue, branche depuis `dev`, PR vers `dev` ; `dev` va vers `main` pour une
release (voir `vignette("workflow")`). Labels : ceux de GitHub par défaut.

## Décisions en vigueur

- 2026-12-05 (#10) : la CI n'est plus copiée, elle est appelée au tag
  donné par `ci_versions` (`R/templates.R`), majeur depuis #99.
- 2026-12-11 (#17, remplace le dépôt dédié `kbosirany/kworkflows` du
  2026-12-05) : trop de dépôts. Les workflows réutilisables GitHub sont
  dans `.github/workflows/` de kpkg.r, appelés au tag de kpkg.r. kpkg.r
  les teste sur lui-même au même commit (`uses: ./...`). Compromis
  accepté : un seul numéro de version pour les fonctions R et la CI.
- 2026-12-17 (#99, remplace le tag exact de #10 et #17) : les packages
  appellent la CI au tag majeur mobile `vX` (`ci_versions[["kpkg"]]`, un
  test le vérifie sur une version publiée), que `release-tag` déplace à
  chaque release `vX.Y.Z` ; kpkg.r passe en 1.0.0. Rejeté : `@main` (un
  changement cassant atteint tout le monde), Dependabot (une PR par
  package et par release), une version propre à la CI (contre #17). Prix :
  une mineure ou corrective ne doit rien casser ; un run ne dit plus la
  version exacte de la CI.
- 2026-12-11 (#24, suite de #17) : kpkg.r ne garde que GitHub. La CI
  GitLab (composants de kci.inrae, `use_kpkg_gitlab()`) est dans
  `kpkg.r.inrae` ; `create_pkg(ci = "gitlab")` y renvoie. Les badges
  GitLab de `use_kpkg_readme()` restent : ils ne sont pas de la CI.
- 2026-12-11 (#24) : kpkg.r.inrae importe kpkg.r (depuis GitHub) et
  copie ses templates avec `copy_template(package = )`, exportée pour
  lui. Rejeté : une copie de la fonction dans kpkg.r.inrae (deux
  sources). Prix : un contrat de plus pour kpkg.r.
- 2026-12-05 (#10) : plus de template `dev/build_site.R` ni
  `dev/render_reports.R`. Chaque package écrit son script ; sans script,
  la CI lance `pkgdown::build_site()`.
- 2026-12-12 (#57) : aucune référence à kquarto.r ici (code, aide, README,
  vignettes). Il dépend du contrat de la CI, pas l'inverse : kpkg.r décrit
  le contrat, kquarto.r documente son usage. Prix : kpkg.r ne liste plus
  qui casse si le contrat change ; la carte de kwiki.perso le dit.
- 2026-12-05 (#9) : l'image de la CI GitHub est construite par `r-image`
  (comme `r-image` de kpkg.r.inrae).
- 2026-12-11 (#20, remplace la pause du `Dockerfile` de #9 et « pas
  maintenant » de #20) : `use_kpkg_docker()` écrit le `Dockerfile` ; ses
  lignes de dépendances sont le contrat, et les workflows ne réinstallent
  rien dans l'image (pas d'entrée `install_deps`, à la différence de
  GitLab). Quarto seulement sur demande : tous les packages n'en ont pas
  besoin.
- 2026-12-11 (#32) : un seul workflow `CI` par package (comme un pipeline GitLab, sur le modèle d'OptirrigPTGE) :
  `image` puis les jobs qui l'attendent. `r-image` ne construit que si
  `DESCRIPTION` ou le `Dockerfile` changent (sur `main`/`dev` : depuis le
  push précédent ; en PR : par rapport à la branche cible, dont elle
  reprend l'image). Rejeté : trois workflows avec un hash ou un meneur
  (`concurrency` annule le job en attente). Prix : une nouvelle image de
  base ne reconstruit qu'à la main (`workflow_dispatch`).
- 2026-12-16 (#90, remplace les deux modes de `use_kpkg_github(image = )`
  de #32) : la CI part toujours du `Dockerfile` du package ;
  `use_kpkg_github()` écrit celui de `use_kpkg_docker()` s'il manque.
  `r-coverage` et `r-pkgdown` n'ont plus de mode runner ; `r-check` le
  garde pour macOS et Windows. Rejeté : un Dockerfile par défaut embarqué
  dans `r-image` (deux sources). Prix : une image ghcr.io par package ;
  une PR de fork qui change `DESCRIPTION` ne peut pas pousser son image.
- 2026-12-11 (#39) : macOS et Windows dans leur propre workflow,
  `R-CMD-check-os`, sur push vers `main`/`dev` et à la main ; `CI` ne
  teste qu'Ubuntu. Rejeté : deux jobs dans `CI` (mêmes déclencheurs). Prix :
  une PR vers `dev` n'est pas testée sur ces systèmes avant sa fusion.
- 2026-12-15 (#72) : `use_kpkg_github()` écrit `lint` (actionlint) dans
  chaque package, par défaut, à part de `CI` (pas besoin de l'image). Le
  `lint.yaml` de kpkg.r est la sortie du template (un test le vérifie).
  Rejeté : une copie par package (sources qui divergent), un job de `CI`
  (une adaptation de plus), un workflow réutilisable (une seule étape).
- 2026-12-15 (#75) : `r-pkgdown` déploie dans un groupe par branche
  (`pkgdown-deploy-<branche>`), seulement depuis `main` et `dev` ; `CI` et
  `pkgdown` n'ont plus de déclencheur `release` (doublon de la fusion dans
  `main`). Rejeté : le groupe unique avec un contrôle de version (l'échec
  devient visible, pas évité). Prix : `main` et `dev` peuvent pousser en
  même temps sur `gh-pages` : `force: false` dans `r-pkgdown` pour que
  l'action rebase et réessaie ; par défaut elle pousse de force et le
  second déploiement effaçait le premier (#78).
- 2026-12-17 (#104) : `r-pkgdown` vérifie, après le déploiement, que
  GitHub Pages est activé (`has_pages` des métadonnées du dépôt) et que
  `main` et `dev` existent : annotations seulement (note pour `main`,
  absente avant la première version), jamais d'échec. Rejeté : l'API
  Pages (`pages: read` à accorder par chaque package, cassant), une
  fonction R (ne touche que qui pense à la lancer). Prix : la source du
  site (`gh-pages`, racine) n'est pas vérifiée.
- 2026-12-11 (#23) : `r-image-cleanup` est un script `gh api`, pas
  `snok/container-retention-policy` : avec le `GITHUB_TOKEN`, ses filtres
  de tags (`!main`) ne marchent pas, il faudrait un token personnel en
  secret dans chaque package.

- 2026-12-11 (#43, remplace l'entrée `r` de #6 et #18) : `r-check` ne
  teste que R release. Rejeté : garder l'option d'autres versions de R
  (aucun appelant, aucun package sur CRAN). Prix : un package qui en a
  besoin écrit son propre job.

- 2026-12-11 (#9, remplace la pause du devcontainer, PR #11 fermée) :
  `use_kpkg_docker()` écrit un `.devcontainer/devcontainer.json` minimal
  qui construit le `Dockerfile` : en local, l'image de la CI, pour tester
  avant un push, avec un utilisateur non root (feature `common-utils`)
  pour que les fichiers écrits restent à l'utilisateur. Rien de plus (ni
  extensions, ni devtools, ni git) : le travail courant reste sur la
  machine.

- 2026-12-15 (#63) : les badges sont dans le README et la barre latérale
  du site `/dev`, pas sur le site de `main` : pkgdown les y masque en mode
  `release`. Rejeté : les recopier dans `_pkgdown.yml` (deux copies par
  package) ou contourner sa détection (fragile). Prix : le site racine n'a
  aucun badge.

## Contrat avec la CI partagée

Les variables `KPKG_*` relient les workflows de kpkg.r, kpkg.r.inrae (et
kci.inrae jusqu'à son archivage) et les packages dont le script les lit.
C'est une interface publique : en renommer une est un changement cassant
(version majeure). Chercher d'abord qui la lit (carte de kwiki.perso).

- `KPKG_DEST` : dossier où `dev/build_site.R` écrit le site (`docs` sur
  GitHub, `public` sur GitLab) ;
- `KPKG_RENDERED` (GitHub, #29) : `true` quand `r-pkgdown` a reçu les
  livres et présentations rendus (artefacts `render-*`) ; le script ne
  les rend pas ;
- `PKGDOWN_DEV_MODE` (pkgdown) : `release` sur `main`, `devel` sur `dev`.
