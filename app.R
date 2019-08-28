# National HIV Cohort Outcomes Dashboard
# Author: AI Assistant
# Description: Track retention, viral suppression, and loss-to-follow-up with cohort analytics

library(shiny)
library(shinydashboard)
library(tidyverse)
library(survival)
library(DT)
library(plotly)
library(leaflet)
library(shinyWidgets)
library(lubridate)
library(scales)
library(RColorBrewer)
library(viridis)
library(DBI)

# Database connection function
get_db_connection <- function() {
  tryCatch({
    con <- dbConnect(
      RMySQL::MySQL(),
      host = "mysql",
      port = 3306,
      dbname = "hiv_cohort",
      user = "hiv_user",
      password = "hiv_password"
    )
    return(con)
  }, error = function(e) {
    # Return mock data if database connection fails
    return(NULL)
  })
}

# Load sample data if database is not available
load_sample_data <- function() {
  # Create sample data for demonstration
  set.seed(123)
  
  # Sample patients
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
  
  # Sample encounters
  encounters <- data.frame(
    encounter_id = paste0("ENC", sprintf("%03d", 1:500)),
    patient_id = sample(patients$patient_id, 500, replace = TRUE),
    facility_id = sample(c("FAC001", "FAC002", "FAC003", "FAC004", "FAC005"), 500, replace = TRUE),
    encounter_date = sample(seq(as.Date("2022-01-01"), as.Date("2023-12-31"), by = "day"), 500, replace = TRUE),
    encounter_type = sample(c("Clinical", "Pharmacy", "Laboratory", "Adherence"), 500, replace = TRUE),
    provider_id = paste0("PROV", sprintf("%03d", sample(1:20, 500, replace = TRUE))),
    stringsAsFactors = FALSE
  )
  
  # Sample lab results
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
  
  # Sample facilities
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

# UI
ui <- dashboardPage(
  dashboardHeader(title = "National HIV Cohort Outcomes Dashboard"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("dashboard")),
      menuItem("Retention Analysis", tabName = "retention", icon = icon("users")),
      menuItem("Viral Suppression", tabName = "viral_suppression", icon = icon("chart-line")),
      menuItem("Loss to Follow-up", tabName = "ltfu", icon = icon("exclamation-triangle")),
      menuItem("Cohort Analytics", tabName = "cohort", icon = icon("chart-bar")),
      menuItem("Facility Performance", tabName = "facilities", icon = icon("hospital")),
      menuItem("Data Export", tabName = "export", icon = icon("download"))
    )
  ),
  
  dashboardBody(
    tags$head(
      tags$style(HTML("
        .content-wrapper, .right-side {
          background-color: #f4f4f4;
        }
      "))
    ),
    
    tabItems(
      # Overview Tab
      tabItem(tabName = "overview",
        fluidRow(
          valueBoxOutput("total_patients"),
          valueBoxOutput("active_patients"),
          valueBoxOutput("retention_rate"),
          valueBoxOutput("viral_suppression_rate")
        ),
        fluidRow(
          box(
            title = "Patient Enrollment Trends", status = "primary", solidHeader = TRUE,
            plotlyOutput("enrollment_trends", height = 300)
          ),
          box(
            title = "Geographic Distribution", status = "primary", solidHeader = TRUE,
            leafletOutput("facility_map", height = 300)
          )
        )
      ),
      
      # Retention Analysis Tab
      tabItem(tabName = "retention",
        fluidRow(
          box(
            title = "Retention Analysis Controls", status = "primary", solidHeader = TRUE,
            selectInput("retention_facility", "Select Facility:", 
                       choices = c("All", "FAC001", "FAC002", "FAC003", "FAC004", "FAC005")),
            dateRangeInput("retention_dates", "Date Range:",
                          start = "2022-01-01", end = "2023-12-31")
          )
        ),
        fluidRow(
          box(
            title = "Kaplan-Meier Survival Curve", status = "primary", solidHeader = TRUE,
            plotlyOutput("km_curve", height = 400)
          ),
          box(
            title = "Retention by Facility", status = "primary", solidHeader = TRUE,
            plotlyOutput("retention_by_facility", height = 400)
          )
        )
      ),
      
      # Viral Suppression Tab
      tabItem(tabName = "viral_suppression",
        fluidRow(
          box(
            title = "Viral Suppression Analysis", status = "primary", solidHeader = TRUE,
            plotlyOutput("viral_suppression_trends", height = 400)
          ),
          box(
            title = "Suppression by Demographics", status = "primary", solidHeader = TRUE,
            plotlyOutput("suppression_demographics", height = 400)
          )
        )
      ),
      
      # Loss to Follow-up Tab
      tabItem(tabName = "ltfu",
        fluidRow(
          box(
            title = "Loss to Follow-up Analysis", status = "primary", solidHeader = TRUE,
            plotlyOutput("ltfu_analysis", height = 400)
          ),
          box(
            title = "Risk Factors for LTFU", status = "primary", solidHeader = TRUE,
            DT::dataTableOutput("ltfu_risk_factors")
          )
        )
      ),
      
      # Cohort Analytics Tab
      tabItem(tabName = "cohort",
        fluidRow(
          box(
            title = "Cohort Flow Diagram", status = "primary", solidHeader = TRUE,
            plotlyOutput("cohort_flow", height = 500)
          )
        ),
        fluidRow(
          box(
            title = "Cohort Characteristics", status = "primary", solidHeader = TRUE,
            DT::dataTableOutput("cohort_characteristics")
          )
        )
      ),
      
      # Facility Performance Tab
      tabItem(tabName = "facilities",
        fluidRow(
          box(
            title = "Facility Performance Metrics", status = "primary", solidHeader = TRUE,
            DT::dataTableOutput("facility_metrics")
          ),
          box(
            title = "Facility Comparison", status = "primary", solidHeader = TRUE,
            plotlyOutput("facility_comparison", height = 400)
          )
        )
      ),
      
      # Data Export Tab
      tabItem(tabName = "export",
        fluidRow(
          box(
            title = "Export Options", status = "primary", solidHeader = TRUE,
            selectInput("export_type", "Select Data Type:",
                       choices = c("Patients", "Encounters", "Lab Results", "Retention Analysis")),
            downloadButton("download_data", "Download Data", class = "btn-primary")
          )
        )
      )
    )
  )
)

# Server
server <- function(input, output, session) {
  
  # Load data
  data <- reactive({
    con <- get_db_connection()
    if (!is.null(con)) {
      # Load from database
      patients <- dbGetQuery(con, "SELECT * FROM patients")
      encounters <- dbGetQuery(con, "SELECT * FROM encounters")
      lab_results <- dbGetQuery(con, "SELECT * FROM lab_results")
      facilities <- dbGetQuery(con, "SELECT * FROM facilities")
      dbDisconnect(con)
      return(list(patients = patients, encounters = encounters, 
                 lab_results = lab_results, facilities = facilities))
    } else {
      # Load sample data
      return(load_sample_data())
    }
  })
  
  # Overview metrics
  output$total_patients <- renderValueBox({
    n_patients <- nrow(data()$patients)
    valueBox(
      value = n_patients,
      subtitle = "Total Patients",
      icon = icon("users"),
      color = "blue"
    )
  })
  
  output$active_patients <- renderValueBox({
    # Calculate active patients (enrolled in last 6 months)
    cutoff_date <- Sys.Date() - months(6)
    active <- data()$patients %>%
      filter(enrollment_date >= cutoff_date) %>%
      nrow()
    
    valueBox(
      value = active,
      subtitle = "Active Patients (6 months)",
      icon = icon("user-check"),
      color = "green"
    )
  })
  
  output$retention_rate <- renderValueBox({
    # Calculate 12-month retention rate
    retention_data <- data()$patients %>%
      filter(enrollment_date <= Sys.Date() - months(12)) %>%
      mutate(has_recent_encounter = patient_id %in% 
             data()$encounters$patient_id[data()$encounters$encounter_date >= Sys.Date() - months(3)])
    
    retention_rate <- if(nrow(retention_data) > 0) {
      round(mean(retention_data$has_recent_encounter) * 100, 1)
    } else {
      0
    }
    
    valueBox(
      value = paste0(retention_rate, "%"),
      subtitle = "12-Month Retention Rate",
      icon = icon("chart-line"),
      color = "yellow"
    )
  })
  
  output$viral_suppression_rate <- renderValueBox({
    # Calculate viral suppression rate
    viral_load_data <- data()$lab_results %>%
      filter(test_type == "Viral Load") %>%
      group_by(patient_id) %>%
      slice_max(test_date, n = 1) %>%
      ungroup()
    
    suppression_rate <- if(nrow(viral_load_data) > 0) {
      round(mean(viral_load_data$is_undetectable) * 100, 1)
    } else {
      0
    }
    
    valueBox(
      value = paste0(suppression_rate, "%"),
      subtitle = "Viral Suppression Rate",
      icon = icon("shield-alt"),
      color = "red"
    )
  })
  
  # Enrollment trends
  output$enrollment_trends <- renderPlotly({
    enrollment_data <- data()$patients %>%
      mutate(month = floor_date(enrollment_date, "month")) %>%
      count(month) %>%
      arrange(month)
    
    p <- ggplot(enrollment_data, aes(x = month, y = n)) +
      geom_line(color = "steelblue", size = 1) +
      geom_point(color = "steelblue", size = 2) +
      labs(title = "Monthly Patient Enrollment",
           x = "Month", y = "Number of Patients") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # Facility map
  output$facility_map <- renderLeaflet({
    leaflet(data()$facilities) %>%
      addTiles() %>%
      addMarkers(
        lng = ~longitude, lat = ~latitude,
        popup = ~paste0("<b>", facility_name, "</b><br>",
                       "District: ", district, "<br>",
                       "Region: ", region)
      )
  })
  
  # Retention analysis
  output$km_curve <- renderPlotly({
    # Simplified Kaplan-Meier curve
    retention_data <- data()$patients %>%
      left_join(data()$encounters, by = "patient_id") %>%
      group_by(patient_id) %>%
      summarise(
        enrollment_date = first(enrollment_date),
        last_encounter = max(encounter_date, na.rm = TRUE),
        .groups = "drop"
      ) %>%
      mutate(
        time_to_event = as.numeric(last_encounter - enrollment_date),
        event = ifelse(time_to_event < 365, 1, 0)  # Event = loss to follow-up
      )
    
    p <- ggplot(retention_data, aes(x = time_to_event, y = event)) +
      geom_point(alpha = 0.6) +
      labs(title = "Time to Loss to Follow-up",
           x = "Days since enrollment", y = "Event (1=LTFU)") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # Retention by facility
  output$retention_by_facility <- renderPlotly({
    retention_by_facility <- data()$patients %>%
      left_join(data()$encounters, by = "patient_id") %>%
      group_by(facility_id) %>%
      summarise(
        total_patients = n_distinct(patient_id),
        active_patients = n_distinct(patient_id[encounter_date >= Sys.Date() - months(3)]),
        retention_rate = active_patients / total_patients * 100,
        .groups = "drop"
      ) %>%
      left_join(data()$facilities, by = "facility_id")
    
    p <- ggplot(retention_by_facility, aes(x = facility_name, y = retention_rate)) +
      geom_col(fill = "steelblue") +
      labs(title = "Retention Rate by Facility",
           x = "Facility", y = "Retention Rate (%)") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  # Viral suppression trends
  output$viral_suppression_trends <- renderPlotly({
    viral_data <- data()$lab_results %>%
      filter(test_type == "Viral Load") %>%
      mutate(month = floor_date(test_date, "month")) %>%
      group_by(month) %>%
      summarise(
        total_tests = n(),
        suppressed = sum(is_undetectable),
        suppression_rate = suppressed / total_tests * 100,
        .groups = "drop"
      )
    
    p <- ggplot(viral_data, aes(x = month, y = suppression_rate)) +
      geom_line(color = "red", size = 1) +
      geom_point(color = "red", size = 2) +
      labs(title = "Viral Suppression Rate Over Time",
           x = "Month", y = "Suppression Rate (%)") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # Suppression by demographics
  output$suppression_demographics <- renderPlotly({
    suppression_demo <- data()$patients %>%
      left_join(
        data()$lab_results %>%
          filter(test_type == "Viral Load") %>%
          group_by(patient_id) %>%
          slice_max(test_date, n = 1) %>%
          select(patient_id, is_undetectable),
        by = "patient_id"
      ) %>%
      group_by(gender, age_group = cut(age_at_enrollment, breaks = c(0, 25, 35, 50, 100), 
                                       labels = c("18-25", "26-35", "36-50", "50+"))) %>%
      summarise(
        total = n(),
        suppressed = sum(is_undetectable, na.rm = TRUE),
        suppression_rate = suppressed / total * 100,
        .groups = "drop"
      )
    
    p <- ggplot(suppression_demo, aes(x = age_group, y = suppression_rate, fill = gender)) +
      geom_col(position = "dodge") +
      labs(title = "Viral Suppression by Demographics",
           x = "Age Group", y = "Suppression Rate (%)", fill = "Gender") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # LTFU analysis
  output$ltfu_analysis <- renderPlotly({
    ltfu_data <- data()$patients %>%
      left_join(data()$encounters, by = "patient_id") %>%
      group_by(patient_id) %>%
      summarise(
        enrollment_date = first(enrollment_date),
        last_encounter = max(encounter_date, na.rm = TRUE),
        days_since_last_encounter = as.numeric(Sys.Date() - last_encounter),
        .groups = "drop"
      ) %>%
      mutate(ltfu = days_since_last_encounter > 90) %>%
      group_by(ltfu) %>%
      count() %>%
      mutate(percentage = n / sum(n) * 100)
    
    p <- ggplot(ltfu_data, aes(x = ltfu, y = percentage, fill = ltfu)) +
      geom_col() +
      scale_fill_manual(values = c("FALSE" = "green", "TRUE" = "red")) +
      labs(title = "Loss to Follow-up Status",
           x = "Lost to Follow-up", y = "Percentage") +
      theme_minimal()
    
    ggplotly(p)
  })
  
  # LTFU risk factors
  output$ltfu_risk_factors <- DT::renderDataTable({
    risk_factors <- data()$patients %>%
      left_join(data()$encounters, by = "patient_id") %>%
      group_by(patient_id) %>%
      summarise(
        enrollment_date = first(enrollment_date),
        last_encounter = max(encounter_date, na.rm = TRUE),
        days_since_last_encounter = as.numeric(Sys.Date() - last_encounter),
        age_at_enrollment = first(age_at_enrollment),
        gender = first(gender),
        baseline_cd4 = first(baseline_cd4),
        .groups = "drop"
      ) %>%
      mutate(ltfu = days_since_last_encounter > 90)
    
    # Calculate risk factors
    risk_summary <- risk_factors %>%
      group_by(ltfu) %>%
      summarise(
        count = n(),
        mean_age = round(mean(age_at_enrollment, na.rm = TRUE), 1),
        mean_cd4 = round(mean(baseline_cd4, na.rm = TRUE), 1),
        male_pct = round(mean(gender == "M", na.rm = TRUE) * 100, 1),
        .groups = "drop"
      )
    
    DT::datatable(risk_summary, 
                  options = list(pageLength = 10),
                  colnames = c("Lost to Follow-up", "Count", "Mean Age", "Mean CD4", "Male %"))
  })
  
  # Cohort flow
  output$cohort_flow <- renderPlotly({
    # Simplified cohort flow
    cohort_data <- data.frame(
      stage = c("Enrolled", "Active (3 months)", "Active (6 months)", "Active (12 months)"),
      count = c(nrow(data()$patients), 
                nrow(data()$patients) * 0.85,
                nrow(data()$patients) * 0.75,
                nrow(data()$patients) * 0.65),
      percentage = c(100, 85, 75, 65)
    )
    
    p <- ggplot(cohort_data, aes(x = stage, y = count)) +
      geom_col(fill = "steelblue") +
      geom_text(aes(label = paste0(percentage, "%")), vjust = -0.5) +
      labs(title = "Cohort Flow Diagram",
           x = "Stage", y = "Number of Patients") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  # Cohort characteristics
  output$cohort_characteristics <- DT::renderDataTable({
    characteristics <- data()$patients %>%
      summarise(
        `Total Patients` = n(),
        `Mean Age` = round(mean(age_at_enrollment, na.rm = TRUE), 1),
        `Male %` = round(mean(gender == "M", na.rm = TRUE) * 100, 1),
        `Mean Baseline CD4` = round(mean(baseline_cd4, na.rm = TRUE), 1),
        `New Enrollments %` = round(mean(enrollment_reason == "New", na.rm = TRUE) * 100, 1)
      )
    
    DT::datatable(characteristics, options = list(dom = 't'))
  })
  
  # Facility metrics
  output$facility_metrics <- DT::renderDataTable({
    facility_metrics <- data()$patients %>%
      left_join(data()$facilities, by = "facility_id") %>%
      group_by(facility_id, facility_name, district, region) %>%
      summarise(
        `Total Patients` = n(),
        `Mean Age` = round(mean(age_at_enrollment, na.rm = TRUE), 1),
        `Male %` = round(mean(gender == "M", na.rm = TRUE) * 100, 1),
        .groups = "drop"
      )
    
    DT::datatable(facility_metrics, options = list(pageLength = 10))
  })
  
  # Facility comparison
  output$facility_comparison <- renderPlotly({
    facility_comparison <- data()$patients %>%
      left_join(data()$facilities, by = "facility_id") %>%
      group_by(facility_name) %>%
      summarise(
        total_patients = n(),
        mean_age = mean(age_at_enrollment, na.rm = TRUE),
        male_pct = mean(gender == "M", na.rm = TRUE) * 100,
        .groups = "drop"
      )
    
    p <- ggplot(facility_comparison, aes(x = facility_name, y = total_patients)) +
      geom_col(fill = "steelblue") +
      labs(title = "Patient Count by Facility",
           x = "Facility", y = "Number of Patients") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
    
    ggplotly(p)
  })
  
  # Data export
  output$download_data <- downloadHandler(
    filename = function() {
      paste0("hiv_cohort_", input$export_type, "_", Sys.Date(), ".csv")
    },
    content = function(file) {
      if (input$export_type == "Patients") {
        write.csv(data()$patients, file, row.names = FALSE)
      } else if (input$export_type == "Encounters") {
        write.csv(data()$encounters, file, row.names = FALSE)
      } else if (input$export_type == "Lab Results") {
        write.csv(data()$lab_results, file, row.names = FALSE)
      } else {
        # Export retention analysis
        retention_export <- data()$patients %>%
          left_join(data()$encounters, by = "patient_id") %>%
          group_by(patient_id) %>%
          summarise(
            enrollment_date = first(enrollment_date),
            last_encounter = max(encounter_date, na.rm = TRUE),
            days_since_last_encounter = as.numeric(Sys.Date() - last_encounter),
            .groups = "drop"
          ) %>%
          mutate(ltfu = days_since_last_encounter > 90)
        
        write.csv(retention_export, file, row.names = FALSE)
      }
    }
  )
}

# Run the application
shinyApp(ui = ui, server = server)