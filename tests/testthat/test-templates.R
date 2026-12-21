test_that("all templates exist and have lines of 80 characters or less", {
  templates <- kpkg_templates()
  expect_named(templates, c("template", "target", "fun"))
  for (template in templates$template) {
    src <- system.file("templates", template, package = "kpkg.r")
    expect_true(nzchar(src), label = template)
    expect_true(all(nchar(read_file(src)) <= 80), label = template)
  }
  expect_true(all(
    vapply(templates$fun, exists, logical(1), envir = asNamespace("kpkg.r"))
  ))
})

test_that("use_kpkg_github() copies the workflows with a version header", {
  path <- local_pkg()
  msgs <- capture_messages(files <- use_kpkg_github())
  expect_match(msgs, "CI.yaml", all = FALSE)
  # Dockerfile, .dockerignore, devcontainer, CI, R-CMD-check-os, lint,
  # image-cleanup
  expect_length(files, 7)
  ci <- read_file(file.path(path, ".github/workflows/CI.yaml"))
  expect_match(
    ci[1],
    paste0("^# Template kpkg.r ", packageVersion("kpkg.r"))
  )
  expect_true(file.exists(file.path(path, ".github/workflows/lint.yaml")))
  expect_true("^\\.github$" %in% read_file(file.path(path, ".Rbuildignore")))
})

test_that("the CI templates call kpkg.r, pinned", {
  path <- local_pkg()
  suppressMessages(use_kpkg_github())
  for (w in c("CI", "R-CMD-check-os", "image-cleanup")) {
    workflow <- read_file(
      file.path(path, ".github", "workflows", paste0(w, ".yaml"))
    )
    expect_true(
      any(grepl(
        paste0("uses: kbosirany/kpkg.r/.*@", ci_versions[["kpkg"]]),
        workflow
      )),
      label = w
    )
    # No placeholder left; `${{ }}` of GitHub Actions stays
    expect_false(any(grepl("\\{\\{\\w+\\}\\}", workflow)), label = w)
  }

  # the site scripts are no longer written
  expect_false(dir.exists(file.path(path, "dev")))
})

test_that("a released kpkg.r calls the workflows at its major tag", {
  # In development (x.y.z.9000), ci_versions holds the major tag of the
  # next release: it can only be checked once the version is set for it.
  # The workflow release-tag moves this tag to the release (#99).
  version <- unlist(packageVersion("kpkg.r"))
  skip_if(length(version) > 3, "development version")
  expect_equal(ci_versions[["kpkg"]], paste0("v", version[[1]]))
})

test_that("existing files are kept unless overwrite = TRUE", {
  path <- local_pkg()
  target <- file.path(path, ".github", "workflows", "CI.yaml")
  dir.create(dirname(target), recursive = TRUE)
  writeLines("custom", target)
  expect_message(use_kpkg_github("pkgdown"), "Kept existing")
  expect_equal(read_file(target), "custom")

  suppressMessages(use_kpkg_github("pkgdown", overwrite = TRUE))
  expect_match(read_file(target)[1], "^# Template kpkg.r")
})

