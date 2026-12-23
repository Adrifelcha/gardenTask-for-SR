##########################################################
# Prepare packages and project directories
##########################################################

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Load and install the packages used in this project
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# List of default packages to load
default_package_list <- c("here", "rmarkdown", "knitr", "openxlsx2", "ggplot2", "viridis", 
                          "lme4", "lmerTest", "lavaan", "semTools", "stringi", "tidyr",
                          "dplyr", "magrittr", "readr", "readxl", "openxlsx", "future.apply")

# Set up CRAN 
if(identical(getOption("repos")[["CRAN"]], "@CRAN@") ||
   is.null(getOption("repos")[["CRAN"]]) ||
   !nzchar(getOption("repos")[["CRAN"]])){       options(repos = c(CRAN = "https://cloud.r-project.org"))
}

# If a longer package_list was set before sourcing, add it to the default list
package_list <- if(exists("package_list")){
  unique(c(default_package_list, package_list))
}else{
  default_package_list
}

# Install missing packages, then load the full list
local({
  suppressPackageStartupMessages(suppressMessages(
      suppressWarnings(invisible(utils::capture.output({
          # Identify any package that is not already available
          missing_pkgs <- package_list[!vapply(package_list, requireNamespace, FUN.VALUE = logical(1),
                                               quietly = TRUE)]
          # Install any package that is not already available
          if(length(missing_pkgs) > 0){
             install.packages(missing_pkgs, quiet = TRUE)
          }
          # Load each package
          for(package_name in package_list){
            library(package_name, character.only = TRUE, quietly = TRUE)
          }
      }, type = "output")))
    ))
})

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Local project folders
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Check whether here() already points at the project root
project_root_known <- tryCatch(
        {
            # Read the current here() root
            known_root <- here::here()
            # Confirm that this setup file sits under that root
            file.exists(file.path(known_root, "src", "script-routines", "set-pckgs-dirs.R"))
        }, error = function(error_here) { FALSE })

# Declare this file as the project root when the root is still unknown
if(!isTRUE(project_root_known)){
  here::i_am("src/script-routines/set-pckgs-dirs.R")
}

# Start a list of directory paths.
.dir <- list()

# This repository
.dir[["project"]] <- here::here()
# Reused script routines
.dir[["routines"]] <- here::here("src", "script-routines")
# Custom functions
.dir[["functions"]] <- here::here("src", "functions")
# Reports
.dir[["reports"]] <- here::here("reports")
# Saved output
.dir[["output"]] <- here::here("output")
# Figures for presentations, posters, and manuscripts.
.dir[["figures"]] <- here::here("output", "figures")
dir.create(.dir[["figures"]], recursive = TRUE, showWarnings = FALSE)
# Saved results from long runs
.dir[["results"]] <- here::here("output", "results")

##########################################################
# Dropbox / New Domains
##########################################################

# Home folder. On this Mac, Dropbox lives under Library/CloudStorage.
.dir[["HOME"]] <- sub("/Documents", "", gsub("\\\\", "/", Sys.getenv("HOME")))
.dir[["mac"]] <- file.path(.dir[["HOME"]], "Library/CloudStorage")
if(dir.exists(.dir[["mac"]])){
   .dir[["HOME"]] <- .dir[["mac"]]
}
.dir[["mac"]] <- NULL

# Dropbox/SPARK
.dir[["base"]] <- paste0(regmatches(.dir[["HOME"]],
  regexpr("^[A-Z]?:?/(Users|home)/[A-Za-z0-9\\._-]*", .dir[["HOME"]])),
  "/Dropbox/SPARK")
# New Domains
.dir[["magic"]] <- file.path(.dir[["base"]], "New Domains")

# Stored Scientific Reasoning objects for Fall 2026 and Spring 2026.
# Fall:  sr_trial_26f.rds, sr_comp_26f_adri-lists.rds, idlist_26f.rds
# Spring: sr_trial_2526_adri.rds, sr_comp_2526_adri.rds,
#         idlist_2526_adri.rds, scir_26s.rds
.dir[["processed"]] <- file.path(.dir[["magic"]], "Data", "Processed Data")
# MAGIC processing scripts. These live outside this repository.
.dir[["processing"]] <- file.path(.dir[["magic"]], "Data", "Data Processing 26-27")

# Keep later reads and saves inside this project
setwd(.dir[["project"]])

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Custom functions
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Source every R file stored in src/functions
function_files <- list.files(.dir[["functions"]], pattern = "\\.R$", full.names = TRUE)
for(function_file in function_files){ 
        source(function_file)
    }

#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# End of script // Confirm that it completed successfully
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
cat("set-pckgs-dirs.R completed successfully:.\n",
    "\u2713 Packages loaded successfully:\n", paste(package_list, collapse = ", "), "\n",
    "\u2713 Directory environment set up successfully.\n",
    "\u2713 Custom functions loaded successfully:\n",
    paste(basename(function_files), collapse = ", "), "\n")
