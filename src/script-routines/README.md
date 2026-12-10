# Script routines

This folder contains a set of R scripts that run code routines that are reused across multiple stages of this project. 


- `set-pckgs-dirs.R` loads (and installs) all packages used through this project, and assuming that the computer has access to the DROPBOX folders containing the processed data, it builds a set of directory variables that facilitate access.
- `read-data.R` it reads the data collected from the Garden task across Spring and Fall 2026 using the directory environment set up by the script described above.