test_that("use_kpkg_docker() installs the dependencies, Quarto on demand", {
  path <- local_pkg()
  suppressMessages(files <- use_kpkg_docker())
  expect_length(files, 3)
  docker <- read_file(file.path(path, "Dockerfile"))
  # The lines the CI jobs rely on: without them, a job in the image fails
  # DESCRIPTION comes without its version: a release keeps the cache (#50)
  expect_true("COPY --from=description /tmp/DESCRIPTION ./" %in% docker)
  expect_false("COPY DESCRIPTION ./" %in% docker)
  expect_true(any(grepl("pak::local_install_dev_deps(", docker, fixed = TRUE)))
  # `dependencies = TRUE` leaves out Config/Needs/website (#53)
  expect_true(any(grepl("c('all', 'Config/Needs/website')", docker,
                        fixed = TRUE)))
  expect_true(any(grepl("'rcmdcheck', 'covr', 'xml2', 'pkgdown'", docker,
                        fixed = TRUE)))
  # codecov/codecov-action stops without curl, gpg (#66) and git (#86)
  expect_true(any(grepl("--no-install-recommends pandoc curl gpg git", docker,
                        fixed = TRUE)))
  expect_false(any(grepl("quarto", docker, ignore.case = TRUE)))
  expect_false(any(grepl("{{", docker, fixed = TRUE)))
  expect_true("!DESCRIPTION" %in% read_file(file.path(path, ".dockerignore")))
  expect_true(
    "^Dockerfile$" %in% read_file(file.path(path, ".Rbuildignore"))
  )

  suppressMessages(
    use_kpkg_docker(quarto = TRUE, quarto_version = "1.2.3", overwrite = TRUE)
  )
  docker <- read_file(file.path(path, "Dockerfile"))
  # One line `ARG QUARTO_VERSION=<version>`: r-check reads it (#11)
  expect_equal(sum(docker == "ARG QUARTO_VERSION=1.2.3"), 1)
  expect_true(any(grepl("install_quarto.sh", docker, fixed = TRUE)))
})

test_that("use_kpkg_docker() writes a devcontainer on the Dockerfile", {
  path <- local_pkg()
  suppressMessages(use_kpkg_docker())
  devcontainer <- file.path(path, ".devcontainer", "devcontainer.json")
  # Built from the Dockerfile of the package, the image of the CI
  lines <- read_file(devcontainer)
  expect_true('    "dockerfile": "../Dockerfile",' %in% lines)
  expect_true('    "context": ".."' %in% lines)
  # Not root: the files written in the package belong to the host user
  expect_true('  "remoteUser": "r"' %in% lines)
  expect_false(any(grepl("{{", lines, fixed = TRUE)))
  expect_true(
    "^\\.devcontainer$" %in% read_file(file.path(path, ".Rbuildignore"))
  )
})

test_that("use_kpkg_docker() writes the latest Quarto by default", {
  path <- local_pkg()
  local_mocked_bindings(latest_quarto_version = function(...) "9.8.7")
  suppressMessages(use_kpkg_docker(quarto = TRUE))
  docker <- read_file(file.path(path, "Dockerfile"))
  expect_true("ARG QUARTO_VERSION=9.8.7" %in% docker)
})

test_that("latest_quarto_version() reads the download file of quarto.org", {
  json <- withr::local_tempfile(lines = c(
    "{", '  "version": "1.11.9",', '  "name": "v1.11.9",', "}"
  ))
  expect_equal(latest_quarto_version(json), "1.11.9")
  expect_error(
    suppressWarnings(latest_quarto_version(tempfile())),
    "quarto_version"
  )
})

