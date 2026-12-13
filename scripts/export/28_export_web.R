library(readr)
library(dplyr)
library(lubridate)
library(jsonlite)

source("scripts/config/report.R")
source("scripts/export/modules/helpers.R")
source("scripts/export/modules/report.R")
source("scripts/export/modules/trajectories.R")

report <- build_report(report_config)

trajectories <- build_trajectories(
  report_config,
  report
)

milestones <- build_milestones(trajectories)

datasets <- list(
  report = report,
  trajectories = trajectories,
  milestones = milestones
)

write_web_data(
  datasets,
  output_dir = "data/final"
)
