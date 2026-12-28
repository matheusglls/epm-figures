# =============================================================================
# 00_update_table.R - copy a new version of the Excel table into data/
#
# Only needed when the table changes. Do not save the CSV by hand in Excel: in
# Portuguese it uses ";" and decimal commas, and the figures would be wrong.
#
# How to run (from the main folder of the repository):
#   Rscript code/00_update_table.R "path/to/FINAL_EPM_table.xlsx"
# =============================================================================
library(readxl)
library(readr)

excel_file <- commandArgs(trailingOnly = TRUE)[1]
if (is.na(excel_file) || !file.exists(excel_file)) stop("Give the path of the Excel file.")

# The first row of EPM_table holds section names; column names are in the second
table <- read_excel(excel_file, sheet = "EPM_table", skip = 1, col_types = "text", na = character())
dictionary <- read_excel(excel_file, sheet = "Data_dictionary", col_types = "text", na = character())

stopifnot("experiment_id" %in% names(table), all(names(table) %in% dictionary$variable_name))
write_csv(table, "data/EPM_table.csv")
write_csv(dictionary, "data/data_dictionary.csv")
message(nrow(table), " rows saved. Now run code/02_figures.R")
