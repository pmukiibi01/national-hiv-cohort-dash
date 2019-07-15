# National HIV Cohort Outcomes Dashboard

A comprehensive R Shiny dashboard for tracking HIV patient retention, viral suppression, and loss-to-follow-up analytics across healthcare facilities.

## Overview

This dashboard provides healthcare administrators and program managers with real-time insights into HIV cohort outcomes, enabling data-driven decision making for improving patient care and program effectiveness.

## Features

### 📊 Key Metrics
- **Patient Retention Tracking**: Monitor 12-month retention rates across facilities
- **Viral Suppression Monitoring**: Track viral load suppression rates over time
- **Loss-to-Follow-up Analysis**: Identify patients at risk of dropping out of care
- **Cohort Analytics**: Comprehensive cohort flow analysis and characteristics

### 🏥 Facility Performance
- **Geographic Distribution**: Interactive map showing facility locations
- **Facility Comparison**: Performance metrics comparison across sites
- **Retention by Facility**: Site-specific retention rate analysis

### 📈 Analytics & Reporting
- **Kaplan-Meier Survival Curves**: Statistical analysis of patient retention
- **Demographic Analysis**: Viral suppression by age and gender
- **Risk Factor Identification**: Factors associated with loss to follow-up
- **Data Export**: Download reports in CSV format

## Technology Stack

- **Frontend**: R Shiny with shinydashboard
- **Backend**: R with tidyverse, survival analysis
- **Database**: MySQL 8.0
- **Visualization**: Plotly, Leaflet maps
- **Containerization**: Docker & Docker Compose

## Quick Start

### Prerequisites
- Docker and Docker Compose installed
- At least 4GB RAM available
- Port 3838 and 3306 available

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd national-hiv-cohort-dash
   ```

2. **Start the application**
   ```bash
   docker-compose up -d
   ```

3. **Access the dashboard**
   - Open your browser and navigate to: `http://localhost:3838`
   - The dashboard will be available immediately with sample data

### First-time Setup

The application includes sample data for demonstration. For production use:

1. **Configure database connection** in `config.yml`
2. **Import your data** into the MySQL database
3. **Update facility information** in the facilities table

## Data Structure

### Required Tables

#### Patients Table
- `patient_id`: Unique patient identifier
- `facility_id`: Associated healthcare facility
- `age_at_enrollment`: Patient age when enrolled
- `gender`: Patient gender (M/F/Other)
- `enrollment_date`: Date of enrollment in program
- `enrollment_reason`: New/Transfer/Re-enrollment
- `baseline_cd4`: Initial CD4 count
- `baseline_viral_load`: Initial viral load

#### Encounters Table
- `encounter_id`: Unique encounter identifier
- `patient_id`: Reference to patient
- `facility_id`: Facility where encounter occurred
- `encounter_date`: Date of encounter
- `encounter_type`: Clinical/Pharmacy/Laboratory/Adherence
- `provider_id`: Healthcare provider identifier

#### Lab Results Table
- `lab_id`: Unique lab result identifier
- `patient_id`: Reference to patient
- `test_date`: Date of laboratory test
- `test_type`: CD4/Viral Load/Hematology/Chemistry
- `test_value`: Numeric test result
- `is_undetectable`: Boolean for viral suppression

#### Facilities Table
- `facility_id`: Unique facility identifier
- `facility_name`: Name of healthcare facility
- `district`: Administrative district
- `region`: Administrative region
- `facility_type`: Hospital/Health Center/Clinic/Pharmacy
- `latitude`, `longitude`: Geographic coordinates

## Dashboard Sections

### 1. Overview
- Key performance indicators
- Patient enrollment trends
- Geographic distribution map

### 2. Retention Analysis
- Kaplan-Meier survival curves
- Retention rates by facility
- Time-to-event analysis

### 3. Viral Suppression
- Suppression rate trends over time
- Demographic breakdowns
- Facility-level performance

### 4. Loss to Follow-up
- LTFU risk analysis
- Risk factor identification
- Predictive modeling

### 5. Cohort Analytics
- Cohort flow diagrams
- Patient characteristics
- Outcome tracking

### 6. Facility Performance
- Comparative metrics
- Performance rankings
- Quality indicators

### 7. Data Export
- CSV data downloads
- Custom report generation
- Data sharing capabilities

## Configuration

### Environment Variables
```bash
DB_HOST=mysql
DB_PORT=3306
DB_NAME=hiv_cohort
DB_USER=hiv_user
DB_PASSWORD=hiv_password
```

### Database Configuration
Update `config.yml` for production settings:
```yaml
production:
  database:
    host: "${DB_HOST}"
    port: "${DB_PORT}"
    dbname: "${DB_NAME}"
    user: "${DB_USER}"
    password: "${DB_PASSWORD}"
```

## Development

### Running Tests
```bash
# Run R tests
docker-compose exec hiv-dashboard R -e "testthat::test_dir('tests')"

# Run integration tests
docker-compose exec hiv-dashboard R -e "source('tests/integration_tests.R')"
```

### Adding New Features
1. Update the R Shiny application in `app.R`
2. Add corresponding database tables if needed
3. Update the Docker configuration if new R packages are required
4. Test thoroughly with sample data

## API Endpoints

The dashboard provides several data export endpoints:
- `/api/patients` - Patient data export
- `/api/encounters` - Encounter data export
- `/api/lab_results` - Laboratory results export
- `/api/retention` - Retention analysis export

## Troubleshooting

### Common Issues

1. **Database Connection Failed**
   - Ensure MySQL container is running: `docker-compose ps`
   - Check database credentials in `config.yml`
   - Verify network connectivity between containers

2. **Dashboard Not Loading**
   - Check if port 3838 is available
   - Review container logs: `docker-compose logs hiv-dashboard`
   - Ensure all R packages are installed

3. **Performance Issues**
   - Increase Docker memory allocation
   - Optimize database queries
   - Consider data pagination for large datasets

### Logs and Monitoring
```bash
# View application logs
docker-compose logs -f hiv-dashboard

# View database logs
docker-compose logs -f mysql

# Check container status
docker-compose ps
```

## Security Considerations

- Change default database passwords in production
- Use environment variables for sensitive configuration
- Implement proper authentication if needed
- Regular security updates for Docker images

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For technical support or questions:
- Create an issue in the repository
- Check the troubleshooting section
- Review the logs for error messages

## Changelog

### Version 1.0.0
- Initial release with core dashboard functionality
- MySQL database integration
- Docker containerization
- Sample data for demonstration
- Basic analytics and reporting features