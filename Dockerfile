FROM rocker/shiny:4.3.0

# Install system dependencies
RUN apt-get update && apt-get install -y \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libmariadb-dev \
    libpq-dev \
    && rm -rf /var/lib/apt/lists/*

# Install R packages
RUN R -e "install.packages(c('shiny', 'tidyverse', 'survival', 'DT', 'plotly', 'leaflet', 'shinydashboard', 'shinyWidgets', 'lubridate', 'scales', 'RColorBrewer', 'viridis', 'DBI', 'RMySQL', 'odbc', 'config'), repos='https://cran.rstudio.com/')"

# Copy application files
COPY . /srv/shiny-server/national-hiv-cohort-dash/

# Set working directory
WORKDIR /srv/shiny-server/national-hiv-cohort-dash

# Set permissions
RUN chown -R shiny:shiny /srv/shiny-server/national-hiv-cohort-dash

# Expose port
EXPOSE 3838

# Start Shiny server
CMD ["/usr/bin/shiny-server"]