test_that("use_kpkg_github() writes the Dockerfile and one CI workflow", {
  path <- local_pkg()
  workflows <- file.path(path, ".github", "workflows")

  # Without a Dockerfile, it writes the default one: the CI works from it
  # (#90)
  suppressMessages(use_kpkg_github())
  expect_true(file.exists(file.path(path, "Dockerfile")))
  expect_setequal(
    list.files(workflows),
    c("CI.yaml", "R-CMD-check-os.yaml", "image-cleanup.yaml", "lint.yaml")
  )
  cleanup <- read_file(file.path(workflows, "image-cleanup.yaml"))
  expect_true(any(grepl(
    paste0("/r-image-cleanup.yaml@", ci_versions[["kpkg"]]), cleanup
  )))
  expect_true("      packages: write" %in% cleanup)

  # One workflow, the image built once and the jobs waiting for it (#32)
  ci <- read_file(file.path(workflows, "CI.yaml"))
  expect_true(any(grepl("/r-image.yaml@v", ci, fixed = TRUE)))
  for (job in c("check", "coverage", "pkgdown")) {
    expect_true(paste0("  ", job, ":") %in% ci, label = job)
  }
  expect_equal(sum(ci == "    needs: image"), 3)
  expect_equal(sum(ci == "      image: ${{ needs.image.outputs.image }}"), 3)
  # No placeholder left; `${{ }}` of GitHub Actions stays
  expect_false(any(grepl("\\{\\{\\w+\\}\\}", ci)))

  # The Dockerfile of the package is kept, even with overwrite = TRUE
  writeLines("FROM rocker/r-ver:4.5.0", file.path(path, "Dockerfile"))
  suppressMessages(use_kpkg_github(overwrite = TRUE))
  expect_equal(
    read_file(file.path(path, "Dockerfile")), "FROM rocker/r-ver:4.5.0"
  )

  # Only the jobs asked for
  suppressMessages(use_kpkg_github("R-CMD-check", overwrite = TRUE))
  ci <- read_file(file.path(workflows, "CI.yaml"))
  expect_true("  check:" %in% ci)
  expect_false(any(c("  coverage:", "  pkgdown:", "  release:") %in% ci))
})

test_that("macOS and Windows run apart, on main and dev only", {
  path <- local_pkg()
  workflows <- file.path(path, ".github", "workflows")
  suppressMessages(use_kpkg_github())

  # Ubuntu on each push and pull request
  ci <- read_file(file.path(workflows, "CI.yaml"))
  expect_true("  pull_request:" %in% ci)
  expect_true("      os: '[\"ubuntu-latest\"]'" %in% ci)

  # macOS and Windows: no pull request, by hand otherwise (#39)
  os <- read_file(file.path(workflows, "R-CMD-check-os.yaml"))
  expect_false("  pull_request:" %in% os)
  expect_true(all(
    c("    branches: [main, dev]", "  workflow_dispatch:") %in% os
  ))
  expect_true(
    "      os: '[\"macos-latest\", \"windows-latest\"]'" %in% os
  )

  # Not written without the check
  unlink(workflows, recursive = TRUE)
  suppressMessages(use_kpkg_github("pkgdown"))
  expect_setequal(list.files(workflows), c("CI.yaml", "image-cleanup.yaml"))
})

test_that("use_kpkg_github() replaces the workflows of an older kpkg.r", {
  path <- local_pkg()
  workflows <- file.path(path, ".github", "workflows")
  dir.create(workflows, recursive = TRUE)
  # Written by kpkg.r before #90, for a package without Dockerfile
  writeLines("# Template kpkg.r 0.10.4", file.path(workflows, "pkgdown.yaml"))
  # Edited by hand: kept, with a message
  writeLines("# my own check", file.path(workflows, "R-CMD-check.yaml"))
  expect_message(
    use_kpkg_github(),
    "Kept .github/workflows/R-CMD-check.yaml"
  )
  expect_false(file.exists(file.path(workflows, "pkgdown.yaml")))
  expect_true(file.exists(file.path(workflows, "R-CMD-check.yaml")))
})

test_that("the Dockerfile of kpkg.r is the one of use_kpkg_docker()", {
  # The CI of kpkg.r builds it (R-CMD-check): it tests the template. Only in
  # the source tree, the Dockerfile is not in the built package
  # Absolute: local_pkg() changes the working directory
  own <- normalizePath(test_path("..", "..", "Dockerfile"), mustWork = FALSE)
  skip_if_not(file.exists(own), "no Dockerfile of kpkg.r")
  path <- local_pkg()
  suppressMessages(use_kpkg_docker())
  written <- read_file(file.path(path, "Dockerfile"))
  pkg_name <- read.dcf(file.path(path, "DESCRIPTION"), "Package")[1, 1]
  written <- gsub(pkg_name, "kpkg.r", written, fixed = TRUE)
  # Without the header, which gives the version of kpkg.r
  expect_equal(read_file(own)[-1], written[-1])
})

