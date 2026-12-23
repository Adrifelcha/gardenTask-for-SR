##########################################################
# Load Garden task data for Fall 2026 and Spring 2026
#
# Fall 2026 (elementary and Head Start) is the main sample.
# Spring 2026 is the appendix.
#
# Item design properties are provided by Thea and are not
# stored in Processed Data. EMT and CP are left out.
##########################################################

# This script uses the directories from set-pckgs-dirs.R
if(!exists(".dir") || is.null(.dir[["processed"]])){
  stop("Source src/script-routines/set-pckgs-dirs.R before this script.")
}

##########################################################
# Garden task item responses, Fall 2026
##########################################################
# Long item responses: four-choice, scene, and select-all
sr_trial_26f <- readRDS(file.path(.dir[["processed"]], "sr_trial_26f.rds"))

# One row per session, with each item's response and accuracy
sr_comp_26f <- readRDS(file.path(.dir[["processed"]], "sr_comp_26f.rds"))

##########################################################
# Garden task item responses, Spring 2026
##########################################################
# Long item responses, reshaped to the Fall 2026 layout
sr_trial_2526 <- readRDS(file.path(.dir[["processed"]], "sr_trial_2526_adri.rds"))
# Spring session list: scores, trajectory, and duration
sr_comp_2526 <- readRDS(file.path(.dir[["processed"]], "sr_comp_2526_adri.rds"))

##########################################################
# Age and grade
##########################################################
# Fall 2026 roster. Grade is stored here.
idlist_26f <- readRDS(file.path(.dir[["processed"]], "idlist_26f.rds"))
# Spring 2026 roster stub: id, grade, and school
idlist_2526 <- readRDS(file.path(.dir[["processed"]], "idlist_2526_adri.rds"))

# Look for an age or birth-date column on either roster
age_cols_26f <- grep("age|dob|birth", names(idlist_26f), ignore.case = TRUE,  value = TRUE)
age_cols_2526 <- grep("age|dob|birth", names(idlist_2526), ignore.case = TRUE, value = TRUE)

##########################################################
# Other-task metrics, Fall 2026
##########################################################
# Memory game (working memory) composite
wm_comp_26f <- readRDS(file.path(.dir[["processed"]], "wm_comp_26f.rds"))

# Same-Different Selection scores, the cognitive-flexibility metrics
sds_comp_26f <- readRDS(file.path(.dir[["processed"]], "sds_comp_26f.rds"))
sds_scores_26f <- sds_comp_26f[["sds_scores"]]

# Busy Board composites
bb_comp_26f <- readRDS(file.path(.dir[["processed"]], "bb_comp_26f.rds"))
if (is.null(bb_comp_26f[["bb_composites"]])) {
  stop("bb_comp_26f.rds has no bb_composites element.")
}
bb_composites_26f <- bb_comp_26f[["bb_composites"]]

# Crafting composite
cr_comp_26f <- readRDS(file.path(.dir[["processed"]], "cr_comp_26f.rds"))

# Explore & Learn composite
el_comp_26f <- readRDS(file.path(.dir[["processed"]], "el_comp_26f.rds"))

##########################################################
# What was loaded
##########################################################

cat("Garden task data loaded from:\n", .dir[["processed"]], "\n\n", sep = "")
summary_dataLoaded("sr_trial_26f", sr_trial_26f)
summary_dataLoaded("sr_comp_26f", sr_comp_26f)
summary_dataLoaded("sr_trial_2526", sr_trial_2526)
summary_dataLoaded("sr_comp_2526", sr_comp_2526)
summary_dataLoaded("idlist_26f", idlist_26f)
summary_dataLoaded("idlist_2526", idlist_2526)
summary_dataLoaded("wm_comp_26f", wm_comp_26f)
summary_dataLoaded("sds_comp_26f", sds_comp_26f)
summary_dataLoaded("bb_composites_26f", bb_composites_26f)
summary_dataLoaded("cr_comp_26f", cr_comp_26f)
summary_dataLoaded("el_comp_26f", el_comp_26f)