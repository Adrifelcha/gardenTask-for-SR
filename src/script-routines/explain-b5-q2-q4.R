##########################################################
# Script loaded from src/script-routines/explain-b5-q2-q4.R
#
# Shows the B5-Q2, B5-Q3, and B5-Q4 item screens and the
# four-choice response plots for those three items.
##########################################################

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Part 1 : Show the item screens side by side
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
item_figure_paths <- c("B5-Q2" = here::here("materials", "item_B5Q2.png"),
                       "B5-Q3" = here::here("materials", "item_B5Q3.png"),
                       "B5-Q4" = here::here("materials", "item_B5Q4.png"))

cat("<div style=\"width:92%; margin:0 auto 16px auto;\">\n")
cat("<div style=\"display:flex; gap:12px; justify-content:center; align-items:flex-start;\">\n")
for(item_label in names(item_figure_paths)){
  cat("<figure style=\"flex:1 1 32%; max-width:32%; margin:0 0 16px 0; text-align:center;\">\n")
  cat("<img src=\"", knitr::image_uri(item_figure_paths[[item_label]]),
      "\" alt=\"", item_label, "\" style=\"width:100%; height:auto;\">\n", sep = "")
  cat("<figcaption class=\"caption\">", item_label, "</figcaption>\n", sep = "")
  cat("</figure>\n")
  }
cat("</div>\n")
cat("</div>\n")

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Part 2 : Show the response distributions for these three items
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
place_levels <- c("far_left", "middle_left", "middle_right", "far_right")
place_label <- c("far_L", "mid_L", "mid_R", "far_R")
choice_items <- c("B5-Q2", "B5-Q3", "B5-Q4")
grade_fill <- c("K" = "#FF8C00",
                "1" = "#2EBE4F",
                "2" = "#3B82F6")
choice_fill <- c(grade_fill[report_grades], "Everyone" = "#333333")
bar_group <- c(report_grades, "Everyone")
n_bar <- length(bar_group)
n_place <- length(place_levels)
group_width <- 0.84
bar_width <- group_width / n_bar

afc_id <- format_id(afc_long[, "id"])
afc_grade <- as.character(id_list[match(afc_id, id_list[, "id"]), "grade"])

op <- par(mfrow = c(1, 3), oma = c(2.4, 2.6, 3.4, 0.4))
for(panel_i in seq_along(choice_items)){
  one_item <- choice_items[panel_i]
  if(panel_i == 1){
    par(mar = c(1.8, 3.0, 0.4, 0.3))
    }else{
    par(mar = c(1.8, 0.6, 0.4, 0.3))
    }
  item_hit <- afc_long[, "scir_item_num"] %in% one_item &
    afc_long[, "scir_afc4_position"] %in% place_levels
  item_place <- as.character(afc_long[item_hit, "scir_afc4_position"])
  item_grade <- afc_grade[item_hit]

  plot(NA, xlim = c(0.4, n_place + 0.6), ylim = c(0, 1.12),
    axes = FALSE, ann = FALSE)
  abline(h = seq(0.25, 0.75, by = 0.25), col = "#E0E0E0", lwd = 1)
  for(place_i in seq_len(n_place)){
    place_name <- place_levels[place_i]
    group_left <- place_i - group_width / 2
    for(bar_i in seq_len(n_bar)){
      bar_name <- bar_group[bar_i]
      if(bar_name == "Everyone"){
        in_bar <- rep(TRUE, length(item_place))
        }else{
        in_bar <- item_grade %in% bar_name
        }
      n_choice <- sum(in_bar)
      place_prop <- 0
      if(n_choice > 0){
        place_prop <- sum(in_bar & item_place %in% place_name) / n_choice
        }
      bar_left <- group_left + (bar_i - 1) * bar_width
      bar_right <- bar_left + bar_width * 0.9
      rect(bar_left, 0, bar_right, place_prop,
        col = choice_fill[bar_name], border = NA)
      if(n_choice > 0){
        text((bar_left + bar_right) / 2, place_prop,
          sprintf("%.1f%%", 100 * place_prop),
          srt = 90, adj = c(-0.1, 0.5), cex = 0.72, xpd = TRUE)
        }
      }
    }
  # Box the place stored in the scoring key.
  key_place <- unname(sr_afc_position[one_item])
  key_i <- match(key_place, place_levels)
  if(length(key_i) == 1 && !is.na(key_i)){
    rect(key_i - group_width / 2 - 0.03, 0,
      key_i + group_width / 2 + 0.03, 1.11,
      border = "black", col = NA, lwd = 2.2)
    }
  axis(1, at = seq_len(n_place), labels = place_label, las = 1, line = 0,
    cex.axis = 0.85)
  if(panel_i == 1){
    axis(2, at = seq(0, 1, by = 0.25), las = 1, line = 0, cex.axis = 0.85)
    }
  mtext(one_item, side = 3, line = -1.4, cex = 1)
  }
mtext("Proportion of choices", side = 2, outer = TRUE, line = 0.9)
mtext("Screen place", side = 1, outer = TRUE, line = 0.7)
mtext("Four-choice choices by grade", side = 3, outer = TRUE, line = 1.6,
  adj = 0)
legend(grconvertX(0.99, from = "ndc", to = "user"),
  grconvertY(0.985, from = "ndc", to = "user"),
  legend = bar_group, fill = unname(choice_fill[bar_group]),
  horiz = TRUE, bty = "n", cex = 1.05, xpd = NA, xjust = 1, yjust = 0.5)
par(op)
