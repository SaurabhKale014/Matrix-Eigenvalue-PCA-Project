# ==============================================================================
# Launcher Script for the R Plumber Backend
# Run this script in RStudio from the backend/ directory
# ==============================================================================

library(plumber)

pr <- plumber::plumb("plumber.R")
pr$run(host = "0.0.0.0", port = 8000)
