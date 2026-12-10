# Read one .rds file from the Processed Data folder in .dir.
# The file name is joined to that folder. The function stops
# when the resulting path is not a file, then returns the object.
read_processed_rds <- function(file_name) {
    # Build the full path from .dir[["processed"]] and the file name
    rds_path <- file.path(.dir[["processed"]], file_name)
    # Stop when that path is not a file
    if(!file.exists(rds_path)){
        stop("Missing ", rds_path, ". File not found.")
    }
    # Return the stored object
    readRDS(rds_path)
}

# Print one line describing a loaded object.
# A data frame with an id column reports rows and distinct IDs.
# Other data frames report rows. A list reports how many elements it has.
summary_dataLoaded <- function(table_name, loaded_table) {
    # Data frame that has an id column: rows and distinct IDs
    if(is.data.frame(loaded_table) && ("id" %in% names(loaded_table))){
        n_id <- length(unique(loaded_table[, "id"]))
        cat(table_name, ": ", nrow(loaded_table), " rows; ", n_id, " IDs\n", sep = "")
    # Data frame with no id column: row count only
    }else if(is.data.frame(loaded_table)){
        cat(table_name, ": ", nrow(loaded_table), " rows\n", sep = "")
    # List: number of elements
    }else if(is.list(loaded_table)){
        cat(table_name, ": list with ", length(loaded_table), " elements\n", sep = "")
    # For any other object: its class
    }else{
        cat(table_name, ": ", paste(class(loaded_table), collapse = ", "), "\n", sep = "")
    }
}
