# kpkg.r : contexte du projet

Ce que le code et git ne disent pas : le but, les décisions en vigueur.
Mettre ce fichier à jour dans la même PR que le changement : remplacer
la ligne périmée, dater, citer l’issue. L’historique va dans `NEWS.md`
et les issues.

## But

Un compagnon personnel de usethis : créer un package R avec mes
conventions (auteur, AGPL, roxygen2, testthat, `.lintr`, README et
badges, `_pkgdown.yml`) et brancher l’intégration continue partagée.

Test d’un ajout : sert-il à créer ou configurer un package ? La logique
de CI va dans `kworkflows` (GitHub) ou `kci.inrae` (GitLab) ; le rendu
des rapports va dans `quarto.r`.

Attributs de qualité, par ordre (proposés le 2026-12-05, **à valider**)
: simplicité de maintenance, une seule source par fonction, stabilité
pour les packages créés.

## Workflow

Issue, branche depuis `dev`, PR vers `dev` ; `dev` va vers `main` pour
une release (voir
[`vignette("workflow")`](https://kbosirany.github.io/kpkg.r/dev/articles/workflow.md)).
Labels : ceux de GitHub par défaut.

## Décisions en vigueur

- 2026-12-05 (#10) : la CI n’est plus copiée, elle est appelée à une
  version fixée dans `ci_versions` (`R/templates.R`) : workflows
  réutilisables de `kbosirany/kworkflows` sur GitHub, composants de
  `kevin.orlando/kci.inrae` sur GitLab. Un dépôt dédié pour GitHub
  plutôt que kpkg.r : ses propres tags, comme kci.inrae.
- 2026-12-05 (#10) : plus de template `dev/build_site.R` ni
  `dev/render_reports.R` ; les fonctions sont dans `quarto.r`. Chaque
  package écrit son script ; sans script, la CI lance
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
- 2026-12-05 (#9) : l’image de la CI GitHub est construite par `r-image`
  de kworkflows (comme `r-image` de kci.inrae). Le `Dockerfile` et le
  devcontainer écrits par kpkg.r restent en pause (PR \#11 en
  brouillon).

## Contrat avec la CI partagée

Les variables `KPKG_*` sont nées dans les scripts de kpkg.r ; elles
relient aujourd’hui kci.inrae, kworkflows et quarto.r. Ne pas les
renommer sans changer les trois.

- `KPKG_DEST` : dossier où `dev/build_site.R` écrit le site (`docs` sur
  GitHub, `public` sur GitLab) ;
- `KPKG_OUTPUT_FORMAT` : formats rendus en plus du HTML
  (`quarto-render`) ;
- `PKGDOWN_DEV_MODE` (pkgdown) : `release` sur `main`, `devel` sur
  `dev`.
