test_that("use_kpkg_vignette() writes the vignette pkgdown starts with", {
  path <- local_pkg("kplotly.r")
  written <- quiet(use_kpkg_vignette())

  # Dots become dashes: the name pkgdown looks for, and that usethis
  # accepts (#120)
  expect_equal(written, file.path("vignettes", "kplotly-r.Rmd"))
  vignette <- read_file(file.path(path, written))
  expect_true("title: \"Get started with kplotly.r\"" %in% vignette)
  expect_true("library(kplotly.r)" %in% vignette)
  desc <- read.dcf(file.path(path, "DESCRIPTION"))
  expect_equal(unname(desc[, "VignetteBuilder"]), "knitr")
})

test_that("use_kpkg_vignette() keeps an existing vignette", {
  path <- local_pkg("monpkg")
  dir.create(file.path(path, "vignettes"))
  writeLines("mine", file.path(path, "vignettes", "monpkg.Rmd"))

  expect_message(use_kpkg_vignette(), "Kept")
  expect_equal(read_file(file.path(path, "vignettes", "monpkg.Rmd")), "mine")
})

test_that("pkgdown takes the vignette as Get started", {
  # Guards the rule copied from pkgdown: fails if pkgdown changes it
  skip_if_not_installed("pkgdown")
  is_intro <- utils::getFromNamespace("article_is_intro", "pkgdown")
  for (package in c("monpkg", "kplotly.r", "a.b.c")) {
    expect_true(is_intro(intro_vignette_name(package), package))
  }
})
