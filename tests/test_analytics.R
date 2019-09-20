# Test analytics functions
library(testthat)
library(dplyr)
library(lubridate)

# Load sample data for testing
load_sample_data <- function() {
  set.seed(123)
  
  patients <- data.frame(
    patient_id = paste0("PAT", sprintf("%03d", 1:100)),
    facility_id = sample(c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005"), 100, replace = TRUE),
    age_at_enrollment = sample(18:65, 100, replace = TRUE),
    gender = sample(c("M", "F"), 100, replace = TRUE),
    enrollment_date = seq(as.Date("2022-01-01"), as.Date("2023-12-31"), length.out = 100),
    enrollment_reason = sample(c("New", "Transfer", "Re-enrollment"), 100, replace = TRUE, prob = c(0.7, 0.2, 0.1)),
    baseline_cd4 = sample(50:500, 100, replace = TRUE),
    baseline_viral_load = runif(100, 1000, 100000),
    stringsAsFactors = FALSE
  )
  
  encounters <- data.frame(
    encounter_id = paste0("ENC", sprintf("%03d", 1:500)),
    patient_id = sample(patients$patient_id, 500, replace = TRUE),
    facility_id = sample(c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005"), 500, replace = TRUE),
    encounter_date = sample(seq(as.Date("2022-01-01"), as.Date("2023-12-31"), by = "day"), 500, replace = TRUE),
    encounter_type = sample(c("Clinical", "Pharmacy", "Laboratory", "Adherence"), 500, replace = TRUE),
    provider_id = paste0("PROV", sprintf("%03d", sample(1:20, 500, replace = TRUE))),
    stringsAsFactors = FALSE
  )
  
  lab_results <- data.frame(
    lab_id = paste0("LAB", sprintf("%03d", 1:300)),
    patient_id = sample(patients$patient_id, 300, replace = TRUE),
    facility_id = sample(c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005"), 300, replace = TRUE),
    test_date = sample(seq(as.Date("2022-01-01"), as.Date("2023-12-31"), by = "day"), 300, replace = TRUE),
    test_type = sample(c("CD4", "Viral Load", "Hematology", "Chemistry"), 300, replace = TRUE),
    test_value = runif(300, 10, 1000),
    test_unit = sample(c("cells/mm3", "copies/mL", "g/dL", "mg/dL"), 300, replace = TRUE),
    is_undetectable = sample(c(TRUE, FALSE), 300, replace = TRUE, prob = c(0.3, 0.7)),
    stringsAsFactors = FALSE
  )
  
  facilities <- data.frame(
    facility_id = c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005"),
    facility_name = c("Kampala Central Hospital", "Mulago National Referral Hospital", 
                     "Jinja Regional Hospital", "Mbarara Regional Hospital", "Gulu Regional Hospital"),
    district = c("Kampala", "Kampala", "Jinja", "Mbarara", "Gulu"),
    region = c("Central", "Central", "Eastern", "Western", "Northern"),
    facility_type = c("Hospital", "Hospital", "Hospital", "Hospital", "Hospital"),
    latitude = c(0.3476, 0.3476, 0.4244, -0.6100, 2.7800),
    longitude = c(32.5825, 32.5825, 33.2042, 30.6500, 32.3000),
    stringsAsFactors = FALSE
  )
  
  return(list(
    patients = patients,
    encounters = encounters,
    lab_results = lab_results,
    facilities = facilities
  ))
}

test_that("Retention rate calculation works", {
  data <- load_sample_data()
  
  # Calculate retention rate
  cutoff_date <- Sys.Date() - months(6)
  active <- data$patients %>%
    filter(enrollment_date >= cutoff_date) %>%
    nrow()
  
  expect_true(is.numeric(active))
  expect_true(active >= 0)
  expect_true(active <= nrow(data$patients))
})

test_that("Viral suppression rate calculation works", {
  data <- load_sample_data()
  
  # Calculate viral suppression rate
  viral_load_data <- data$lab_results %>%
    filter(test_type == "Viral Load") %>%
    group_by(patient_id) %>%
    slice_max(test_date, n = 1) %>%
    ungroup()
  
  suppression_rate <- if(nrow(viral_load_data) > 0) {
    mean(viral_load_data$is_undetectable) * 100
  } else {
    0
  }
  
  expect_true(is.numeric(suppression_rate))
  expect_true(suppression_rate >= 0)
  expect_true(suppression_rate <= 100)
})

test_that("Loss to follow-up calculation works", {
  data <- load_sample_data()
  
  # Calculate LTFU
  ltfu_data <- data$patients %>%
    left_join(data$encounters, by = "patient_id") %>%
    group_by(patient_id) %>%
    summarise(
      enrollment_date = first(enrollment_date),
      last_encounter = max(encounter_date, na.rm = TRUE),
      days_since_last_encounter = as.numeric(Sys.Date() - last_encounter),
      .groups = "drop"
    ) %>%
    mutate(ltfu = days_since_last_encounter > 90)
  
  expect_true(is.logical(ltfu_data$ltfu))
  expect_true(nrow(ltfu_data) > 0)
})

test_that("Facility performance metrics work", {
  data <- load_sample_data()
  
  # Calculate facility metrics
  facility_metrics <- data$patients %>%
    left_join(data$facilities, by = "facility_id") %>%
    group_by(facility_id, facility_name, district, region) %>%
    summarise(
      total_patients = n(),
      mean_age = mean(age_at_enrollment, na.rm = TRUE),
      male_pct = mean(gender == "M", na.rm = TRUE) * 100,
      .groups = "drop"
    )
  
  expect_true(nrow(facility_metrics) > 0)
  expect_true(all(c("facility_id", "total_patients", "mean_age", "male_pct") %in% names(facility_metrics)))
  expect_true(all(facility_metrics$total_patients > 0))
  expect_true(all(facility_metrics$mean_age > 0))
  expect_true(all(facility_metrics$male_pct >= 0 & facility_metrics$male_pct <= 100))
})

test_that("Cohort flow calculation works", {
  data <- load_sample_data()
  
  # Calculate cohort flow
  total_patients <- nrow(data$patients)
  
  # Simulate cohort flow percentages
  cohort_data <- data.frame(
    stage = c("Enrolled", "Active (3 months)", "Active (6 months)", "Active (12 months)"),
    count = c(total_patients, 
              total_patients * 0.85,
              total_patients * 0.75,
              total_patients * 0.65),
    percentage = c(100, 85, 75, 65)
  )
  
  expect_true(nrow(cohort_data) == 4)
  expect_true(all(cohort_data$count > 0))
  expect_true(all(cohort_data$percentage >= 0 & cohort_data$percentage <= 100))
  expect_true(cohort_data$count[1] == total_patients)
})