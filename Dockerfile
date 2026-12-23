FROM r-base:4.3.0

# TODAS las dependencias de sistema necesarias
RUN apt-get update && apt-get install -y \
    git \
    libcurl4-openssl-dev \
    libssl-dev \
    libxml2-dev \
    libfontconfig1-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libfreetype-dev \
    libfreetype6-dev \
    libv8-dev \
    libpng-dev \
    libtiff5-dev \
    curl \
    libjpeg-dev \
    libtiff-dev \
    libcairo2-dev \
    libpango1.0-dev \
    libmagick++-dev \
    libgit2-dev \
    libudunits2-dev \
    libuv1-dev \
    cmake \
    ncbi-blast+ \
    && rm -rf /var/lib/apt/lists/*

# Clonar VIRIDIC
RUN git clone https://github.com/josefcatala/VIRIDIC.git /srv/shiny-server

# Instalar paquetes de R en orden
RUN R -e "options(repos = c(CRAN = 'https://cloud.r-project.org/'))" && \
    RUN Rscript -e "install.packages(c( \
    'shiny', 'stringr', 'magrittr', 'dplyr', 'tibble', \
    'purrr', 'tidyr', 'ggplot2', 'data.table', 'DT', \
    'shinyjs', 'shinyWidgets', 'shinythemes', 'seqinr', \
    'reshape2', 'pheatmap', 'fastcluster', 'parallelDist', \
    'furrr', 'future', 'BiocManager' \
    ), repos='https://cloud.r-project.org/', Ncpus=8)"

# Bioconductor (incluyendo ComplexHeatmap)
RUN R -e "if (!require('BiocManager', quietly = TRUE)) install.packages('BiocManager')" && \
    R -e "BiocManager::install(c('IRanges', 'ComplexHeatmap', 'Biostrings'), ask=FALSE, Ncpus=8)"

EXPOSE 3838

# Crear directorio para datos de la app
RUN mkdir -p /srv/shiny-server/VIRIDIC/data && chmod 777 /srv/shiny-server/VIRIDIC/data

CMD ["R", "-e", "shiny::runApp('/srv/shiny-server/VIRIDIC', port=3838, host='0.0.0.0', launch.browser=FALSE)"]
