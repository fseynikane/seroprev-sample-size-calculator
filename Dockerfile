FROM rocker/shiny:4.3.3
RUN apt-get update && apt-get install -y --no-install-recommends libxml2-dev libssl-dev libcurl4-openssl-dev libfontconfig1-dev libharfbuzz-dev libfribidi-dev libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev && rm -rf /var/lib/apt/lists/*
RUN R -e "install.packages(c('shiny','bslib','DT','readxl','openxlsx','dplyr','tidyr','ggplot2','scales','officer','flextable'), repos='https://cloud.r-project.org')"
WORKDIR /srv/shiny-server/seroprev
COPY . .
RUN chown -R shiny:shiny /srv/shiny-server/seroprev
EXPOSE 3838
CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/seroprev', host='0.0.0.0', port=3838)"]
