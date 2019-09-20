# Test data loading functionality
library(testthat)

# Test data loading functions
test_that("Sample data loads correctly", {
  # Source the app functions
  source("../app.R", local = TRUE)
  
  # Test that sample data loads
  sample_data <- load_sample_data()
  
  expect_true(is.list(sample_data))
  expect_true("patients" %in% names(sample_data))
  expect_true("encounters" %in% names(sample_data))
  expect_true("lab_results" %in% names(sample_data))
  expect_true("facilities" %in% names(sample_data))
  
  # Test data structure
  expect_true(nrow(sample_data$patients) > 0)
  expect_true(nrow(sample_data$encounters) > 0)
  expect_true(nrow(sample_data$lab_results) > 0)
  expect_true(nrow(sample_data$facilities) > 0)
  
  # Test required columns
  expect_true("patient_id" %in% names(sample_data$patients))
  expect_true("encounter_id" %in% names(sample_data$encounters))
  expect_true("lab_id" %in% names(sample_data$lab_results))
  expect_true("facility_id" %in% names(sample_data$facilities))
})

test_that("Data types are correct", {
  sample_data <- load_sample_data()
  
  # Test patient data types
  expect_true(is.character(sample_data$patients$patient_id))
  expect_true(is.numeric(sample_data$patients$age_at_enrollment))
  expect_true(is.character(sample_data$patients$gender))
  expect_true(inherits(sample_data$patients$enrollment_date, "Date"))
  
  # Test encounter data types
  expect_true(is.character(sample_data$encounters$encounter_id))
  expect_true(inherits(sample_data$encounters$encounter_date, "Date"))
  expect_true(is.character(sample_data$encounters$encounter_type))
  
  # Test lab results data types
  expect_true(is.character(sample_data$lab_results$lab_id))
  expect_true(inherits(sample_data$lab_results$test_date, "Date"))
  expect_true(is.numeric(sample_data$lab_results$test_value))
  expect_true(is.logical(sample_data$lab_results$is_undetectable))
})

test_that("Data relationships are valid", {
  sample_data <- load_sample_data()
  
  # Test that patient IDs in encounters exist in patients table
  encounter_patient_ids <- unique(sample_data$encounters$patient_id)
  patient_ids <- unique(sample_data$patients$patient_id)
  expect_true(all(encounter_patient_ids %in% patient_ids))
  
  # Test that patient IDs in lab results exist in patients table
  lab_patient_ids <- unique(sample_data$lab_results$patient_id)
  expect_true(all(lab_patient_ids %in% patient_ids))
  
  # Test that facility IDs are consistent
  encounter_facility_ids <- unique(sample_data$encounters$facility_id)
  lab_facility_ids <- unique(sample_data$lab_results$facility_id)
  patient_facility_ids <- unique(sample_data$patients$facility_id)
  facility_ids <- unique(sample_data$facilities$facility_id)
  
  expect_true(all(encounter_facility_ids %in% facility_ids))
  expect_true(all(lab_facility_ids %in% facility_ids))
  expect_true(all(patient_facility_ids %in% facility_ids))
})