test_that("use_kpkg_github() writes lint alone, apart from CI (#72)", {
  path <- local_pkg()
  suppressMessages(files <- use_kpkg_github("lint"))
  expect_equal(basename(files), "lint.yaml")
  # No CI, so no Dockerfile
  expect_false(file.exists(file.path(path, "Dockerfile")))
  lint <- read_file(file.path(path, ".github", "workflows", "lint.yaml"))
  expect_true("      - uses: raven-actions/actionlint@v2" %in% lint)
  # It does not need the image
  expect_false(any(grepl("image", lint[-(1:4)])))
})

test_that("the lint workflow of kpkg.r is the one of use_kpkg_github()", {
  own <- normalizePath(
    test_path("..", "..", ".github", "workflows", "lint.yaml"),
    mustWork = FALSE
  )
  skip_if_not(file.exists(own), "no lint workflow of kpkg.r")
  path <- local_pkg()
  suppressMessages(use_kpkg_github("lint"))
  written <- read_file(file.path(path, ".github", "workflows", "lint.yaml"))
  # Without the header, which gives the version of kpkg.r
  expect_equal(read_file(own)[-1], written[-1])
})

test_that("use_kpkg_pkgdown() derives the site URL from DESCRIPTION", {
  path <- local_pkg(
    fields = list(URL = "https://github.com/KBosirany/testpkg")
  )
  suppressMessages(use_kpkg_pkgdown(lang = "fr"))
  config <- read_file(file.path(path, "_pkgdown.yml"))
  expect_true("url: https://kbosirany.github.io/testpkg/" %in% config)
  expect_true("lang: fr" %in% config)
})

test_that("use_kpkg_pkgdown() drops the URL and defaults to English", {
  path <- local_pkg()
  suppressMessages(use_kpkg_pkgdown())
  config <- read_file(file.path(path, "_pkgdown.yml"))
  expect_false(any(grepl("^url:", config)))
  expect_true("lang: en" %in% config)
  expect_false(any(grepl("{{", config, fixed = TRUE)))
})

test_that("use_kpkg_lintr() writes a .lintr without header", {
  path <- local_pkg()
  suppressMessages(use_kpkg_lintr())
  lintr <- read_file(file.path(path, ".lintr"))
  expect_match(lintr[1], "line_length_linter(80L)", fixed = TRUE)
})

test_that("copy_template() copies the template of another package", {
  path <- local_pkg()

  # A template of usethis without placeholders stands for kpkg.r.inrae
  suppressMessages(copy_template("Makefile", "Makefile", package = "usethis"))
  makefile <- read_file(file.path(path, "Makefile"))
  expect_equal(
    makefile[1],
    paste0("# Template usethis ", packageVersion("usethis"), ": Makefile")
  )

  expect_error(
    copy_template("no-such-file", "x", package = "usethis"),
    "Unknown template of usethis: no-such-file"
  )
})

test_that("github_pages_url() handles missing URLs", {
  path <- withr::local_tempdir()
  expect_null(github_pages_url(path))
  writeLines("Package: x", file.path(path, "DESCRIPTION"))
  expect_null(github_pages_url(path))
  writeLines(
    c("Package: x", "URL: https://gitlab.com/a/x, https://github.com/a/x/"),
    file.path(path, "DESCRIPTION")
  )
  expect_equal(github_pages_url(path), "https://a.github.io/x/")
})

test_that("the templates cite the issues of kpkg.r with their repository", {
  # In a package, a bare `#66` links to the issues of the package (#70)
  files <- list.files(
    system.file("templates", package = "kpkg.r"),
    recursive = TRUE, full.names = TRUE, all.files = TRUE
  )
  lines <- unlist(lapply(files, read_file))
  bare <- grep("(^|[^[:alnum:]._/-])#[0-9]+", lines, value = TRUE)
  expect_equal(bare, character())
})

