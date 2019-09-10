# Sample Data Download Script for HIV Cohort Dashboard
# This script generates and downloads sample data for testing the dashboard

library(tidyverse)
library(lubridate)

# Set seed for reproducible data
set.seed(123)

# Generate sample data
generate_sample_data <- function(n_patients = 1000, n_encounters = 5000, n_lab_results = 3000) {
  
  # Generate facilities
  facilities <- data.frame(
    facility_id = c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005", "FAC006", "FAC007", "FAC008"),
    facility_name = c(
      "Kampala Central Hospital", "Mulago National Referral Hospital", 
      "Jinja Regional Hospital", "Mbarara Regional Hospital", "Gulu Regional Hospital",
      "Mbale Regional Hospital", "Arua Regional Hospital", "Fort Portal Regional Hospital"
    ),
    district = c("Kampala", "Kampala", "Jinja", "Mbarara", "Gulu", "Mbale", "Arua", "Fort Portal"),
    region = c("Central", "Central", "Eastern", "Western", "Northern", "Eastern", "Northern", "Western"),
    facility_type = c("Hospital", "Hospital", "Hospital", "Hospital", "Hospital", "Hospital", "Hospital", "Hospital"),
    latitude = c(0.3476, 0.3476, 0.4244, -0.6100, 2.7800, 1.0800, 3.0300, 0.6700),
    longitude = c(32.5825, 32.5825, 33.2042, 30.6500, 32.3000, 34.1800, 30.9100, 30.2700),
    stringsAsFactors = FALSE
  )
  
  # Generate patients
  patients <- data.frame(
    patient_id = paste0("PAT", sprintf("%06d", 1:n_patients)),
    facility_id = sample(facilities$facility_id, n_patients, replace = TRUE, 
                       prob = c(0.3, 0.2, 0.15, 0.1, 0.1, 0.05, 0.05, 0.05)),
    age_at_enrollment = sample(18:65, n_patients, replace = TRUE),
    gender = sample(c("M", "F"), n_patients, replace = TRUE, prob = c(0.4, 0.6)),
    enrollment_date = sample(seq(as.Date("2020-01-01"), as.Date("2023-12-31"), by = "day"), 
                            n_patients, replace = TRUE),
    enrollment_reason = sample(c("New", "Transfer", "Re-enrollment"), n_patients, replace = TRUE, 
                             prob = c(0.7, 0.2, 0.1)),
    baseline_cd4 = sample(50:500, n_patients, replace = TRUE),
    baseline_viral_load = runif(n_patients, 1000, 100000),
    stringsAsFactors = FALSE
  )
  
  # Generate encounters
  encounters <- data.frame(
    encounter_id = paste0("ENC", sprintf("%06d", 1:n_encounters)),
    patient_id = sample(patients$patient_id, n_encounters, replace = TRUE),
    facility_id = sample(facilities$facility_id, n_encounters, replace = TRUE),
    encounter_date = sample(seq(as.Date("2020-01-01"), as.Date("2023-12-31"), by = "day"), 
                           n_encounters, replace = TRUE),
    encounter_type = sample(c("Clinical", "Pharmacy", "Laboratory", "Adherence"), 
                          n_encounters, replace = TRUE, 
                          prob = c(0.4, 0.3, 0.2, 0.1)),
    provider_id = paste0("PROV", sprintf("%03d", sample(1:50, n_encounters, replace = TRUE))),
    stringsAsFactors = FALSE
  )
  
  # Generate lab results
  lab_results <- data.frame(
    lab_id = paste0("LAB", sprintf("%06d", 1:n_lab_results)),
    patient_id = sample(patients$patient_id, n_lab_results, replace = TRUE),
    facility_id = sample(facilities$facility_id, n_lab_results, replace = TRUE),
    test_date = sample(seq(as.Date("2020-01-01"), as.Date("2023-12-31"), by = "day"), 
                      n_lab_results, replace = TRUE),
    test_type = sample(c("CD4", "Viral Load", "Hematology", "Chemistry"), n_lab_results, replace = TRUE,
                      prob = c(0.3, 0.3, 0.2, 0.2)),
    test_value = runif(n_lab_results, 10, 1000),
    test_unit = sample(c("cells/mm3", "copies/mL", "g/dL", "mg/dL"), n_lab_results, replace = TRUE),
    is_undetectable = sample(c(TRUE, FALSE), n_lab_results, replace = TRUE, prob = c(0.3, 0.7)),
    stringsAsFactors = FALSE
  )
  
  # Generate pharmacy refills
  pharmacy_refills <- data.frame(
    refill_id = paste0("REF", sprintf("%06d", 1:(n_encounters * 0.3))),
    patient_id = sample(patients$patient_id, n_encounters * 0.3, replace = TRUE),
    facility_id = sample(facilities$facility_id, n_encounters * 0.3, replace = TRUE),
    refill_date = sample(seq(as.Date("2020-01-01"), as.Date("2023-12-31"), by = "day"), 
                        n_encounters * 0.3, replace = TRUE),
    medication = sample(c("TDF/3TC/EFV", "TDF/3TC/DTG", "TDF/3TC/ATV/r", "ABC/3TC/DTG"), 
                       n_encounters * 0.3, replace = TRUE),
    quantity_dispensed = sample(c(30, 60, 90), n_encounters * 0.3, replace = TRUE),
    days_supply = sample(c(30, 60, 90), n_encounters * 0.3, replace = TRUE),
    next_appointment_date = sample(seq(as.Date("2020-01-01"), as.Date("2024-12-31"), by = "day"), 
                                  n_encounters * 0.3, replace = TRUE),
    stringsAsFactors = FALSE
  )
  
  return(list(
    patients = patients,
    encounters = encounters,
    lab_results = lab_results,
    facilities = facilities,
    pharmacy_refills = pharmacy_refills
  ))
}

