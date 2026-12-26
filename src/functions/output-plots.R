##########################################################
# Custom functions for plotting
##########################################################


############################
# Main plotting functions
############################

# Draw one correlation panel with corrplot.
# If every correlation is finite, reorder the variables with hierarchical
# clustering and draw rectangles around the clusters.
# If any correlation is missing, draw the panel in the matrix order.
# cor_result is a list containing a correlation matrix and a cluster count.
# label_cex is the label size.
# panel_title is the title written above the panel.
sr_corrplot <- function(cor_result, label_cex, panel_title) {
  cor_mat <- cor_result$cor
  off_diag <- cor_mat
  diag(off_diag) <- NA_real_
  # Check whether every cell of the correlation matrix is finite
  can_cluster <- all(is.finite(cor_mat))
  # Reorder the variables with hierarchical clustering and draw the cluster rectangles
  if (can_cluster) {
    corrplot(cor_mat, method = "color", order = "hclust",
      hclust.method = "average", addrect = cor_result$n_rect,
      tl.col = "black", tl.srt = 90, tl.cex = label_cex, cl.cex = 0.7,
      mar = c(0, 0, 1.6, 0), title = panel_title)
    return(invisible(NULL))
  }
  # Draw the panel with the variables in the order of the correlation matrix
  corrplot(cor_mat, method = "color", order = "original",
    tl.col = "black", tl.srt = 90, tl.cex = label_cex, cl.cex = 0.7,
    mar = c(0, 0, 1.6, 0), title = panel_title)
}

# Draw overlapping histograms of numeric values, one histogram per group.
# count_value is the numeric value for each row.
# grade_label is the group label for each row.
# group_names is the group order used in the legend. The name Total uses every value.
# group_fill is the color for each group.
# panel_title is the title written above the panel.
# show_legend draws the group legend when TRUE.
# legend_cex is the legend text size.
# score_line and session_line are the axis-label distances.
# title_line is the panel-title distance.
# score_cex is the size of the horizontal-axis label.
# tick_by is the spacing of the horizontal-axis ticks. NULL uses 1, or 2 when the highest value is above 6.
# show_curve draws the normal curve when TRUE.
# bar_border is the histogram border color. NA leaves the bars without a border.
# bar_alpha is the histogram fill transparency, from 0 to 255.
sr_score_hist <- function(count_value, grade_label, group_names, group_fill,
                          panel_title, show_legend = TRUE, legend_cex = 0.8,
                          score_line = 2.4, session_line = 2.4, title_line = 1.2,
                          score_cex = 1, tick_by = NULL, show_curve = TRUE,
                          bar_border = NA, bar_alpha = 150) {
  # Find the highest observed value and the histogram breaks
  count_max <- max(count_value, na.rm = TRUE)
  count_breaks <- seq(-0.5, count_max + 0.5, by = 1)
  # Use the requested tick spacing, or widen it when the value range is long
  if (is.null(tick_by)) {
    if (count_max <= 6) {
      tick_by <- 1
    } else {
      tick_by <- 2
    }
  }
  tick_at <- seq(0, count_max, by = tick_by)
  # Compute each group's histogram and normal curve once
  count_peak <- 0
  group_hist_list <- list()
  group_curve_list <- list()
  for (one_group in group_names) {
    if (one_group == "Total") {
      group_count <- count_value
    } else {
      group_count <- count_value[grade_label %in% one_group]
    }
    group_hist <- hist(group_count, breaks = count_breaks, plot = FALSE)
    group_hist_list[[one_group]] <- group_hist
    count_peak <- max(count_peak, group_hist$counts, na.rm = TRUE)
    group_sd <- stats::sd(group_count)
    if (isTRUE(show_curve) && is.finite(group_sd) && group_sd > 0) {
      curve_at <- seq(-0.5, count_max + 0.5, length.out = 200)
      curve_height <- length(group_count) * dnorm(
        curve_at, mean(group_count), group_sd)
      group_curve_list[[one_group]] <- list(at = curve_at, height = curve_height)
      count_peak <- max(count_peak, curve_height, na.rm = TRUE)
    }
  }
  # Draw the empty panel, then the stored bars and curves
  plot(NA, xlim = c(-0.5, count_max + 0.5), ylim = c(0, count_peak * 1.08),
    axes = FALSE, ann = FALSE)
  for (one_group in group_names) {
    group_hist <- group_hist_list[[one_group]]
    rgb_color <- col2rgb(group_fill[one_group])
    fill_color <- rgb(rgb_color[1], rgb_color[2], rgb_color[3],
      maxColorValue = 255, alpha = bar_alpha)
    rect(count_breaks[-length(count_breaks)], 0, count_breaks[-1], group_hist$counts,
      col = fill_color, border = bar_border)
    group_curve <- group_curve_list[[one_group]]
    if (isTRUE(show_curve) && !is.null(group_curve)) {
      lines(group_curve$at, group_curve$height, col = group_fill[one_group],
        lwd = ifelse(one_group == "Total", 2.4, 1.6))
    }
  }
  # Add the axes, labels, title, and optional legend
  axis(1, at = tick_at, las = 1, line = 0)
  axis(2, las = 1, line = 0)
  mtext("Number of correct responses", side = 1, line = score_line, cex = score_cex)
  mtext("Sessions", side = 2, line = session_line)
  mtext(panel_title, side = 3, line = title_line)
  if (show_legend) {
    legend("topright", legend = group_names, col = group_fill[group_names],
      lwd = 2, bty = "n", cex = legend_cex)
  }
}


############################
# Helpers
############################

