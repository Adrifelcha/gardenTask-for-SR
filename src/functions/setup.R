##########################################################
# Setup functions and helpers
# These functions load and prepare the data for analysis.
##########################################################


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Filter rows
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Keep rows whose formatted id is in keep_id.
# one_table can be a data frame or a list of tables.
# keep_id is the vector of roster IDs that should remain.
# A table with no id column is returned as it is.
subset_KeepID <- function(one_table, keep_id) {  
  # Filter a data frame by id
  if(is.data.frame(one_table)){
    # Leave a table with no id column unchanged
    if(!("id" %in% names(one_table))){
      return(one_table)
    }
    # Format each id so it can be matched to keep_id
    row_id <- format_id(one_table[, "id"])
    # Keep only rows whose formatted id is in keep_id
    return(one_table[row_id %in% keep_id, , drop = FALSE])
  }
  # Filter a list one element at a time
  if(is.list(one_table)){
    # Apply the same id filter to each list element
    for(element_i in seq_along(one_table)){
      one_table[[element_i]] <- subset_KeepID(one_table[[element_i]], keep_id)
    }
    # Return the filtered list
    return(one_table)
  }
  # Return any other object unchanged
  one_table
}

# Drop rows whose id and sr_date key is in drop_key.
# one_table can be a data frame or a list of tables.
# drop_key is the vector of session keys that should be removed.
# A table without both id and sr_date is returned as it is.
subset_DropSession <- function(one_table, drop_key) {  
  # Filter a data frame by session key
  if(is.data.frame(one_table)){
    # Leave a table unchanged when the session key cannot be built
    if(!("id" %in% names(one_table)) || !("sr_date" %in% names(one_table))){
      return(one_table)
    }
    # Build one key from the formatted id and the session date
    row_key <- paste(format_id(one_table[, "id"]), as.character(one_table[, "sr_date"]))
    # Drop rows whose session key is in drop_key
    return(one_table[!(row_key %in% drop_key), , drop = FALSE])
  }
  # Filter a list one element at a time
  if(is.list(one_table)){
    # Apply the same session filter to each list element
    for(element_i in seq_along(one_table)){
      one_table[[element_i]] <- subset_DropSession(one_table[[element_i]], drop_key)
    }
    # Return the filtered list
    return(one_table)
  }
  # Return any other object unchanged
  one_table
}


#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~
# Print console summaries
#~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~

# Print one line describing a loaded object.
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