# Generate and save sample data
cat("Generating sample data for HIV Cohort Dashboard...\n")

# Create data directory if it doesn't exist
if (!dir.exists("data")) {
  dir.create("data")
}

# Generate sample data
sample_data <- generate_sample_data()

# Save data as CSV files
write.csv(sample_data$patients, "data/patients.csv", row.names = FALSE)
write.csv(sample_data$encounters, "data/encounters.csv", row.names = FALSE)
write.csv(sample_data$lab_results, "data/lab_results.csv", row.names = FALSE)
write.csv(sample_data$facilities, "data/facilities.csv", row.names = FALSE)
write.csv(sample_data$pharmacy_refills, "data/pharmacy_refills.csv", row.names = FALSE)

# Create data dictionary
data_dictionary <- data.frame(
  table_name = c("patients", "encounters", "lab_results", "facilities", "pharmacy_refills"),
  description = c(
    "Patient demographic and enrollment information",
    "Clinical encounters and visits",
    "Laboratory test results",
    "Healthcare facility information",
    "Pharmacy refill records"
  ),
  primary_key = c("patient_id", "encounter_id", "lab_id", "facility_id", "refill_id"),
  row_count = c(
    nrow(sample_data$patients),
    nrow(sample_data$encounters),
    nrow(sample_data$lab_results),
    nrow(sample_data$facilities),
    nrow(sample_data$pharmacy_refills)
  )
)

write.csv(data_dictionary, "data/data_dictionary.csv", row.names = FALSE)

# Create SQL import script
sql_script <- paste0("
-- HIV Cohort Sample Data Import Script
-- Generated on: ", Sys.Date(), "

USE hiv_cohort;

-- Import patients
LOAD DATA LOCAL INFILE 'data/patients.csv'
INTO TABLE patients
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS;

-- Import encounters
LOAD DATA LOCAL INFILE 'data/encounters.csv'
INTO TABLE encounters
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS;

-- Import lab results
LOAD DATA LOCAL INFILE 'data/lab_results.csv'
INTO TABLE lab_results
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS;

-- Import facilities
LOAD DATA LOCAL INFILE 'data/facilities.csv'
INTO TABLE facilities
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS;

-- Import pharmacy refills
LOAD DATA LOCAL INFILE 'data/pharmacy_refills.csv'
INTO TABLE pharmacy_refills
FIELDS TERMINATED BY ','
ENCLOSED BY '\"'
LINES TERMINATED BY '\\n'
IGNORE 1 ROWS;
")

writeLines(sql_script, "data/import_sample_data.sql")

cat("Sample data generated successfully!\n")
cat("Files created:\n")
cat("- data/patients.csv (", nrow(sample_data$patients), " rows)\n")
cat("- data/encounters.csv (", nrow(sample_data$encounters), " rows)\n")
cat("- data/lab_results.csv (", nrow(sample_data$lab_results), " rows)\n")
cat("- data/facilities.csv (", nrow(sample_data$facilities), " rows)\n")
cat("- data/pharmacy_refills.csv (", nrow(sample_data$pharmacy_refills), " rows)\n")
cat("- data/data_dictionary.csv\n")
cat("- data/import_sample_data.sql\n")
cat("\nTo import this data into your database, run:\n")
cat("mysql -u hiv_user -p hiv_cohort < data/import_sample_data.sql\n")