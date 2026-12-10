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
