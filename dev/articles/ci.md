# Intégration continue GitHub

kpkg.r porte les workflows réutilisables GitHub Actions de ses packages,
dans son dossier `.github/workflows/` (#17, autrefois dans le dépôt
`kbosirany/kworkflows`).
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
écrit dans un package des workflows qui ne font que les appeler, au tag
majeur de kpkg.r (`@v1`), qui suit sa dernière release : une version
mineure ou corrective de la CI arrive dans un package à son run suivant,
sans rien changer. Une version majeure demande
`use_kpkg_github(overwrite = TRUE)` après la mise à jour de kpkg.r
(#99).

La CI part du `Dockerfile` du package (#90) :
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
écrit celui de
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
quand le package n’en a pas, et le garde sinon. Check, couverture et
site tournent dans son image ; seuls macOS, Windows et `lint` restent
sur les runners.

L’équivalent GitLab, ce sont les composants de
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae),
écrits par `kpkg.r.inrae::use_kpkg_gitlab()` (#24).

| Workflow          | Rôle                        | Secrets / permissions |
|-------------------|-----------------------------|-----------------------|
| `r-check.yaml`    | `R CMD check`               | aucun                 |
| `r-coverage.yaml` | covr, envoi à Codecov       | `secrets: inherit`    |
| `r-pkgdown.yaml`  | site pkgdown sur `gh-pages` | `contents: write`     |
| `r-image.yaml`    | image Docker du package     | `packages: write`     |

L’en-tête de chaque workflow décrit ses entrées : c’est la référence.

## Appeler un workflow

[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
écrit dans le package le workflow `CI` (voir ci-dessous) : Ubuntu y
tourne dans l’image, à chaque push et pull request. macOS et Windows ont
leur propre workflow, `R-CMD-check-os` (`r-check` avec
`os: '["macos-latest", "windows-latest"]'`, sans image), lancé seulement
sur un push vers `main` ou `dev`, ou à la main (**Actions** \>
**R-CMD-check-os** \> **Run workflow**) pour tester une branche (#39).
Leurs minutes coûtent plus (macOS : dix fois Linux sur un dépôt privé)
pour des échecs rares ; une pull request vers `main` porte le commit de
`dev`, déjà testé. Le prix : une pull request vers `dev` n’y est pas
testée avant sa fusion.

Le workflow `lint` lance actionlint sur les fichiers de
`.github/workflows/` (syntaxe, expressions, entrées des actions), à
chaque push vers `main` ou `dev` et à chaque pull request (#72). Il n’a
pas besoin de l’image : `use_kpkg_github("lint")` seul n’écrit pas de
`Dockerfile`.

`r-check` ne teste que R release (#43). Son entrée `os` est la liste
JSON des systèmes (par défaut macOS, Windows, Ubuntu) ; une liste vide
saute le job. Sans entrée `image`, les systèmes tournent sur les
runners, qui installent R et les dépendances : c’est le cas de
`R-CMD-check-os`.

Les autres versions de R (devel, oldrel-1) servent surtout à un package
publié sur CRAN : il écrit son propre job.

## L’image du package

`r-image` construit l’image du `Dockerfile` du package et la pousse dans
`ghcr.io/<owner>/<repo>:<branche>`, avec le cache de ses couches dans
`ghcr.io/<owner>/<repo>/cache`. Sa sortie `image` va dans l’entrée
`image` des autres workflows : le job tourne dans l’image. Elle désigne
l’image par son digest (`ghcr.io/<owner>/<repo>@sha256:...`), pas par
son tag : un autre run peut pousser sur le tag pendant que les jobs
attendent, tous les jobs d’un run ont ainsi la même image (#91). Elle
est obligatoire pour `r-coverage` et `r-pkgdown`, qui n’ont pas de mode
runner (#90). Pour `r-check`, seul Ubuntu y tourne ; macOS et Windows
restent sur les runners, pour vérifier que le package marche ailleurs.
Sans `Dockerfile`, `r-image` s’arrête avec un message qui renvoie à
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).

Comme un pipeline GitLab, un seul workflow, `CI`, appelle `r-image` puis
les jobs qui l’attendent (`needs: image`) : l’image n’est construite
qu’une fois par push (#32). Un workflow ne peut pas en attendre un autre
: chaque workflow qui appelle `r-image` la construirait de son côté.

| Événement | `DESCRIPTION` ou `Dockerfile` changé | Sinon |
|----|----|----|
| push sur `main` ou `dev` | construite, tag `main` ou `dev` | celle de la branche, telle quelle |
| pull request | construite, tag de sa branche | celle de la branche cible (`main` ou `dev`) |
| autre push (autre branche, release) | construite, tag de sa branche | celle de `dev` (`main` pour une release) |

Une nouvelle image de base (`rocker/r-ver:latest`) ou un nouveau commit
d’un remote ne reconstruisent pas l’image d’eux-mêmes : lancer le
workflow à la main (**Actions** \> **CI** \> **Run workflow**,
`workflow_dispatch`) sur `main` ou `dev` la reconstruit.

Le `Dockerfile` s’écrit avec
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md),
ou `use_kpkg_docker(quarto = TRUE)` pour un package qui rend des livres
ou des présentations : la dernière version de Quarto, lue sur quarto.org
à l’écriture du fichier, y reste fixée pour que l’image et les runners
aient la même. `use_kpkg_docker(quarto = TRUE, overwrite = TRUE)` passe
à la dernière version.
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
l’appelle quand le package n’a pas de `Dockerfile`, et ne le remplace
jamais, même avec `overwrite = TRUE`. Elle retire les workflows
`R-CMD-check`, `pkgdown` et `test-coverage` écrits par les versions de
kpkg.r d’avant \#90 pour un package sans `Dockerfile` ; `R-CMD-check-os`
et `lint` restent à part, ils n’utilisent pas l’image.
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
met le badge du README sur `CI`.

L’image contient R, pandoc, les dépendances de `DESCRIPTION` (avec
`Suggests` et `Config/Needs/website`) et les packages des jobs :
rcmdcheck, covr, xml2 et pkgdown. pak n’applique pas `Remotes` à
`Config/Needs/website` : un package hors CRAN s’y écrit avec sa source
(`owner/repo`, \#53). Les jobs dans l’image ne les installent pas :
environ 50 s de moins par job (#20). Garder ces lignes en modifiant le
fichier, par exemple pour ajouter des bibliothèques système ; sans
elles, le job échoue sur un package absent. Quand `r-image` construit
l’image, il lui passe le hash des commits des remotes
(`ARG REMOTES_SHA`, avant l’installation des dépendances) : un nouveau
commit d’un remote réinstalle les dépendances. Un changement de la seule
ligne `Version` de `DESCRIPTION` (une release) ne les réinstalle pas :
elles s’installent depuis une copie où cette ligne est figée (#50).

``` yaml
jobs:
  image:
    uses: kbosirany/kpkg.r/.github/workflows/r-image.yaml@v1
    permissions:
      contents: read
      packages: write
  check:
    needs: image
    uses: kbosirany/kpkg.r/.github/workflows/r-check.yaml@v1
    with:
      image: ${{ needs.image.outputs.image }}
  pkgdown:
    needs: image
    uses: kbosirany/kpkg.r/.github/workflows/r-pkgdown.yaml@v1
    with:
      image: ${{ needs.image.outputs.image }}
    permissions:
      contents: write
```

### Quarto sur les autres systèmes

Les jobs sur les runners (macOS et Windows) n’ont pas Quarto. Quand le
`Dockerfile` déclare sa version, ils installent la même :

``` dockerfile
ARG QUARTO_VERSION=1.11.9
```

La valeur doit être un numéro de version, sur une ligne. Un `Dockerfile`
ailleurs qu’à la racine se donne par l’entrée `dockerfile` de `r-check`
et `r-image`.

### Nettoyer ghcr.io

ghcr.io n’a pas de politique de nettoyage, à la différence du registre
de GitLab : les images des branches supprimées restent.
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
écrit aussi le workflow `image-cleanup`, qui appelle `r-image-cleanup`
chaque lundi (ou à la main) (#23). Pour l’image et son cache, il garde
les tags `main`, `dev` (entrée `keep`) et ceux des branches qui existent
encore, avec les versions qu’ils référencent (image et attestation d’un
index : les supprimer le casserait) ; il supprime les autres versions de
plus de 24 h (entrée `min-age`). `dry-run: true` liste sans supprimer.
Le dépôt doit avoir le rôle *Admin* sur les packages (**Package
settings** \> **Manage Actions access**), ce qui est le cas quand
`r-image` les a créés. Supprimer les branches fusionnées (**Settings**
\> **General** \> *Automatically delete head branches*) laisse le
nettoyage supprimer leurs images.

### Tester en local : le devcontainer

[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
écrit aussi `.devcontainer/devcontainer.json`, qui construit l’image du
`Dockerfile` (#9). VS Code (**Reopen in Container**), Positron ou la CLI
`devcontainer` ouvrent alors le package dans l’image de la CI, pour
lancer avant un push ce qu’elle lancera :

``` r
rcmdcheck::rcmdcheck(args = "--no-manual")
testthat::test_local()
```

Le code est monté, pas copié : les changements restent sur la machine.
L’utilisateur du conteneur, `r`, n’est pas root et prend l’UID de
l’utilisateur de la machine sous Linux : les fichiers écrits dans le
package lui appartiennent. L’image n’a ni devtools ni git : commits et
push se font depuis la machine.

## Le site : `dev/build_site.R`

`r-pkgdown` lance `dev/build_site.R` quand le package en a un, sinon
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
Contrat avec le script, le même que sur GitLab :

- `KPKG_DEST` : dossier où le script écrit le site (`docs`) ;
- `PKGDOWN_DEV_MODE` : `release` sur `main`, `devel` sur `dev`, lu par
  pkgdown (le site de `dev` va dans `<KPKG_DEST>/dev`) ;
- `KPKG_RENDERED` : `true` quand les livres et présentations sont déjà
  rendus dans `KPKG_DEST` (entrée `rendered`, ci-dessous) ; le script ne
  doit pas les rendre une seconde fois.

### Livres et présentations rendus en parallèle

Avec `rendered: true`, `r-pkgdown` ne rend pas les livres et les
présentations : des jobs du workflow appelant l’ont fait avant, par
exemple un job par élément. Contrat avec ces jobs :

- chacun écrit son rendu dans `docs`, avec le même `PKGDOWN_DEV_MODE`
  (le rendu de `dev` va donc dans `docs/dev`) ;
- chacun dépose le contenu de `docs` (`path: docs`) dans un artefact
  nommé `render-<élément>` ;
- le job `build` de `r-pkgdown` fusionne tous les artefacts `render-*`
  dans `docs`, puis lance `dev/build_site.R` avec `KPKG_RENDERED=true`.
  Sans ce script,
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html)
  ne met pas les rendus dans la barre de navigation.

``` yaml
jobs:
  render:
    # Un job par élément, qui dépose l'artefact render-<élément>
    ...
  pkgdown:
    needs: [image, render]
    uses: kbosirany/kpkg.r/.github/workflows/r-pkgdown.yaml@v1
    with:
      image: ${{ needs.image.outputs.image }}
      rendered: true
    permissions:
      contents: write
```

Sans l’entrée (`false` par défaut), rien ne change : le script rend
tout.

## Versions

Une version de kpkg.r est aussi une version de sa CI. Les packages
l’appellent au tag majeur `vX`, comme `actions/checkout@v5` : à la
publication d’une release `vX.Y.Z`, le workflow `release-tag` déplace
`vX` sur son commit (une pré-release ne le déplace pas). Une version
mineure ou corrective atteint donc tous les packages à leur run suivant
; elle ne doit rien casser. Changer le nom d’un job, d’un secret, d’une
entrée ou le contrat demande une version majeure : un nouveau tag `vX`,
que `ci_versions` de `R/templates.R` donne aux workflows écrits par
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md).
Prix : un run ne dit plus à quelle version exacte de la CI il a tourné,
et un bug publié atteint tous les packages (#99). Si `release-tag`
échoue, déplacer le tag à la main : `git tag -f v1 v1.2.3` puis
`git push -f origin refs/tags/v1`.

Les workflows de kpkg.r se testent sur kpkg.r lui-même : son workflow
`CI`, écrit comme le modèle d’un package, les appelle au même commit
(`uses: ./.github/workflows/...`), et `lint`, écrit par
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
comme dans un package, les vérifie avec actionlint. `CI` construit
l’image du `Dockerfile` de kpkg.r et y lance le check Ubuntu, la
couverture et le site ; `R-CMD-check-os` lance macOS et Windows sur les
runners, ce qui teste le chemin runner de `r-check`.
