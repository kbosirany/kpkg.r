# Changelog

## kpkg.r (development version)

## kpkg.r 1.3.1

- The reusable workflow `r-image` no longer keeps old versions of the
  dependencies: it always runs the build, and installs them again when a
  remote has a new commit (`git::<url>` or `owner/repo`, in `Remotes` or
  `Config/Needs/*`), on a new day for the packages of CRAN, and at each
  run by hand. Before, only a change of `DESCRIPTION` or of the
  `Dockerfile` did
  ([\#115](https://github.com/kbosirany/kpkg.r/issues/115)), and a run
  by hand reused the cache. Packages at the `@v1` tag get it without
  changing anything
  ([\#125](https://github.com/kbosirany/kpkg.r/issues/125)).

## kpkg.r 1.3.0

- New
  [`use_kpkg_vignette()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_vignette.md),
  called by
  [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md):
  writes the “Get started” vignette under the name pkgdown links in the
  navbar, the package name with its dots replaced by dashes
  (`vignettes/kplotly-r.Rmd` for kplotly.r). An existing package renames
  its vignette by hand
  ([\#120](https://github.com/kbosirany/kpkg.r/issues/120)).
- The `workflow` vignette becomes the “Get started” of the site:
  [`vignette("kpkg-r", package = "kpkg.r")`](https://kbosirany.github.io/kpkg.r/dev/articles/kpkg-r.md),
  title “Get started with kpkg.r”
  ([\#120](https://github.com/kbosirany/kpkg.r/issues/120)).

## kpkg.r 1.2.0

- The reusable workflow `r-image` builds the image only when what
  decides its content changes: the dependency fields of `DESCRIPTION`
  (`Depends`, `Imports`, `LinkingTo`, `Suggests`, `Enhances`, `Remotes`,
  `Additional_repositories`, `Config/Needs/*`) or the `Dockerfile`
  without its comments and blank lines. A new version or a comment no
  longer runs the build: the run reuses the image of the branch or of
  its target. Packages at the `@v1` tag get it without changing anything
  ([\#115](https://github.com/kbosirany/kpkg.r/issues/115)).

## kpkg.r 1.1.0

- The reusable workflow `r-pkgdown` reports, after the deployment, a
  site that nobody serves: a warning if GitHub Pages is disabled on the
  repository or if the `dev` branch is missing, a notice if `main` is
  missing (before the first version). It never fails and asks for no
  extra permission: packages at the `@v1` tag get it without changing
  anything ([\#104](https://github.com/kbosirany/kpkg.r/issues/104)).
- README, NEWS, vignettes and `AGENTS.md` are in English
  ([\#107](https://github.com/kbosirany/kpkg.r/issues/107)).
- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  and
  [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md)
  write an English pkgdown site by default (`lang = "en"`, was `"fr"`):
  pass `lang = "fr"` for a French audience. Existing packages keep their
  `_pkgdown.yml`, unless it is rewritten with
  `use_kpkg_pkgdown(overwrite = TRUE)`, which switches it to English
  without `lang = "fr"`
  ([\#110](https://github.com/kbosirany/kpkg.r/issues/110)).

## kpkg.r 1.0.0

- First stable version. The workflows written by
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  call the shared CI at the major tag `@v1`, no longer at the exact
  version (`@v0.11.1`): a minor or patch version of kpkg.r reaches the
  packages without changing them; only a major version requires
  rewriting their workflows. The `release-tag` workflow moves `vX` at
  each release `vX.Y.Z`. A package moves to `@v1` once, with
  `use_kpkg_github(overwrite = TRUE)`
  ([\#99](https://github.com/kbosirany/kpkg.r/issues/99),
  [\#101](https://github.com/kbosirany/kpkg.r/issues/101)).

## kpkg.r 0.11.1

- The comment of the `_pkgdown.yml` written by
  [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md)
  names the job that publishes the site (`pkgdown` on GitHub, `pages` on
  GitLab) instead of the `pkgdown` workflow and the `.gitlab-ci.yml`,
  which kpkg.r no longer writes
  ([\#96](https://github.com/kbosirany/kpkg.r/issues/96)).

## kpkg.r 0.11.0

- The CI always starts from the package’s `Dockerfile`
  ([\#90](https://github.com/kbosirany/kpkg.r/issues/90)):
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes the one from
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  when it is missing (never replacing it), then the single `CI`
  workflow. Its `image` argument disappears, with the `R-CMD-check`,
  `pkgdown` and `test-coverage` templates; a package that still has them
  sees them replaced by `use_kpkg_github(overwrite = TRUE)`.
- Breaking change for callers of the reusable workflows: `r-coverage`
  and `r-pkgdown` require the `image` input and no longer have a runner
  mode; `r-coverage` loses its `dockerfile` input. `r-check` keeps its
  runner mode for macOS and Windows. `r-image` stops with a clear
  message without `Dockerfile`.
- `r-image` gives the image by its digest (`...@sha256:...`), no longer
  by its tag: a push to `dev` that rebuilt `:dev` while a pull request
  started could leave it the old image, without the new dependencies.
  All the jobs of a run have the same image
  ([\#91](https://github.com/kbosirany/kpkg.r/issues/91)).
- The check badge of the README points to `CI`, even before
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes it; `R-CMD-check` stays for a package that still has this
  workflow.

## kpkg.r 0.10.4

- The image of
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contains `git`: `codecov/codecov-action` stopped without it and the
  `coverage` job of the `CI` workflow failed. Rewrite the `Dockerfile`
  of existing packages with `use_kpkg_docker(overwrite = TRUE)`
  ([\#86](https://github.com/kbosirany/kpkg.r/issues/86)).

## kpkg.r 0.10.3

- [`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  no longer writes a coverage badge, which stayed empty, when the
  package’s CI does not compute one: neither `test-coverage` nor
  `r-coverage` in `CI` on GitHub, neither `r-coverage` nor a `coverage`
  job in `.gitlab-ci.yml`. Without CI yet, the badge stays
  ([\#81](https://github.com/kbosirany/kpkg.r/issues/81)).

## kpkg.r 0.10.2

- `r-pkgdown` no longer force-pushes to `gh-pages`: since 0.10.1, the
  deployments of `main` and `dev` can be simultaneous, and the second
  one erased the first, with a success. They now rebase onto each other
  ([\#78](https://github.com/kbosirany/kpkg.r/issues/78)).

## kpkg.r 0.10.1

- `r-pkgdown` deploys in one concurrency group per branch: the
  deployment of `main` is no longer cancelled by the one of `dev` that
  follows it (end of a release), which left the root site at the old
  version with no visible failure. It deploys only from `main` and
  `dev`: a manual run on another branch overwrote the root site. The
  `CI` and `pkgdown` workflows no longer trigger on a release, which
  duplicated the merge into `main`: `use_kpkg_github(overwrite = TRUE)`
  ([\#75](https://github.com/kbosirany/kpkg.r/issues/75)).

## kpkg.r 0.10.0

- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes the `lint` workflow: actionlint checks the package’s workflows
  on every push and pull request. Apart from `CI`, it is written with or
  without `Dockerfile`. To get it in an existing package:
  `use_kpkg_github("lint")`
  ([\#72](https://github.com/kbosirany/kpkg.r/issues/72)).
- The `Dockerfile` of
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  cites `kpkg.r#66` instead of `#66`, which GitHub linked to the issue
  of the created package. A test rejects these references without
  repository in the templates
  ([\#70](https://github.com/kbosirany/kpkg.r/issues/70)).

## kpkg.r 0.9.1

- `r-pkgdown` no longer publishes `AGENTS.md` or `CLAUDE.md`, the
  instructions for coding agents: neither page nor entry in the site
  search. Pages already online must be deleted once by hand in
  `gh-pages` ([\#61](https://github.com/kbosirany/kpkg.r/issues/61)).
- The image of
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contains `curl` and `gpg`: `codecov/codecov-action` stopped without
  them and the `coverage` job of the `CI` workflow failed. Rewrite the
  `Dockerfile` of existing packages with
  `use_kpkg_docker(overwrite = TRUE)`
  ([\#66](https://github.com/kbosirany/kpkg.r/issues/66)).
- `vignette("workflow")` says where to see the badges: README and `/dev`
  site. pkgdown does not show them on the site of `main`
  ([\#63](https://github.com/kbosirany/kpkg.r/issues/63)).

## kpkg.r 0.9.0

- The image of
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  contains the packages of `Config/Needs/website`, as the help
  announced. Without them, the site did not build in the image,
  e.g. with a pkgdown template
  ([\#53](https://github.com/kbosirany/kpkg.r/issues/53)).
- The `Dockerfile` of
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  no longer reinstalls the dependencies when only the package version
  changes (release, back to development): they come from the cache. To
  get it in a package: `use_kpkg_docker(overwrite = TRUE)`, with
  `quarto = TRUE` and `quarto_version` if it has Quarto
  ([\#50](https://github.com/kbosirany/kpkg.r/issues/50)).
- The reusable workflows move to actions on Node 24
  (`upload-artifact@v7`, `download-artifact@v8`, `docker/*` v4 and v7,
  `codecov-action@v7`): GitHub removes Node 20 from the runners
  ([\#48](https://github.com/kbosirany/kpkg.r/issues/48)).

## kpkg.r 0.8.0

- [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  also writes `.devcontainer/devcontainer.json`, which builds the image
  of the `Dockerfile`: VS Code, Positron or the `devcontainer` CLI open
  the package in the CI image, to test it before a push
  ([\#9](https://github.com/kbosirany/kpkg.r/issues/9)). kpkg.r has its
  own.

## kpkg.r 0.7.0

- Breaking: `r-check` tests only R release; its `r` input and the job of
  the other R versions on Ubuntu are removed. No template used them, and
  the skipped job showed in every pull request
  ([\#43](https://github.com/kbosirany/kpkg.r/issues/43)).
- New reusable workflow `r-image-cleanup`: deletes from ghcr.io the
  images of deleted branches (and the untagged versions left by a
  rebuild), keeping `main`, `dev`, the open branches and what they
  reference. With a `Dockerfile`,
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes `image-cleanup`, which calls it every week
  ([\#23](https://github.com/kbosirany/kpkg.r/issues/23)).
- `r-check` and `r-coverage` install Quarto from its archive on the
  runners, no longer with the installer of `quarto-actions/setup`: 3 s
  instead of 62 s on macOS, 10 s instead of 39 s on Windows
  ([\#22](https://github.com/kbosirany/kpkg.r/issues/22)).

## kpkg.r 0.6.0

- Breaking for a package with `Dockerfile`:
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes a single workflow, `CI`, like a GitLab pipeline: the `image`
  job builds the image once, then check, coverage and site wait for it.
  Before, each workflow called `r-image` and the image was built three
  times per push
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32)). The
  `R-CMD-check`, `pkgdown` and `test-coverage` workflows written before
  by kpkg.r are removed; the README badge follows the workflow. The
  statuses required by branch rules must be reviewed (jobs of `CI`).
- `r-image` builds the image only if `DESCRIPTION` or the `Dockerfile`
  change: on `main` and `dev`, compared with the previous push (or by
  hand, `workflow_dispatch`); in a pull request, compared with the
  target branch, whose image it reuses otherwise
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32)). Before,
  `main` and `dev` rebuilt it at every run, and a pull request always
  compared itself with `dev`. A new base image or a new commit of a
  remote no longer rebuild it by themselves: run `CI` by hand.
- Breaking: `R-CMD-check` (or `CI`) tests only Ubuntu, on every push and
  pull request. macOS and Windows move to a separate workflow,
  `R-CMD-check-os`, run on a push to `main` or `dev`, or by hand: they
  no longer wait for the image, and no longer cost minutes on every pull
  request ([\#39](https://github.com/kbosirany/kpkg.r/issues/39)). Their
  jobs must not be required statuses on pull requests.
- CI of kpkg.r: a single `CI` workflow, like the template, with the
  Ubuntu check and the site in its image
  ([\#32](https://github.com/kbosirany/kpkg.r/issues/32),
  [\#35](https://github.com/kbosirany/kpkg.r/issues/35)); macOS and
  Windows in `R-CMD-check-os`
  ([\#39](https://github.com/kbosirany/kpkg.r/issues/39)).

## kpkg.r 0.5.0

- Breaking: in the package image (`image` input), `r-check`,
  `r-coverage` and `r-pkgdown` no longer install the dependencies: the
  image contains them, with rcmdcheck, covr, xml2 and pkgdown
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)). About 50 s
  less per job. An image built without them must add these lines before
  moving to this version: see
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md).
- [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  writes the `Dockerfile` of the CI image and its `.dockerignore`;
  `quarto = TRUE` adds Quarto, at the latest version read on quarto.org
  (or `quarto_version`), pinned in the file
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)).
- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md):
  with a `Dockerfile` (`image = TRUE` by default in this case), each
  workflow builds the image with `r-image` and runs its job in it
  ([\#20](https://github.com/kbosirany/kpkg.r/issues/20)).
- `r-pkgdown` has a `rendered` input (`false` by default): the books and
  presentations rendered before, in parallel, by jobs of the calling
  workflow (`render-*` artifacts, for example `quarto-render` of
  kquarto.r) are merged into the site, and `KPKG_RENDERED=true` tells
  `dev/build_site.R` not to render them again
  ([\#29](https://github.com/kbosirany/kpkg.r/issues/29)). Without the
  input, nothing changes.
- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  has a `git_url` argument, the URL of the repository on another Git
  forge, added to the `URL` field: the README installs the package from
  it (`pak::pak("git::<url>.git")`). Without `github_owner` or
  `git_url`, the README no longer has an Installation section, instead
  of a `pak::pak("<package>")` that assumed the package was on CRAN. The
  created `NEWS.md` says “Initial version.” and not “Initial CRAN
  submission.”, and the README description is wrapped at 80 characters
  ([\#26](https://github.com/kbosirany/kpkg.r/issues/26)).
- CI of kpkg.r: it builds its own image with
  [`use_kpkg_docker()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_docker.md)
  and runs in it the Ubuntu `R CMD check` of its `R-CMD-check` workflow,
  like the template; the `test-image` workflow is removed.

## kpkg.r 0.4.0

- Breaking: the GitLab CI leaves kpkg.r for kpkg.r.inrae (INRAE forge,
  [\#24](https://github.com/kbosirany/kpkg.r/issues/24)), which keeps
  only GitHub. `use_kpkg_gitlab()` and the `gitlab/gitlab-ci.yml`
  template are removed: use `kpkg.r.inrae::use_kpkg_gitlab()`, whose
  `.gitlab-ci.yml` calls the same components (those of kci.inrae 2.2.0)
  without `check-devel`.
  [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  writes only the GitHub CI (`ci = "github"` by default);
  `ci = "gitlab"` points to kpkg.r.inrae. The GitLab badges of
  [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  stay.
- [`copy_template()`](https://kbosirany.github.io/kpkg.r/dev/reference/copy_template.md)
  is exported, with a `package` argument: another package copies its own
  templates the same way, and the header gives its name and version
  (kpkg.r.inrae, [\#24](https://github.com/kbosirany/kpkg.r/issues/24)).

## kpkg.r 0.3.0

- The reusable GitHub workflows (`r-check`, `r-coverage`, `r-pkgdown`,
  `r-image`) are in kpkg.r, no longer in `kbosirany/kworkflows` (taken
  from its version 1.3.0,
  [\#17](https://github.com/kbosirany/kpkg.r/issues/17)). They are
  called at the tag of kpkg.r: a version of kpkg.r is also a version of
  its CI. New vignette
  [`vignette("ci")`](https://kbosirany.github.io/kpkg.r/dev/articles/ci.md).

- Continuous integration is no longer copied into each package, it is
  called ([\#10](https://github.com/kbosirany/kpkg.r/issues/10)).
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  writes workflows that call the reusable workflows of kpkg.r
  ([\#17](https://github.com/kbosirany/kpkg.r/issues/17));
  `use_kpkg_gitlab()` writes a `.gitlab-ci.yml` that includes the
  components of `kci.inrae` (`2.2.0`, INRAE forge). To move an existing
  package: `use_kpkg_github(overwrite = TRUE)` or
  `use_kpkg_gitlab(overwrite = TRUE)`.

- `R-CMD-check` (GitHub) tests only R release, on macOS, Windows and
  Ubuntu: neither R devel, whose job lasted more than 7 minutes, nor R
  oldrel-1. A package whose `Dockerfile` declares `ARG QUARTO_VERSION`
  has the same Quarto version on all systems
  ([\#13](https://github.com/kbosirany/kpkg.r/issues/13)).

- Breaking: `use_kpkg_site_scripts()` and the `dev/build_site.R` and
  `dev/render_reports.R` templates are removed
  ([\#10](https://github.com/kbosirany/kpkg.r/issues/10)). The functions
  are in quarto.r: each package with reports writes its
  `dev/build_site.R`, which calls `quarto.r::build_site()` and writes
  the site to `KPKG_DEST`. Without this script, the CI runs
  [`pkgdown::build_site()`](https://pkgdown.r-lib.org/reference/build_site.html).
  Scripts already copied into a package keep working.

- `gitlab/gitlab-ci.yml` template: the `check` job tests only the
  released version of R on all branches. R-devel is in a `check-devel`
  job (slow: without binaries, packages are compiled), which runs only
  on `dev` and `main` and does not block the pipeline (`allow_failure`).
  The `coverage` job is unchanged.

## kpkg.r 0.2.0

- `dev/render_reports.R` installs, in CI, the packages used by the code
  of the reports ([`library()`](https://rdrr.io/r/base/library.html),
  [`require()`](https://rdrr.io/r/base/library.html), `pkg::`) that are
  not installed; outside CI, it only warns. No need to declare them in
  `Suggests` anymore for the `pages` job to render the reports.

- [`use_kpkg_readme()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  adds a `README.Rmd` (and `README.md`) with the main badges, and
  [`use_kpkg_badges()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_readme.md)
  updates the badge block of an existing README: pipeline or
  `R-CMD-check`, test coverage, lifecycle and license, depending on the
  GitHub and GitLab repositories in the URL of `DESCRIPTION`.
  [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  adds the README.

- Test coverage with covr: GitHub workflow `test-coverage` (Codecov) and
  GitLab job `coverage` (GitLab’s `coverage.svg` badge).

- `use_kpkg_site_scripts()` adds `dev/build_site.R` and
  `dev/render_reports.R`: the pkgdown site is built, then the Quarto
  books of `reports/` are rendered into `<site>/reports/<book>/`
  (absolute path) with the `Reports [fr]` entry in the navbar. This
  fixes the links to the reports that gave a 404 error on the package
  site.

- The GitHub `pkgdown` workflow and the GitLab `pages` job run
  `dev/build_site.R` (and install the Quarto CLI and the quarto package
  when `reports/` contains a book).
  [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md),
  `use_kpkg_gitlab()` and
  [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md)
  add the scripts.

- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  now uses the AGPL (\>= 3) license instead of MIT:
  `License: AGPL (>= 3)` and `LICENSE.md` (no more `LICENSE` file).

- New function
  [`use_kpkg_license()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_license.md):
  applies the AGPL (\>= 3) license to an existing package, for example
  one created with an earlier version of kpkg.r (MIT license). It
  replaces only the licenses set by kpkg.r (`MIT + file LICENSE` or the
  placeholder text of usethis) unless `overwrite = TRUE`.

- kpkg.r itself moves to the AGPL (\>= 3) license.

- The `workflow` vignette describes the badges (GitHub and GitLab), test
  coverage and the manual Codecov setting.

## kpkg.r 0.1.0

- First version.
- [`create_pkg()`](https://kbosirany.github.io/kpkg.r/dev/reference/create_pkg.md)
  creates a package with the author from
  [`kpkg_author()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_author.md),
  the MIT license, roxygen2, testthat (3rd edition), `README.md`,
  `NEWS.md`, a `.lintr` and a `_pkgdown.yml`, and adds GitHub and/or
  GitLab continuous integration.
- [`use_kpkg_github()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_github.md)
  and `use_kpkg_gitlab()` add versioned continuous integration
  templates: `R CMD check` and pkgdown site (`main` branch at the root,
  `dev` branch in `/dev`).
- [`use_kpkg_pkgdown()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_pkgdown.md),
  [`use_kpkg_lintr()`](https://kbosirany.github.io/kpkg.r/dev/reference/use_kpkg_lintr.md)
  and
  [`kpkg_templates()`](https://kbosirany.github.io/kpkg.r/dev/reference/kpkg_templates.md).
