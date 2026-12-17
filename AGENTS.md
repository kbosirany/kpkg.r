# kpkg.r: project context

## Goal

A personal companion to usethis: create an R package with my conventions
(author, AGPL, roxygen2, testthat, `.lintr`, README and badges,
`_pkgdown.yml`) and plug in the shared continuous integration.

Test of an addition: does it serve to create or configure a package? The
CI lives in the package that writes the files that call it: the GitHub
workflows in `.github/workflows/` of kpkg.r, the GitLab components and
`use_kpkg_gitlab()` in `kpkg.r.inrae` (INRAE forge, #24). Rendering
reports does not belong here.

Quality attributes, in order (proposed 2026-12-05, **to be confirmed**):
ease of maintenance, a single source per function, stability for the
created packages.

## Decisions in force

- 2026-12-05 (#10): the CI is no longer copied, it is called at the tag
  given by `ci_versions` (`R/templates.R`), major since #99.
- 2026-12-11 (#17, replaces the dedicated repository
  `kbosirany/kworkflows` of 2026-12-05): too many repositories. The
  reusable GitHub workflows are in `.github/workflows/` of kpkg.r, called
  at the tag of kpkg.r. kpkg.r tests them on itself at the same commit
  (`uses: ./...`). Accepted trade-off: a single version number for the R
  functions and the CI.
- 2026-12-17 (#99, replaces the exact tag of #10 and #17): packages call
  the CI at the moving major tag `vX` (`ci_versions[["kpkg"]]`, a test
  checks it against a released version), which `release-tag` moves at
  each release `vX.Y.Z`; kpkg.r moves to 1.0.0. Rejected: `@main` (a
  breaking change reaches everyone), Dependabot (one PR per package and
  per release), a version specific to the CI (against #17). Price: a
  minor or patch version must break nothing; a run no longer tells the
  exact version of the CI.
- 2026-12-11 (#24, follow-up of #17): kpkg.r keeps only GitHub. The
  GitLab CI (components of kci.inrae, `use_kpkg_gitlab()`) is in
  `kpkg.r.inrae`; `create_pkg(ci = "gitlab")` points there. The GitLab
  badges of `use_kpkg_readme()` stay: they are not CI.
- 2026-12-11 (#24): kpkg.r.inrae imports kpkg.r (from GitHub) and copies
  its templates with `copy_template(package = )`, exported for it.
  Rejected: a copy of the function in kpkg.r.inrae (two sources). Price:
  one more contract for kpkg.r.
- 2026-12-05 (#10): no more `dev/build_site.R` or `dev/render_reports.R`
  template. Each package writes its script; without a script, the CI
  runs `pkgdown::build_site()`.
- 2026-12-12 (#57): no reference to kquarto.r here (code, help, README,
  vignettes). It depends on the CI contract, not the reverse: kpkg.r
  describes the contract, kquarto.r documents its use. Price: kpkg.r no
  longer lists who breaks if the contract changes; the map in kwiki.perso
  says it.
- 2026-12-05 (#9): the image of the GitHub CI is built by `r-image` (like
  `r-image` of kpkg.r.inrae).
- 2026-12-11 (#20, replaces the pause of the `Dockerfile` of #9 and "not
  now" of #20): `use_kpkg_docker()` writes the `Dockerfile`; its
  dependency lines are the contract, and the workflows reinstall nothing
  in the image (no `install_deps` input, unlike GitLab). Quarto only on
  request: not all packages need it.
- 2026-12-11 (#32): a single `CI` workflow per package (like a GitLab
  pipeline, on the model of OptirrigPTGE): `image` then the jobs that
  wait for it. `r-image` builds only if `DESCRIPTION` or the `Dockerfile`
  change (on `main`/`dev`: since the previous push; in a PR: compared
  with the target branch, whose image it reuses). Rejected: three
  workflows with a hash or a leader (`concurrency` cancels the pending
  job). Price: a new base image rebuilds only by hand
  (`workflow_dispatch`).
- 2026-12-17 (#115, refines #32): `r-image` compares only what decides
  the image: the dependency fields of `DESCRIPTION` (`Depends`,
  `Imports`, `LinkingTo`, `Suggests`, `Enhances`, `Remotes`,
  `Additional_repositories`, `Config/Needs/*`) and the `Dockerfile`
  without comment and blank lines (parser directives kept). A version or
  a comment no longer builds. Price: the list follows the `pak::` line of
  the `Dockerfile` template (two places); another field read by a
  package's `Dockerfile` rebuilds only by hand.
- 2026-12-16 (#90, replaces the two modes of `use_kpkg_github(image = )`
  of #32): the CI always starts from the package's `Dockerfile`;
  `use_kpkg_github()` writes the one from `use_kpkg_docker()` if missing.
  `r-coverage` and `r-pkgdown` no longer have a runner mode; `r-check`
  keeps it for macOS and Windows. Rejected: a default Dockerfile embedded
  in `r-image` (two sources). Price: one ghcr.io image per package; a PR
  from a fork that changes `DESCRIPTION` cannot push its image.
- 2026-12-11 (#39): macOS and Windows in their own workflow,
  `R-CMD-check-os`, on push to `main`/`dev` and by hand; `CI` tests only
  Ubuntu. Rejected: two jobs in `CI` (same triggers). Price: a PR to
  `dev` is not tested on these systems before its merge.
- 2026-12-15 (#72): `use_kpkg_github()` writes `lint` (actionlint) in
  every package, by default, apart from `CI` (no need for the image). The
  `lint.yaml` of kpkg.r is the output of the template (a test checks
  it). Rejected: a copy per package (sources that diverge), a job of `CI`
  (one more adaptation), a reusable workflow (a single step).
- 2026-12-15 (#75): `r-pkgdown` deploys in one group per branch
  (`pkgdown-deploy-<branch>`), only from `main` and `dev`; `CI` and
  `pkgdown` no longer have a `release` trigger (duplicate of the merge
  into `main`). Rejected: the single group with a version check (the
  failure becomes visible, not avoided). Price: `main` and `dev` can push
  to `gh-pages` at the same time: `force: false` in `r-pkgdown` so that
  the action rebases and retries; by default it force-pushes and the
  second deployment erased the first (#78).
- 2026-12-17 (#104): `r-pkgdown` checks, after the deployment, that
  GitHub Pages is enabled (`has_pages` of the repository metadata) and
  that `main` and `dev` exist: annotations only (notice for `main`,
  missing before the first version), never a failure. Rejected: the Pages
  API (`pages: read` to be granted by each package, breaking), an R
  function (reaches only whoever thinks of running it). Price: the site
  source (`gh-pages`, root) is not checked.
- 2026-12-11 (#23): `r-image-cleanup` is a `gh api` script, not
  `snok/container-retention-policy`: with the `GITHUB_TOKEN`, its tag
  filters (`!main`) do not work, it would need a personal token as a
  secret in each package.

- 2026-12-11 (#43, replaces the `r` input of #6 and #18): `r-check` tests
  only R release. Rejected: keeping the option of other R versions (no
  caller, no package on CRAN). Price: a package that needs it writes its
  own job.

- 2026-12-11 (#9, replaces the pause of the devcontainer, PR #11 closed):
  `use_kpkg_docker()` writes a minimal `.devcontainer/devcontainer.json`
  that builds the `Dockerfile`: locally, the CI image, to test before a
  push, with a non-root user (feature `common-utils`) so that written
  files stay the user's. Nothing more (no extensions, devtools or git):
  daily work stays on the machine.

- 2026-12-15 (#63): the badges are in the README and the sidebar of the
  `/dev` site, not on the site of `main`: pkgdown hides them there in
  `release` mode. Rejected: copying them into `_pkgdown.yml` (two copies
  per package) or working around its detection (fragile). Price: the
  root site has no badge.

- 2026-12-18 (#120): `create_pkg()` writes the "Get started" vignette
  with `use_kpkg_vignette()`, named after the package with `.` replaced
  by `-` (`kplotly-r.Rmd`), the rule of `pkgdown:::article_is_intro()`; a
  test checks it against pkgdown. Rejected: `kplotly.r.Rmd` (pkgdown
  does not see it, usethis refuses it). kpkg.r follows it: its `workflow`
  vignette became `kpkg-r.Rmd`, rather than a new one repeating the
  README.

## Contract with the shared CI

The `KPKG_*` variables link the workflows of kpkg.r, kpkg.r.inrae (and
kci.inrae until it is archived) and the packages whose script reads
them. It is a public interface: renaming one is a breaking change (major
version). First look for who reads it (map in kwiki.perso).

- `KPKG_DEST`: folder where `dev/build_site.R` writes the site (`docs` on
  GitHub, `public` on GitLab);
- `KPKG_RENDERED` (GitHub, #29): `true` when `r-pkgdown` received the
  rendered books and presentations (`render-*` artifacts); the script
  does not render them;
- `PKGDOWN_DEV_MODE` (pkgdown): `release` on `main`, `devel` on `dev`.
