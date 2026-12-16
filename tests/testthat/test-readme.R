test_that("repo_info() finds the GitHub and GitLab repositories", {
  path <- withr::local_tempdir()
  writeLines(
    c(
      "Package: x", "License: MIT + file LICENSE",
      paste0(
        "URL: https://github.com/Owner/x, https://owner.github.io/x/,",
        " https://forge.example.fr/group/sub/x,",
        " https://x-bc523c.pages-forge.example.fr"
      )
    ),
    file.path(path, "DESCRIPTION")
  )
  info <- repo_info(path)
  expect_equal(info$github, list(owner = "Owner", repo = "x"))
  expect_equal(
    info$gitlab, list(host = "forge.example.fr", path = "group/sub/x")
  )

  writeLines("Package: x", file.path(path, "DESCRIPTION"))
  info <- repo_info(path)
  expect_null(info$github)
  expect_null(info$gitlab)
})

test_that("readme_badges() depends on the repositories", {
  github <- list(
    package = "x", license = "MIT + file LICENSE",
    github = list(owner = "o", repo = "x")
  )
  badges <- readme_badges(github)
  expect_true(any(grepl("^\\[!\\[CI\\]", badges)))
  expect_true(any(grepl("codecov.io/gh/o/x/graph/badge.svg", badges)))
  expect_true(any(grepl("License-MIT", badges)))
  expect_false(any(grepl("pipeline.svg", badges)))

  gitlab <- list(
    package = "x", license = "AGPL (>= 3)",
    gitlab = list(host = "forge.example.fr", path = "g/x")
  )
  badges <- readme_badges(gitlab, lifecycle = "stable")
  expect_true(any(grepl("forge.example.fr/g/x/badges/main/pipeline.svg", badges,
                        fixed = TRUE)))
  expect_true(any(grepl("badges/main/coverage.svg", badges, fixed = TRUE)))
  expect_true(any(grepl("lifecycle-stable-brightgreen", badges)))
  expect_true(any(grepl("AGPL_v3", badges)))
  expect_false(any(grepl("codecov", badges)))

  expect_false(any(grepl("lifecycle", readme_badges(gitlab, lifecycle = NULL))))
})

test_that("the check badge follows the CI workflow of the package", {
  path <- local_pkg(fields = list(URL = "https://github.com/owner/testpkg"))
  # CI before use_kpkg_github() writes it: create_pkg() writes the README
  # first (#90)
  badges <- readme_badges(repo_info(path))
  expect_true(any(grepl("^\\[!\\[CI\\]", badges)))
  expect_true(any(grepl("actions/workflows/CI.yaml/badge.svg", badges,
                        fixed = TRUE)))

  # A package that still has the workflow of an older kpkg.r
  dir.create(file.path(path, ".github", "workflows"), recursive = TRUE)
  file.create(file.path(path, ".github", "workflows", "R-CMD-check.yaml"))
  expect_equal(repo_info(path)$ci, "R-CMD-check")
})

test_that("has_coverage() reads the CI of the package (#81)", {
  path <- withr::local_tempdir()
  workflows <- file.path(path, ".github", "workflows")
  write_ci <- function(file, lines) {
    dir.create(dirname(file), recursive = TRUE, showWarnings = FALSE)
    writeLines(lines, file)
  }

  # No CI yet (create_pkg() writes the README first): the badge stays
  expect_true(has_coverage(path))

  # GitHub: R-CMD-check alone, then with test-coverage
  write_ci(file.path(workflows, "R-CMD-check.yaml"), "name: R-CMD-check")
  expect_false(has_coverage(path))
  write_ci(file.path(workflows, "test-coverage.yaml"), "name: test-coverage")
  expect_true(has_coverage(path))
  unlink(workflows, recursive = TRUE)

  # GitHub: CI with and without r-coverage; a comment does not count
  ci <- file.path(workflows, "CI.yaml")
  write_ci(ci, c("jobs:", "  # coverage: r-coverage.yaml, not here"))
  expect_false(has_coverage(path))
  write_ci(ci, "    uses: kbosirany/kpkg.r/.github/workflows/r-coverage.yaml@1")
  expect_true(has_coverage(path))
  unlink(workflows, recursive = TRUE)

  # GitLab: without coverage, the component r-coverage, a job `coverage`
  gitlab <- file.path(path, ".gitlab-ci.yml")
  write_ci(gitlab, c("# No coverage job: no R code", "check:"))
  expect_false(has_coverage(path))
  write_ci(gitlab, "  - component: forge.example.fr/g/x/r-coverage@1.0.0")
  expect_true(has_coverage(path))
  write_ci(gitlab, c("coverage:", "  script: covr"))
  expect_true(has_coverage(path))
})

