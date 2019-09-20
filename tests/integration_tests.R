# Integration tests for the HIV Cohort Dashboard
library(testthat)
library(shiny)
library(shinydashboard)

# Test that the app can be loaded
test_that("App loads without errors", {
  expect_silent({
    source("../app.R", local = TRUE)
  })
})

# Test that all required packages are available
test_that("Required packages are loaded", {
  required_packages <- c("shiny", "shinydashboard", "tidyverse", "survival", 
                        "DT", "plotly", "leaflet", "shinyWidgets", "lubridate", 
                        "scales", "RColorBrewer", "viridis", "DBI")
  
  for (pkg in required_packages) {
    expect_true(requireNamespace(pkg, quietly = TRUE), 
                info = paste("Package", pkg, "is not available"))
  }
})

# Test database connection function
test_that("Database connection function works", {
  # Test that the function exists and can be called
  expect_true(exists("get_db_connection"))
  
  # Test that it returns NULL when database is not available (expected behavior)
  result <- get_db_connection()
  expect_true(is.null(result))
})

# Test sample data loading
test_that("Sample data loading function works", {
  expect_true(exists("load_sample_data"))
  
  sample_data <- load_sample_data()
  
  expect_true(is.list(sample_data))
  expect_true(length(sample_data) == 4)
  expect_true(all(c("patients", "encounters", "lab_results", "facilities") %in% names(sample_data)))
})

# Test UI components
test_that("UI components are properly defined", {
  # Test that UI can be created
  expect_silent({
    ui_test <- dashboardPage(
      dashboardHeader(title = "Test"),
      dashboardSidebar(),
      dashboardBody()
    )
  })
})

# Test that the main app structure is valid
test_that("App structure is valid", {
  # Test that the app can be created (without running it)
  expect_silent({
    # This tests the structure without actually running the app
    app_ui <- ui
    app_server <- server
  })
})

# Test data export functionality
test_that("Data export functions work", {
  sample_data <- load_sample_data()
  
  # Test CSV export
  temp_file <- tempfile(fileext = ".csv")
  write.csv(sample_data$patients, temp_file, row.names = FALSE)
  
  expect_true(file.exists(temp_file))
  expect_true(file.size(temp_file) > 0)
  
  # Clean up
  unlink(temp_file)
})

# Test configuration loading
test_that("Configuration file exists and is readable", {
  config_file <- "../config.yml"
  expect_true(file.exists(config_file))
  
  # Test that it can be read
  expect_silent({
    config_content <- readLines(config_file)
  })
  
  expect_true(length(config_content) > 0)
})

# Test Docker configuration
test_that("Docker files exist", {
  expect_true(file.exists("../Dockerfile"))
  expect_true(file.exists("../docker-compose.yml"))
  expect_true(file.exists("../shiny-server.conf"))
})

# Test that all required directories exist
test_that("Required directories exist", {
  expect_true(dir.exists("../sql"))
  expect_true(dir.exists("../tests"))
})

# Test that sample data has reasonable values
test_that("Sample data has reasonable values", {
  sample_data <- load_sample_data()
  
  # Test patient data
  expect_true(all(sample_data$patients$age_at_enrollment >= 18))
  expect_true(all(sample_data$patients$age_at_enrollment <= 100))
  expect_true(all(sample_data$patients$gender %in% c("M", "F")))
  expect_true(all(sample_data$patients$baseline_cd4 > 0))
  expect_true(all(sample_data$patients$baseline_viral_load > 0))
  
  # Test encounter data
  expect_true(all(sample_data$encounters$encounter_type %in% 
                  c("Clinical", "Pharmacy", "Laboratory", "Adherence")))
  
  # Test lab results
  expect_true(all(sample_data$lab_results$test_type %in% 
                  c("CD4", "Viral Load", "Hematology", "Chemistry")))
  expect_true(all(sample_data$lab_results$test_value > 0))
  expect_true(is.logical(sample_data$lab_results$is_undetectable))
  
  # Test facilities
  expect_true(all(sample_data$facilities$facility_type %in% 
                  c("Hospital", "Health Center", "Clinic", "Pharmacy")))
  expect_true(all(sample_data$facilities$latitude >= -90 & sample_data$facilities$latitude <= 90))
  expect_true(all(sample_data$facilities$longitude >= -180 & sample_data$facilities$longitude <= 180))
})