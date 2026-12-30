##########################################################
# Script loaded from src/script-routines/select-grades.R
#
# Keeps the roster grades named in report_grades and the
# Scientific Reasoning sessions for those children.
##########################################################

########################
# Defensive coding
########################
# In case this script is run directly, print an error message.
if(!exists("report_grades") || !exists("id_list") || !exists("sr_comp") || !exists("sr_trial")){
  stop("This R script is meant to be run from a parent script loading report_grades, id_list, sr_comp, and sr_trial.")
  }

########################
# Count the sample before the grade cut
########################
# Format roster IDs so they can be matched to the session tables.
id_list[, "id"] <- format_id(id_list[, "id"])
n_roster_all <- nrow(id_list)
n_sessions_all <- nrow(sr_comp[["sr_quit"]])

########################
# Keep the requested grades
########################
id_list <- id_list[as.character(id_list[, "grade"]) %in% report_grades, , drop = FALSE]
rownames(id_list) <- NULL
keep_id <- id_list[, "id"]

########################
# Keep sessions for those children
########################
sr_comp <- subset_KeepID(sr_comp, keep_id)
sr_trial <- subset_KeepID(sr_trial, keep_id)

# Count what remains after the grade cut.
n_roster_kept <- nrow(id_list)
n_sessions_after_grade <- nrow(sr_comp[["sr_quit"]])

########################
# Print what remains
########################
cat("Roster rows kept: ", n_roster_kept, " of ", n_roster_all, "\n",
    "Scientific Reasoning sessions after grade cut: ", n_sessions_after_grade,
    " of ", n_sessions_all, "\n", sep = "")
