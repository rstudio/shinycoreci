test_that("032-client-data-and-query-string dependencies include htmltools", {
  deps <- shinycoreci:::apps_deps_map[["032-client-data-and-query-string"]]
  expect_true("htmltools" %in% deps)
  expect_true("shiny" %in% deps)
  expect_true("shinyjster" %in% deps)
  expect_true("shinytest2" %in% deps)
})

test_that("032-client-data-and-query-string computes singleton dynamically", {
  skip_if_not_installed("shiny")

  ui_path <- system.file(
    "apps/032-client-data-and-query-string/ui.R",
    package = "shinycoreci"
  )
  if (!nzchar(ui_path)) {
    ui_path <- file.path(
      rprojroot::find_package_root_file(),
      "inst/apps/032-client-data-and-query-string/ui.R"
    )
  }
  expect_true(file.exists(ui_path))

  ui_source <- paste(readLines(ui_path, warn = FALSE), collapse = "\n")
  expect_false(
    grepl("cd08188abc278d3fb2fee5b96fbff85056b59085", ui_source, fixed = TRUE)
  )

  captured_js <- NULL
  ui_env <- new.env(parent = asNamespace("shiny"))
  ui_env$`::` <- function(pkg, name) {
    pkg_name <- as.character(substitute(pkg))
    fn_name <- as.character(substitute(name))
    is_jster_js <- identical(pkg_name, "shinyjster") &&
      identical(fn_name, "shinyjster_js")
    if (is_jster_js) {
      return(function(...) {
        captured_js <<- paste(c(...), collapse = "\n")
        NULL
      })
    }
    getExportedValue(pkg_name, fn_name)
  }

  ui_obj <- source(ui_path, local = ui_env)$value
  rendered <- getExportedValue("htmltools", "renderTags")(ui_obj)

  expect_length(rendered$singletons, 1L)
  expect_true(nzchar(rendered$singletons))
  expect_identical(ui_env$expected_singleton, rendered$singletons)
  expect_true(
    grepl(
      sprintf("is_equal('singletons', '%s')", rendered$singletons),
      captured_js,
      fixed = TRUE
    )
  )
})
