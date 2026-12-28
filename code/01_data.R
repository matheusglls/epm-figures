# =============================================================================
# 01_data.R - read the EPM table and prepare it for plotting
#
# Input : data/EPM_table.csv   one row per original study or replication
# Output: epm   the table with a few helper columns
#         long  one row per study and outcome (% time and % entries)
#         data/plot_data.csv   numbers used by the interactive page (explore.html)
#
# Every variable is described in data/data_dictionary.csv.
# Run from the main folder of the repository.
# =============================================================================
library(tidyverse)

# ---- 1. Read the table -------------------------------------------------------
# Everything is read as text because missing values are coded as words
# ("NA", "Not reported", "Unclear", "Prenatal intervention").
# To use a new version of the Excel table, see code/00_update_table.R.
raw <- read_csv("data/EPM_table.csv", na = character(), col_types = cols(.default = "c"))

# Text to number; any missing-value word becomes NA
num <- function(x) suppressWarnings(as.numeric(x))

# ---- 2. Helper functions for reported ranges ---------------------------------
# Midpoint of a minimum and a maximum
midpoint <- function(low, high) (num(low) + num(high)) / 2

# Age in days (one month = 30.4 days)
to_days <- function(value, unit) {
  value * case_when(unit == "days" ~ 1, unit == "weeks" ~ 7, unit == "months" ~ 30.4)
}

# Lux may be one number or a range such as "177-185": use the mean of the numbers
lux_value <- function(x) {
  map_dbl(str_extract_all(x, "[0-9]+\\.?[0-9]*"),
          ~ if (length(.x)) mean(as.numeric(.x)) else NA_real_)
}

# ---- 3. Add helper columns ---------------------------------------------------
status_levels <- c("Original", "Replication", "Replication (excluded)")

epm <- raw %>%
  mutate(
    is_original = record_type == "Original",
    source = if_else(is_original, "Original", lab_id),
    status = case_when(is_original ~ "Original",
                       replication_included_primary_analysis == "Yes" ~ "Replication",
                       TRUE ~ "Replication (excluded)"),
    status = factor(status, levels = status_levels),
    source = factor(source, levels = c("Original", sort(setdiff(source, "Original")))),
    age_start_days = to_days(midpoint(age_min, age_max), age_unit),
    age_epm_days = to_days(midpoint(age_at_epm_min, age_at_epm_max), age_at_epm_unit),
    # Two originals report weight as mean +/- error and have no minimum or maximum
    # in the table, so their mean is taken from the reported text.
    weight_g = coalesce(midpoint(weight_min_g, weight_max_g),
                        num(str_extract(weight_reported, "^[0-9.]+(?= ±)"))),
    lux = lux_value(illuminance_lux)
  ) %>%
  # Expected effect of the treatment: coded in the original study, copied to its replications
  group_by(experiment_id) %>%
  mutate(expected_effect = type_of_effect[is_original]) %>%
  ungroup()

# ---- 4. Long table: one row per study and outcome ----------------------------
outcomes <- c(pct_time_open_arms = "% time in open arms",
              pct_open_arm_entries = "% open-arm entries")

# Half-width of the 95% confidence interval of a mean (needs at least 2 animals)
ci_half <- function(sd, n) {
  out <- rep(NA_real_, length(n))
  ok <- !is.na(sd) & !is.na(n) & n > 1
  out[ok] <- qt(0.975, n[ok] - 1) * sd[ok] / sqrt(n[ok])
  out
}

# Pull the columns of one outcome, e.g. "pct_time_open_arms", with short names
get_outcome <- function(prefix) {
  column <- function(suffix) num(epm[[paste0(prefix, "_", suffix)]])
  epm %>%
    select(experiment_id, source, species, status, is_original) %>%
    mutate(control_mean = column("control_mean"),
           control_sd = column("control_sd"),
           control_n = column("control_n_lower"),
           treated_mean = column("experimental_mean"),
           treated_sd = column("experimental_sd"),
           treated_n = column("experimental_n_lower"),
           d = column("effect_size"),
           d_low = column("effect_size_ci_lower"),
           d_high = column("effect_size_ci_upper"),
           power = column("power"))
}

long <- map_dfr(names(outcomes), ~ mutate(get_outcome(.x), outcome = outcomes[[.x]])) %>%
  mutate(
    outcome = factor(outcome, levels = outcomes),
    # Intervals are cut at 0% and 100%, the limits of a percentage
    ci_low = pmax(control_mean - ci_half(control_sd, control_n), 0),
    ci_high = pmin(control_mean + ci_half(control_sd, control_n), 100),
    # Text shown when the mouse is over a point on the web page
    label = paste0(experiment_id, " - ", source, " (", species, ")\n", status),
    label_control = sprintf("%s\nControl: %.1f%% [%.1f, %.1f], n = %.0f",
                            label, control_mean, ci_low, ci_high, control_n),
    label_d = sprintf("%s\nCohen's d = %.2f [%.2f, %.2f]", label, d, d_low, d_high)
  )

# ---- 5. Save the numbers used by the interactive page ------------------------
# One row per study, with the four outcomes side by side
interval <- function(mean, sd, n, sign, percent) {
  limit <- pmax(mean + sign * ci_half(sd, n), 0)
  if (percent) pmin(limit, 100) else limit
}
outcome_columns <- function(prefix) {
  percent <- str_starts(prefix, "pct")
  get_outcome(prefix) %>%
    transmute(control = control_mean,
              control_low = interval(control_mean, control_sd, control_n, -1, percent),
              control_high = interval(control_mean, control_sd, control_n, 1, percent),
              treated = treated_mean, control_n, treated_n, d, d_low, d_high, power) %>%
    rename_with(~ paste0(prefix, "_", .x))
}
epm %>%
  select(experiment_id, source, status, species, strain, sex, expected_effect, primary_outcome,
         exclusion_reason = replication_exclusion_reason, age_start_days, age_epm_days, weight_g, lux,
         test_start_period, room_habituation, open_arm_length_cm, open_arm_width_cm,
         closed_arm_wall_height_cm, maze_height_cm) %>%
  bind_cols(map(c("time_open_arms", "pct_time_open_arms", "open_arm_entries", "pct_open_arm_entries"),
                outcome_columns)) %>%
  write_csv("data/plot_data.csv", na = "")
