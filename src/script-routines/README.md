# Script routines

This folder contains a set of R scripts that run code routines that are reused across multiple stages of this project. Reports call these scripts by reading them into a chunk, so the steps are printed and then run. 


- `set-pckgs-dirs.R` loads (and installs) all packages used through this project, and assuming that the computer has access to the DROPBOX folders containing the processed data, it builds a set of directory variables that facilitate access.
- `read-data.R` it reads the data collected from the Garden task across Spring and Fall 2026 using the directory environment set up by the script described above.
- `select-grades.R` keeps the roster grades named in `report_grades` and the Scientific Reasoning sessions for those children.
- `clean-data.R` keeps either the 22-item Elementary task or the 16-item Head Start task, according to `task_version`.
- `explain-b6-q6.R` shows the `B6-Q6-1` and `B6-Q6-2` item screens and the four-choice response plots used to explain why `B6-Q6-1` and `B6-Q6-2` are excluded.
- `explain-b6-q4-q5.R` shows the `B6-Q4-3` and `B6-Q5` item screens and the four-choice response plots used in the individual items check.
- `explain-b4-q5-1.R` shows the `B4-Q5-1` intro and item screens and the four-choice response plot used in the individual items check.
- `explain-b5-q2-q4.R` shows the `B5-Q2`, `B5-Q3`, and `B5-Q4` item screens and the four-choice response plots used in the individual items check.
- `print-omega.R` prints complete-session counts and omega total for the item set in `omega_mat`, with `All kids` first and then one column per grade.