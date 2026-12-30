##########################################################
# Script loaded from src/script-routines/clean-data.R
#
# Keeps the 22-item Elementary sessions or the 16-item
# Head Start sessions, according to task_version.
##########################################################

########################
# Defensive coding
########################
# In case this script is run directly, print an error message.
if(!exists("task_version") || !(task_version %in% c("elementary", "head_start")) || !exists("sr_comp") || !exists("sr_trial")){
  stop("This R script is meant to be run from a parent script loading sr_comp, sr_trial, and task_version.")
  }

########################
# Find the Head Start sessions
########################
# Identify the 16-item Head Start sessions from the session form.
sr_quit_before <- sr_comp[["sr_quit"]]
head_start_row <- as.character(sr_quit_before[, "sr_form"]) %in% "head_start"
hs_form_key <- paste(format_id(sr_quit_before[head_start_row, "id"]),
                     as.character(sr_quit_before[head_start_row, "sr_date"]))

# The 16-item trajectory should contain those same Head Start sessions.
trajectory_hs <- sr_comp[["trajectory_hs"]]
hs_traj_key <- paste(format_id(trajectory_hs[, "id"]),
                     as.character(trajectory_hs[, "sr_date"]))

########################
# Choose the sessions to drop
########################
if(task_version %in% "elementary"){
  drop_key <- hs_form_key
}else if(task_version %in% "head_start"){
  session_key <- paste(format_id(sr_quit_before[, "id"]),
                       as.character(sr_quit_before[, "sr_date"]))
  drop_key <- session_key[!(session_key %in% hs_form_key)]
}

n_drop <- length(drop_key)
n_hs_drop <- n_drop

########################
# Drop the other task version
########################
sr_comp <- subset_DropSession(sr_comp, drop_key)
sr_trial <- subset_DropSession(sr_trial, drop_key)
