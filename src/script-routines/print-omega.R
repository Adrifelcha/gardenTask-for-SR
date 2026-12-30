##########################################################
# Script loaded from src/script-routines/print-omega.R
#
# Prints complete-session counts and omega total
# for all kids and for each roster grade for a given item set.
##########################################################

########################
# Defensive coding
########################
# In case this script is run directly, print an error message.
if(!exists("omega_mat") || !exists("grade_label") || !exists("observed_grades")){
   stop("This R script is meant to be run from a parent script loading omega_mat, grade_label, and observed_grades.")
  }

########################
# Calculate omega
########################
# Omega for all complete sessions, then omega within each grade.
omega_all <- sr_omega_drop(omega_mat)
omega_by_grade <- sr_omega_by_grade(omega_mat, grade_label, observed_grades)

# Put the all-kids omega values in the first column.
omega_tab <- omega_by_grade$omega
omega_tab[, "All kids"] <- round(c(omega_all$omega, omega_all$without$omega_without), 3)
omega_tab <- omega_tab[, c("Item", "All kids", observed_grades)]
n_tab <- rbind(data.frame(Grade = "All kids", N = omega_all$n, stringsAsFactors = FALSE),
               omega_by_grade$n)

########################
# Print the results
########################
cat(paste(capture.output(print(n_tab, row.names = FALSE)), collapse = "\n"),
    "\n\n",
    paste(capture.output(print(omega_tab, row.names = FALSE)), collapse = "\n"),
    "\n", sep = "")