test_that("the site of main is deployed by its merge only, by branch (#75)", {
  # No trigger on a release: its deployment duplicated the one of the merge
  # into main, and could cancel it in the shared concurrency group
  templates <- fs::path_package("kpkg.r", "templates", "github")
  for (file in list.files(templates, full.names = TRUE)) {
    expect_false(
      any(grepl("^(\\{\\{\\w+\\}\\})?  release:", read_file(file))),
      label = basename(file)
    )
  }

  # Only in the source tree: the workflows are not in the built package
  own <- normalizePath(
    test_path("..", "..", ".github", "workflows", "r-pkgdown.yaml"),
    mustWork = FALSE
  )
  skip_if_not(file.exists(own), "no r-pkgdown of kpkg.r")
  pkgdown <- read_file(own)
  expect_true(
    "      group: pkgdown-deploy-${{ github.ref_name }}" %in% pkgdown
  )
  expect_true(
    "      (github.ref_name == 'main' || github.ref_name == 'dev')" %in% pkgdown
  )
  # main and dev may deploy at the same time: rebase, never force-push, or
  # the second deployment erases the first (#78)
  expect_true("          force: false" %in% pkgdown)
})

test_that("r-image gives the image by its digest, not its tag (#91)", {
  # A tag moves while the jobs of a run wait: they would not all get the
  # same image. Only in the source tree: the workflows are not in the
  # built package
  own <- normalizePath(
    test_path("..", "..", ".github", "workflows", "r-image.yaml"),
    mustWork = FALSE
  )
  skip_if_not(file.exists(own), "no r-image of kpkg.r")
  image <- read_file(own)
  expect_true("      image: ${{ steps.pin.outputs.image }}" %in% image)
  expect_true(
    "          echo \"image=$REPO@$digest\" >> \"$GITHUB_OUTPUT\"" %in% image
  )
})


# Lines of the `run` block of a step of a workflow, without their indent
step_script <- function(workflow, step) {
  lines <- read_file(workflow)
  start <- grep(paste0("- name: ", step), lines, fixed = TRUE)
  run <- start + grep("run: |", lines[-seq_len(start)], fixed = TRUE)[1]
  indent <- nchar(sub("\\S.*", "", lines[run])) + 2
  body <- lines[-seq_len(run)]
  # The block ends at the first line less indented, or with the file
  end <- which(nzchar(body) & !startsWith(body, strrep(" ", indent)))[1]
  if (is.na(end)) {
    end <- length(body) + 1
  }
  substring(body[seq_len(end - 1)], indent + 1)
}

test_that("r-pkgdown reports Pages disabled and missing branches (#104)", {
  own <- normalizePath(
    test_path("..", "..", ".github", "workflows", "r-pkgdown.yaml"),
    mustWork = FALSE
  )
  skip_if_not(file.exists(own), "no r-pkgdown workflow of kpkg.r")
  # The step runs in bash on the runner; on Windows, Sys.which() may find
  # the bash of WSL, not the one of Git
  skip_on_os("windows")
  skip_if(Sys.which("bash") == "", "no bash")
  script <- step_script(own, "Check the GitHub settings of the site")

  # Fake gh and git: has_pages and the remote branches come from the
  # environment, as the API and origin would give them
  bin <- withr::local_tempdir()
  writeLines(c("#!/bin/sh", "echo \"$FAKE_HAS_PAGES\""), file.path(bin, "gh"))
  writeLines(
    c("#!/bin/sh", "# last argument: the branch",
      "for b in $FAKE_BRANCHES; do",
      "  eval \"last=\\${$#}\"; [ \"$b\" = \"$last\" ] && exit 0",
      "done", "exit 2"),
    file.path(bin, "git")
  )
  Sys.chmod(file.path(bin, c("gh", "git")), "755")
  file <- withr::local_tempfile()
  writeLines(script, file)
  run <- function(has_pages, branches) {
    withr::local_envvar(
      PATH = paste(bin, Sys.getenv("PATH"), sep = .Platform$path.sep),
      FAKE_HAS_PAGES = has_pages, FAKE_BRANCHES = branches,
      GITHUB_REPOSITORY = "owner/pkg"
    )
    system2("bash", c("-e", file), stdout = TRUE)
  }

  # All set: nothing to say
  expect_length(run("true", "main dev"), 0)

  # Pages disabled: a warning, the step does not fail
  out <- run("false", "main dev")
  expect_length(out, 1)
  expect_match(out, "^::warning title=GitHub Pages disabled::")

  # No dev: a warning; no main (before the first release): a notice
  expect_match(run("true", "main"), "^::warning title=No dev branch::")
  expect_match(run("true", "dev"), "^::notice title=No main branch::")

  # API unreachable (empty answer): no false alarm
  expect_length(run("", "main dev"), 0)
})

