##########################################################
# Custom functions to generate output tables
##########################################################


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Console summary functions
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Describe a loaded object.
# table_name is the object name printed at the start of the line.
# loaded_table is the object that was just read.
summary_dataLoaded <- function(table_name, loaded_table) {
    # Data frame that has an id column: rows and distinct IDs
    if(is.data.frame(loaded_table) && ("id" %in% names(loaded_table))){
        # Count distinct IDs in the table
        n_id <- length(unique(loaded_table[, "id"]))
        # Print the name, row count, and ID count
        cat(table_name, ": ", nrow(loaded_table), " rows; ", n_id, " IDs\n", sep = "")
    # Data frame with no id column: row count only
    }else if(is.data.frame(loaded_table)){
        # Print the name and row count
        cat(table_name, ": ", nrow(loaded_table), " rows\n", sep = "")
    # List: number of elements
    }else if(is.list(loaded_table)){
        # Print the name and the number of list elements
        cat(table_name, ": list with ", length(loaded_table), " elements\n", sep = "")
    # For any other object: its class
    }else{
        # Print the name and the object class
        cat(table_name, ": ", paste(class(loaded_table), collapse = ", "), "\n", sep = "")
    }
}


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Sample summary tables
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Count Scientific Reasoning children per roster group.
# group_value is the level label (grade, school) for each row.
# group_levels is the prescribed order of those labels in the table.
# has_sr marks the roster rows that have Scientific Reasoning data.
count_sr_group <- function(group_value, group_levels, has_sr) {
    # Keep the labels for children with Scientific Reasoning data
    sr_value <- group_value[has_sr]
    # Count each requested level, including levels with zero children
    n_level <- as.integer(table(factor(sr_value, levels = group_levels)))
    n_total <- sum(n_level)
    # Percents use the children with Scientific Reasoning data
    pct_level <- round(100 * n_level / n_total, 1)
    pct_total <- 100
    # Return one row per level, plus a Total row
    out_tab <- data.frame(Group = c(group_levels, "Total"),
                          N = c(n_level, n_total),
                          Percent = c(pct_level, pct_total),
                          stringsAsFactors = FALSE)
  return(out_tab)
}


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Reliability tables
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# One column per grade: omega, then omega with each item removed.
# score_mat is a session-by-item matrix of 0/1 scores.
# grade_vec is the roster grade for each session row.
# grade_names is the grade order used as table columns.
sr_omega_by_grade <- function(score_mat, grade_vec, grade_names) {
  item_name <- colnames(score_mat)
  # Start the omega table with the full-set row, then one row per item
  omega_tab <- data.frame(Item = c("All items", item_name), stringsAsFactors = FALSE)
  n_tab <- data.frame(Grade = grade_names, N = NA_integer_, stringsAsFactors = FALSE)
  # Fill one grade column at a time
  for (grade_i in seq_along(grade_names)) {
    in_grade <- grade_vec %in% grade_names[grade_i]
    omega_result <- sr_omega_drop(score_mat[in_grade, , drop = FALSE])
    omega_tab[, grade_names[grade_i]] <- round(
      c(omega_result$omega, omega_result$without$omega_without), 3)
    n_tab[grade_i, "N"] <- omega_result$n
  }
  list(n = n_tab, omega = omega_tab)
}