test_that("readme_badges() has no coverage badge without coverage (#81)", {
  github <- list(
    package = "x", license = NA, coverage = FALSE,
    github = list(owner = "o", repo = "x")
  )
  expect_false(any(grepl("codecov", readme_badges(github))))

  gitlab <- list(
    package = "x", license = NA, coverage = FALSE,
    gitlab = list(host = "forge.example.fr", path = "g/x")
  )
  badges <- readme_badges(gitlab)
  expect_true(any(grepl("pipeline.svg", badges, fixed = TRUE)))
  expect_false(any(grepl("coverage.svg", badges, fixed = TRUE)))
})

test_that("set_badges() replaces the block or adds it after the title", {
  badges <- c("[![A][a-badge]][a]")
  lines <- c("# x", "", "<!-- badges: start -->", "old", "<!-- badges: end -->",
             "text")
  out <- set_badges(lines, badges)
  expect_false("old" %in% out)
  expect_equal(sum(out == "<!-- badges: start -->"), 1)
  expect_equal(out[length(out)], "text")

  # no block: after the first title, not the one of a code chunk
  lines <- c("---", "output: github_document", "---", "", "# x", "text",
             "```r", "# comment", "```")
  out <- set_badges(lines, badges)
  expect_equal(which(out == "<!-- badges: start -->"), 7)
  expect_equal(out[5], "# x")

  # idempotent
  expect_equal(set_badges(out, badges), out)
})

test_that("use_kpkg_readme() writes the README with the badges", {
  path <- local_pkg(
    fields = list(
      URL = "https://github.com/KBosirany/testpkg",
      Description = "Does something\n    useful."
    )
  )
  suppressMessages(use_kpkg_readme())
  rmd <- read_file(file.path(path, "README.Rmd"))
  expect_true("# testpkg" %in% rmd)
  expect_true("Does something useful." %in% rmd)
  expect_true('pak::pak("KBosirany/testpkg")' %in% rmd)
  expect_true(any(grepl("codecov.io/gh/KBosirany/testpkg", rmd, fixed = TRUE)))
  expect_false(any(grepl("{{", rmd, fixed = TRUE)))
  expect_true(file.exists(file.path(path, "README.md")))
  expect_true("^README\\.Rmd$" %in% read_file(file.path(path, ".Rbuildignore")))
})

test_that("use_kpkg_badges() converts a README.md and is idempotent", {
  path <- local_pkg(
    fields = list(URL = "https://forge.example.fr/g/testpkg")
  )
  writeLines(c("# testpkg", "", "Some text."), file.path(path, "README.md"))
  suppressMessages(use_kpkg_badges())
  rmd <- read_file(file.path(path, "README.Rmd"))
  expect_equal(rmd[1], "---")
  expect_true("Some text." %in% rmd)
  expect_true(any(grepl("badges/main/coverage.svg", rmd, fixed = TRUE)))

  suppressMessages(use_kpkg_badges())
  expect_equal(read_file(file.path(path, "README.Rmd")), rmd)
})

test_that("set_badges() drops the old targets of the badges", {
  badges <- c("[![A][github-check-badge]][github-check]", "",
              "[github-check-badge]:", "https://a", "[github-check]:", "b")
  lines <- c("# x", "<!-- badges: start -->", "<!-- badges: end -->", "text",
             "[check-badge]: https://old", "[check]: https://old2",
             "[other]: https://keep")
  out <- set_badges(lines, badges)
  expect_false(any(grepl("old", out)))
  expect_true("[other]: https://keep" %in% out)
  expect_true("text" %in% out)
})
