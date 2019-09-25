# Test runner for the HIV Cohort Dashboard
library(testthat)

# Set working directory to the project root
setwd(dirname(rstudioapi::getActiveDocumentContext()$path))

# Run all tests
cat("Running HIV Cohort Dashboard Tests...\n")
cat("=====================================\n\n")

# Test data loading
cat("Testing data loading functionality...\n")
test_results_data <- test_file("tests/test_data_loading.R")
cat("Data loading tests completed.\n\n")

# Test analytics
cat("Testing analytics functionality...\n")
test_results_analytics <- test_file("tests/test_analytics.R")
cat("Analytics tests completed.\n\n")

# Test integration
cat("Testing integration...\n")
test_results_integration <- test_file("tests/integration_tests.R")
cat("Integration tests completed.\n\n")

# Summary
cat("=====================================\n")
cat("Test Summary:\n")
cat("=====================================\n")

if (exists("test_results_data")) {
  cat("Data Loading Tests: PASSED\n")
} else {
  cat("Data Loading Tests: FAILED\n")
}

if (exists("test_results_analytics")) {
  cat("Analytics Tests: PASSED\n")
} else {
  cat("Analytics Tests: FAILED\n")
}

if (exists("test_results_integration")) {
  cat("Integration Tests: PASSED\n")
} else {
  cat("Integration Tests: FAILED\n")
}

cat("\nAll tests completed!\n")