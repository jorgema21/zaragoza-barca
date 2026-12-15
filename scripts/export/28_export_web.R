library(readr)
library(dplyr)
library(lubridate)
library(jsonlite)

source("scripts/config/report.R")
source("scripts/export/modules/helpers.R")
source("scripts/export/modules/report.R")
source("scripts/export/modules/trajectories.R")
source("scripts/export/modules/history.R")
source("scripts/export/modules/episodes.R")
source("scripts/export/modules/matchGoals.R")
source("scripts/export/modules/historicalScorers.R")
source("scripts/export/modules/sharedPlayers.R")
source("scripts/export/modules/currentForm.R")
source("scripts/export/modules/teamPerformance.R")
source("scripts/export/modules/currentScorers.R")

report <- build_report(report_config)

trajectories <- build_trajectories(
  report_config,
  report
)

milestones <- build_milestones(trajectories)

history <- build_history(report_config)

datasets <- list(
  report = report,
  trajectories = trajectories,
  milestones = milestones
)

datasets <- c(datasets, history)
datasets$episodes <- build_episodes(history$matches)
datasets$matchGoals <- build_match_goals(history$matches)
datasets$historicalScorers <- build_historical_scorers()
datasets$sharedPlayers <- build_shared_players()
datasets$currentForm <- build_current_form(report_config)
datasets$teamPerformance <- build_team_performance(report_config)
datasets$currentScorers <- build_current_scorers(report_config)

write_web_data(
  datasets,
  output_dir = "data/final"
)
