##########################################################
# Reliability functions
# These functions compute omega total for Scientific Reasoning scores.
##########################################################


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Omega total
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Omega total for one complete-case score matrix.
# score_mat is a session-by-item matrix of 0/1 scores.
sr_omega_total <- function(score_mat) {
  # Treat the scores as a numeric matrix
  score_mat <- as.matrix(score_mat)
  mode(score_mat) <- "numeric"
  omega_value <- NA_real_
  # omega() notes that hierarchical omega is undefined for one factor.
  junk_text <- tryCatch(suppressMessages(suppressWarnings(capture.output(capture.output({
                        omega_fit <- psych::omega(score_mat, nfactors = 1, plot = FALSE, flip = FALSE)
                        omega_value <- unname(omega_fit[["omega.tot"]])}, type = "message"), type = "output"))),
                        error = function(err) NA_character_)
  return(omega_value)
}

# Omega for the full set, then omega after each item is removed.
# score_mat is a session-by-item matrix of 0/1 scores.
sr_omega_drop <- function(score_mat) {
  # Treat the scores as a numeric matrix
  score_mat <- as.matrix(score_mat)
  mode(score_mat) <- "numeric"
  item_name <- colnames(score_mat)
  # Keep sessions with a score on every item in the set
  score_mat <- score_mat[complete.cases(score_mat), , drop = FALSE]
  omega_without <- rep(NA_real_, length(item_name))
  # Omega total for the full item set
  omega_all <- sr_omega_total(score_mat)
  # Leave-one-item-out omega
  for (item_i in seq_along(item_name)) {
    omega_without[item_i] <- sr_omega_total(score_mat[, -item_i, drop = FALSE])
  }
  output_list <- list(n = nrow(score_mat),
                      omega = omega_all,
                      without = data.frame(Item = item_name,
                                          omega_without = round(omega_without, 3),
                                          stringsAsFactors = FALSE)
                      )
  return(output_list)
}

# Print omega and the leave-one-item-out values for one item set.
# score_mat is a session-by-item matrix of 0/1 scores.
# set_label is the name printed above the table.
sr_print_omega <- function(score_mat, set_label) {
  # Compute omega for the full set and after each item is removed
  omega_result <- sr_omega_drop(score_mat)
  cat(set_label, " (", ncol(score_mat), " items). Complete sessions: ",
    omega_result$n, "\n\n", sep = "")
  # Print omega total and the leave-one-item-out table
  cat("Omega total: ", sprintf("%.3f", omega_result$omega), "\n\n", sep = "")
  print(omega_result$without, row.names = FALSE)
  invisible(omega_result)
}
