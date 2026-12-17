# GitHub continuous integration

kpkg.r holds the reusable GitHub Actions workflows of its packages, in
its `.github/workflows/` folder (#17, formerly in the
`kbosirany/kworkflows` repository).
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
writes into a package workflows that only call them, at the major tag of
kpkg.r (`@v1`), which follows its latest release: a minor or patch
version of the CI reaches a package at its next run, without changing
anything. A major version requires `use_kpkg_github(overwrite = TRUE)`
after the update of kpkg.r (#99).

The CI starts from the package’s `Dockerfile` (#90):
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
writes the one from
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
when the package has none, and keeps it otherwise. Check, coverage and
site run in its image; only macOS, Windows and `lint` stay on the
runners.

The GitLab equivalent is the components of
[kpkg.r.inrae](https://forge.inrae.fr/kevin.orlando/kpkg.r.inrae),
written by `kpkg.r.inrae::use_kpkg_gitlab()` (#24).

| Workflow          | Role                        | Secrets / permissions |
|-------------------|-----------------------------|-----------------------|
| `r-check.yaml`    | `R CMD check`               | none                  |
| `r-coverage.yaml` | covr, upload to Codecov     | `secrets: inherit`    |
| `r-pkgdown.yaml`  | pkgdown site on `gh-pages`  | `contents: write`     |
| `r-image.yaml`    | Docker image of the package | `packages: write`     |

The header of each workflow describes its inputs: it is the reference.

## Call a workflow

[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
writes into the package the `CI` workflow (see below): Ubuntu runs there
in the image, on every push and pull request. macOS and Windows have
their own workflow, `R-CMD-check-os` (`r-check` with
`os: '["macos-latest", "windows-latest"]'`, without image), run only on
a push to `main` or `dev`, or by hand (**Actions** \> **R-CMD-check-os**
\> **Run workflow**) to test a branch (#39). Their minutes cost more
(macOS: ten times Linux on a private repository) for rare failures; a
pull request to `main` carries the commit of `dev`, already tested. The
price: a pull request to `dev` is not tested there before its merge.

The `lint` workflow runs actionlint on the files of `.github/workflows/`
(syntax, expressions, action inputs), on every push to `main` or `dev`
and on every pull request (#72). It does not need the image:
`use_kpkg_github("lint")` alone writes no `Dockerfile`.

`r-check` tests only R release (#43). Its `os` input is the JSON list of
systems (by default macOS, Windows, Ubuntu); an empty list skips the
job. Without an `image` input, the systems run on the runners, which
install R and the dependencies: this is the case of `R-CMD-check-os`.

Other versions of R (devel, oldrel-1) mostly serve a package published
on CRAN: it writes its own job.

## The package image

`r-image` builds the image of the package’s `Dockerfile` and pushes it
to `ghcr.io/<owner>/<repo>:<branch>`, with the cache of its layers in
`ghcr.io/<owner>/<repo>/cache`. Its `image` output goes into the `image`
input of the other workflows: the job runs in the image. It names the
image by its digest (`ghcr.io/<owner>/<repo>@sha256:...`), not by its
tag: another run can push to the tag while the jobs wait, so all the
jobs of a run have the same image (#91). It is required for `r-coverage`
and `r-pkgdown`, which have no runner mode (#90). For `r-check`, only
Ubuntu runs in it; macOS and Windows stay on the runners, to check that
the package works elsewhere. Without a `Dockerfile`, `r-image` stops
with a message that points to
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).

Like a GitLab pipeline, a single workflow, `CI`, calls `r-image` then
the jobs that wait for it (`needs: image`): the image is built only once
per push (#32). A workflow cannot wait for another one: each workflow
that calls `r-image` would build it on its own.

| Event | Dependencies or `Dockerfile` changed | Otherwise |
|----|----|----|
| push to `main` or `dev` | built, tag `main` or `dev` | that of the branch, as is |
| pull request | built, tag of its branch | that of the target branch (`main` or `dev`) |
| other push (other branch, release) | built, tag of its branch | that of `dev` (`main` for a release) |

Only what decides the content of the image counts (#115): in
`DESCRIPTION`, the fields `Depends`, `Imports`, `LinkingTo`, `Suggests`,
`Enhances`, `Remotes`, `Additional_repositories` and `Config/Needs/*`,
not the version; in the `Dockerfile`, everything but the comment lines
and blank lines (the parser directives at the top, such as `# syntax=`,
count). A package that makes its `Dockerfile` read another field of
`DESCRIPTION` rebuilds its image by hand.

A new base image (`rocker/r-ver:latest`) or a new commit of a remote do
not rebuild the image by themselves: running the workflow by hand
(**Actions** \> **CI** \> **Run workflow**, `workflow_dispatch`) on
`main` or `dev` rebuilds it.

The `Dockerfile` is written with
[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md),
or `use_kpkg_docker(quarto = TRUE)` for a package that renders books or
presentations: the latest version of Quarto, read on quarto.org when the
file is written, stays pinned there so that the image and the runners
have the same one. `use_kpkg_docker(quarto = TRUE, overwrite = TRUE)`
moves to the latest version.
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
calls it when the package has no `Dockerfile`, and never replaces it,
even with `overwrite = TRUE`. It removes the `R-CMD-check`, `pkgdown`
and `test-coverage` workflows written by the versions of kpkg.r before
\#90 for a package without `Dockerfile`; `R-CMD-check-os` and `lint`
stay apart, they do not use the image.
[`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
points the README badge to `CI`.

The image contains R, pandoc, the dependencies of `DESCRIPTION` (with
`Suggests` and `Config/Needs/website`) and the packages of the jobs:
rcmdcheck, covr, xml2 and pkgdown. pak does not apply `Remotes` to
`Config/Needs/website`: a package outside CRAN is written there with its
source (`owner/repo`, \#53). The jobs in the image do not install them:
about 50 s less per job (#20). Keep these lines when editing the file,
for example to add system libraries; without them, the job fails on a
missing package. When `r-image` builds the image, it passes it the hash
of the commits of the remotes (`ARG REMOTES_SHA`, before the
installation of the dependencies): a new commit of a remote reinstalls
the dependencies. A change of the `Version` line of `DESCRIPTION` alone
(a release) does not reinstall them: they are installed from a copy
where this line is frozen (#50).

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

### Quarto on the other systems

The jobs on the runners (macOS and Windows) do not have Quarto. When the
`Dockerfile` declares its version, they install the same one:

``` dockerfile
ARG QUARTO_VERSION=1.11.9
```

The value must be a version number, on one line. A `Dockerfile`
elsewhere than at the root is given by the `dockerfile` input of
`r-check` and `r-image`.

### Clean up ghcr.io

ghcr.io has no cleanup policy, unlike the GitLab registry: the images of
deleted branches remain.
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
also writes the `image-cleanup` workflow, which calls `r-image-cleanup`
every Monday (or by hand) (#23). For the image and its cache, it keeps
the tags `main`, `dev` (`keep` input) and those of the branches that
still exist, with the versions they reference (image and attestation of
an index: deleting them would break it); it deletes the other versions
older than 24 h (`min-age` input). `dry-run: true` lists without
deleting. The repository must have the *Admin* role on the packages
(**Package settings** \> **Manage Actions access**), which is the case
when `r-image` created them. Deleting merged branches (**Settings** \>
**General** \> *Automatically delete head branches*) lets the cleanup
delete their images.

### Test locally: the devcontainer

[`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
also writes `.devcontainer/devcontainer.json`, which builds the image of
the `Dockerfile` (#9). VS Code (**Reopen in Container**), Positron or
the `devcontainer` CLI then open the package in the CI image, to run
before a push what the CI will run:

``` r
rcmdcheck::rcmdcheck(args = "--no-manual")
testthat::test_local()
```

The code is mounted, not copied: the changes stay on the machine. The
container user, `r`, is not root and takes the UID of the machine user
on Linux: the files written in the package belong to them. The image has
neither devtools nor git: commits and pushes happen on the machine.

## The site: `dev/build_site.R`

`r-pkgdown` runs `dev/build_site.R` when the package has one, otherwise
[`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
Contract with the script, the same as on GitLab:

- `KPKG_DEST`: folder where the script writes the site (`docs`);
- `PKGDOWN_DEV_MODE`: `release` on `main`, `devel` on `dev`, read by
  pkgdown (the site of `dev` goes into `<KPKG_DEST>/dev`);
- `KPKG_RENDERED`: `true` when the books and presentations are already
  rendered in `KPKG_DEST` (`rendered` input, below); the script must not
  render them a second time.

### Books and presentations rendered in parallel

With `rendered: true`, `r-pkgdown` does not render the books and
presentations: jobs of the calling workflow did it before, for example
one job per item. Contract with these jobs:

- each writes its rendering in `docs`, with the same `PKGDOWN_DEV_MODE`
  (the rendering of `dev` therefore goes into `docs/dev`);
- each uploads the content of `docs` (`path: docs`) in an artifact named
  `render-<item>`;
- the `build` job of `r-pkgdown` merges all the `render-*` artifacts
  into `docs`, then runs `dev/build_site.R` with `KPKG_RENDERED=true`.
  Without this script,
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html)
  does not put the renderings in the navigation bar.

``` yaml
jobs:
  render:
    # One job per item, which uploads the render-<item> artifact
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

Without the input (`false` by default), nothing changes: the script
renders everything.

## Versions

A version of kpkg.r is also a version of its CI. Packages call it at the
major tag `vX`, like `actions/checkout@v5`: when a release `vX.Y.Z` is
published, the `release-tag` workflow moves `vX` to its commit (a
pre-release does not move it). A minor or patch version therefore
reaches all packages at their next run; it must break nothing. Renaming
a job, a secret, an input or changing the contract requires a major
version: a new tag `vX`, which `ci_versions` in `R/templates.R` gives to
the workflows written by
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md).
Price: a run no longer says which exact version of the CI it ran on, and
a published bug reaches all packages (#99). If `release-tag` fails, move
the tag by hand: `git tag -f v1 v1.2.3` then
`git push -f origin refs/tags/v1`.

The workflows of kpkg.r are tested on kpkg.r itself: its `CI` workflow,
written like a package’s template, calls them at the same commit
(`uses: ./.github/workflows/...`), and `lint`, written by
[`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
as in a package, checks them with actionlint. `CI` builds the image of
kpkg.r’s `Dockerfile` and runs there the Ubuntu check, the coverage and
the site; `R-CMD-check-os` runs macOS and Windows on the runners, which
tests the runner path of `r-check`.