# Wrap one label onto short lines.
# object_name is the label text, often with underscores.
scene_plant_lines <- function(object_name) {
  # Replace underscores with spaces and drop parentheses
  label <- gsub("_", " ", object_name, fixed = TRUE)
  label <- gsub("[()]", "", label)
  label <- trimws(gsub(" +", " ", label))
  words <- strsplit(label, " ", fixed = TRUE)[[1]]
  # A one-word name stays on one line
  if (length(words) <= 1) {
    return(label)
  }
  # "Blueberry blossom 1" is "Blueberry" above "blossom 1", not a lone number.
  if (length(words) == 3 && words[1] == "Blueberry" && words[2] == "blossom") {
    return(paste(words[1], paste(words[2], words[3]), sep = "\n"))
  }
  # Keep a tomato count, or "under tree" / "under umbrella", on the last line
  tail_n <- 1
  last_word <- words[length(words)]
  prev_word <- words[length(words) - 1]
  count_word <- c("no", "one", "two", "three", "four", "eight")
  if (last_word %in% c("tomatoes", "tomato") && prev_word %in% count_word) {
    tail_n <- 2
  } else if (last_word %in% c("tree", "umbrella") && prev_word %in% "under") {
    tail_n <- 2
  } else if (last_word %in% "plant" && length(words) >= 3) {
    tail_n <- 1
  } else if (nchar(label) <= 18) {
    return(label)
  }
  head_words <- words[seq_len(length(words) - tail_n)]
  tail_words <- words[(length(words) - tail_n + 1):length(words)]
  # Wrap the earlier words so a line stays near 20 characters
  lines <- character(0)
  current <- ""
  for (one_word in head_words) {
    trial <- one_word
    if (nzchar(current)) {
      trial <- paste(current, one_word)
    }
    if (nzchar(current) && nchar(trial) > 20) {
      lines <- c(lines, current)
      current <- one_word
    } else {
      current <- trial
    }
  }
  if (nzchar(current)) {
    lines <- c(lines, current)
  }
  lines <- c(lines, paste(tail_words, collapse = " "))
  paste(lines, collapse = "\n")
}

# Fold a long label onto more than one line.
# set_text is one or more labels.
# line_n is the number of words kept on each line.
wrap_set_label <- function(set_text, line_n) {
  set_text <- as.character(set_text)
  wrapped <- character(length(set_text))
  for (label_i in seq_along(set_text)) {
    one_label <- set_text[label_i]
    # Leave an empty label, or "(none)", unchanged
    if (!nzchar(one_label) || one_label %in% "(none)") {
      wrapped[label_i] <- one_label
      next
    }
    part <- strsplit(one_label, " ", fixed = TRUE)[[1]]
    # A short label stays on one line
    if (length(part) <= line_n) {
      wrapped[label_i] <- one_label
      next
    }
    # Split a longer label into lines of line_n words
    line_text <- character(0)
    start_i <- 1
    while (start_i <= length(part)) {
      end_i <- min(start_i + line_n - 1, length(part))
      line_text <- c(line_text, paste(part[start_i:end_i], collapse = " "))
      start_i <- end_i + 1
    }
    wrapped[label_i] <- paste(line_text, collapse = "\n")
  }
  wrapped
}

# Keep the 10 most frequent names, plus any name marked correct.
# grade_text is the name for each row.
# kind_of marks each name as correct or other.
sets_to_show <- function(grade_text, kind_of) {
  # Count each name and attach its correct / other label
  grade_count <- table(grade_text)
  grade_name_vec <- names(grade_count)
  grade_n_vec <- as.integer(grade_count)
  kind_all <- unname(kind_of[grade_name_vec])
  kind_all[is.na(kind_all)] <- "other"
  # Keep the 10 most frequent names, then add any name marked correct
  show_ord <- order(-grade_n_vec, grade_name_vec)
  keep <- rep(FALSE, length(grade_name_vec))
  n_top <- min(10, length(show_ord))
  keep[show_ord[seq_len(n_top)]] <- TRUE
  keep[kind_all %in% "correct"] <- TRUE
  show_ord <- show_ord[keep[show_ord]]
  list(
    name = grade_name_vec[show_ord],
    count = grade_n_vec[show_ord],
    kind = kind_all[show_ord]
  )
}

# Estimate pairwise tetrachoric correlations from a 0/1 matrix.
# global = FALSE uses each pair's own rows.
# smooth = FALSE keeps that estimate when the matrix is not positive definite.
# score_mat is a numeric matrix of 0/1 scores, with one column per variable.
sr_tet_cor <- function(score_mat) {
  # Treat the scores as a numeric matrix
  score_mat <- as.matrix(score_mat)
  mode(score_mat) <- "numeric"
  item_name <- colnames(score_mat)
  n_scored <- sum(rowSums(is.finite(score_mat)) > 0)
  # Estimate the pairwise tetrachoric correlations
  # tetrachoric prints a line when it replaces an empty cell with 0.5.
  tet_fit <- NULL
  capture.output(capture.output(
    tet_fit <- psych::tetrachoric(score_mat, correct = 0.5, smooth = FALSE,
      global = FALSE, na.rm = TRUE, delete = FALSE),
    type = "message"), type = "output")
  cor_mat <- tet_fit[["rho"]]
  colnames(cor_mat) <- item_name
  rownames(cor_mat) <- item_name
  cor_mat[!is.finite(cor_mat)] <- NA_real_
  diag(cor_mat) <- 1
  # Count clusters with average linkage at height 0.6.
  dist_mat <- 1 - cor_mat
  dist_mat[!is.finite(dist_mat)] <- 1
  diag(dist_mat) <- 0
  clust <- hclust(as.dist(dist_mat), method = "average")
  n_rect <- length(unique(cutree(clust, h = 0.6)))
  list(cor = cor_mat, n_scored = n_scored, n_rect = n_rect)
}
