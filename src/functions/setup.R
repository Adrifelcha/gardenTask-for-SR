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
subset_KeepID <- function(one_table, keep_id) {  
  # Filter a data frame by id
  if(is.data.frame(one_table)){    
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
  return(one_table)
}

# Drop rows whose id and sr_date key is in drop_key.
# one_table can be a data frame or a list of tables.
# drop_key is the vector of session keys that should be removed.
subset_DropSession <- function(one_table, drop_key) {  
  # Filter a data frame by session key
  if(is.data.frame(one_table)){    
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
  return(one_table)
}