test_that("r-image installs again on a new commit, day or manual run (#125)", {
  own <- normalizePath(
    test_path("..", "..", ".github", "workflows", "r-image.yaml"),
    mustWork = FALSE
  )
  skip_if_not(file.exists(own), "no r-image of kpkg.r")
  # On Windows, Sys.which() may find the bash of WSL, not the one of Git
  skip_on_os("windows")
  skip_if(Sys.which("bash") == "", "no bash")

  # Fake git and date: the commit and the day come from the environment
  bin <- withr::local_tempdir()
  writeLines(
    c("#!/bin/sh", "printf '%s\\tHEAD\\n' \"$FAKE_COMMIT\""),
    file.path(bin, "git")
  )
  writeLines(c("#!/bin/sh", "echo \"$FAKE_DAY\""), file.path(bin, "date"))
  Sys.chmod(file.path(bin, c("git", "date")), "755")

  dir <- withr::local_tempdir()
  withr::local_dir(dir)
  writeLines(step_script(own, "Hash what a new installation"), "step.sh")
  writeLines(
    c("Package: a", "Imports: cli/no", "Remotes:", "    o/r1,",
      "    b=github::o/r2/sub@v1, git::https://x.org/r3.git@dev,",
      "    o/r4#12, o/r5@*release, url::https://x.org/a.zip",
      "Config/Needs/website: pkgdown, o/r6", "URL: https://x.org/no"),
    "DESCRIPTION"
  )
  run <- function(commit = "c1", day = "2026-01-01", by_hand = "") {
    withr::local_envvar(
      PATH = paste(bin, Sys.getenv("PATH"), sep = ":"),
      FAKE_COMMIT = commit, FAKE_DAY = day, RUN = by_hand,
      GITHUB_OUTPUT = "output"
    )
    system2("bash", c("-e", "-o", "pipefail", "step.sh"), stdout = TRUE)
  }
  sha <- function(...) grep("^REMOTES_SHA: .", run(...), value = TRUE)

  # Every form of remote is read, and nothing else
  expect_identical(
    sub("^Remotes: ", "", grep("https://", run(), value = TRUE)),
    c("https://github.com/o/r1 HEAD c1",
      "https://github.com/o/r2 v1 c1",
      "https://x.org/r3.git dev c1",
      "https://github.com/o/r4 refs/pull/12/head c1",
      "https://github.com/o/r5 HEAD c1",
      "https://github.com/o/r6 HEAD c1")
  )
  # Same key, so the cache, only when nothing changed
  expect_length(sha(), 1)
  expect_identical(sha(), sha())
  expect_false(sha() == sha(commit = "c2"))
  expect_false(sha() == sha(day = "2026-01-02"))
  expect_false(sha() == sha(by_hand = "42"))

  # A package without remotes still follows the day
  writeLines("Package: a", "DESCRIPTION")
  expect_true("Remotes: none" %in% run())
  expect_false(sha() == sha(day = "2026-01-02"))
})
