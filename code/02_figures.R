# =============================================================================
# 02_figures.R - draw every figure of the EPM paper
#
# How to run (from the main folder of the repository):
#   Rscript code/02_figures.R
#
# Each figure is saved in figures/draft/ as PNG, PDF and SVG. The web page uses
# the SVG to show values when the mouse is over a point.
# Titles and captions are in figures/figures.js, not in the images.
# =============================================================================
source("code/01_data.R")
library(patchwork)   # joins panels
library(ggiraph)     # points with tooltips

out_dir <- "figures/draft"
dir.create(file.path(out_dir, "by_experiment"), recursive = TRUE, showWarnings = FALSE)

# ---- Style shared by all figures ---------------------------------------------
# Species have their own colours and shapes; original vs replication has others,
# so that blue and red always mean species.
species_colour <- c(Mouse = "#c8443a", Rat = "#1b6ca8")
species_shape  <- c(Mouse = 24, Rat = 21)
status_colour  <- c("Original" = "black", "Replication" = "#1f8a7d",
                    "Replication (excluded)" = "#1f8a7d")
status_fill    <- c("Original" = "black", "Replication" = "#1f8a7d",
                    "Replication (excluded)" = "white")
status_shape   <- c("Original" = 22, "Replication" = 21, "Replication (excluded)" = 21)

theme_set(
  theme_bw(base_size = 11) +
    theme(panel.grid.minor = element_blank(),
          strip.background = element_rect(fill = "grey93", colour = NA),
          axis.text = element_text(colour = "grey20"),
          legend.position = "bottom", legend.box = "horizontal",
          plot.tag = element_text(face = "bold"))
)

status_scales <- list(scale_colour_manual(values = status_colour, name = NULL, drop = FALSE),
                      scale_fill_manual(values = status_fill, name = NULL, drop = FALSE),
                      scale_shape_manual(values = status_shape, name = NULL, drop = FALSE))

# Species colours; open symbols are excluded replications
species_fill <- function(species, status) {
  if_else(status == "Replication (excluded)", "Excluded replication", species)
}
species_scales <- list(
  scale_colour_manual(values = species_colour, name = NULL),
  scale_shape_manual(values = species_shape, name = NULL),
  scale_fill_manual(values = c(species_colour, "Excluded replication" = "white"),
                    breaks = "Excluded replication", name = NULL),
  guides(colour = guide_legend(order = 1, override.aes = list(fill = species_colour)),
         shape = guide_legend(order = 1),
         fill = guide_legend(order = 2, override.aes = list(shape = 21, colour = "grey30")))
)

# Horizontal position for "original vs replication" plots: originals at 1,
# replications around 2, spread so that equal values can be counted
spread_x <- function(is_original) {
  set.seed(1)
  if_else(is_original, 1, 2 + runif(length(is_original), -0.18, 0.18))
}
scale_x_groups <- scale_x_continuous(breaks = 1:2, labels = c("Original", "Replication"),
                                     limits = c(0.6, 2.4))

# Cairo gives better PDFs, but on a Mac it needs XQuartz: use the basic device without it
pdf_device <- if (capabilities("cairo")) cairo_pdf else "pdf"
# Free font used in the SVG files, so that they look the same on every computer
gdtools::register_liberationsans()

# Save one figure as PNG, PDF and SVG (width and height in inches)
save_figure <- function(plot, name, width, height) {
  path <- file.path(out_dir, name)
  ggsave(paste0(path, ".png"), plot, width = width, height = height, dpi = 200, device = ragg::agg_png)
  ggsave(paste0(path, ".pdf"), plot, width = width, height = height, device = pdf_device)
  dsvg(paste0(path, ".svg"), width = width, height = height, standalone = TRUE,
       canvas_id = basename(name),   # unique id, so that figures can share one web page
       fonts = list(sans = "Liberation Sans"))
  print(plot)
  dev.off()
  # Let the browser use Arial or Helvetica where Liberation Sans is not installed
  read_file(paste0(path, ".svg")) %>%
    str_replace_all("Liberation Sans", "Liberation Sans, Arial, Helvetica, sans-serif") %>%
    write_file(paste0(path, ".svg"))
  message("Saved ", name)
}

# =============================================================================
# MAIN FIGURES (proposal)
# =============================================================================

# ---- Figure 1: baseline exploration of control groups ------------------------
# A: every control group, by laboratory. B: each replication against its original.
baseline <- long %>% filter(!is.na(control_mean))

by_laboratory <- function(data, y, low, high, label) {
  ggplot(data, aes(x = str_remove(experiment_id, "EPM"), y = {{ y }})) +
    geom_linerange(aes(ymin = {{ low }}, ymax = {{ high }}, colour = species),
                   na.rm = TRUE, show.legend = FALSE) +
    geom_point_interactive(aes(colour = species, shape = species,
                               fill = species_fill(species, status), tooltip = {{ label }}),
                           size = 2) +
    facet_grid(outcome ~ source, scales = "free_x", space = "free_x", switch = "y",
               labeller = labeller(source = ~ str_remove(.x, "LAB"))) +
    scale_x_discrete(expand = expansion(add = 0.8)) +
    species_scales +
    labs(x = "Experiment (EPM number)", y = NULL, subtitle = "Laboratory") +
    theme(panel.grid.major.x = element_blank(), panel.spacing.x = unit(2, "pt"),
          strip.placement = "outside", axis.text.x = element_text(size = 7.5),
          panel.grid.major.y = element_line(colour = "grey93"),
          plot.subtitle = element_text(hjust = 0.5))
}

fig1a <- by_laboratory(baseline, control_mean, ci_low, ci_high, label_control) +
  geom_hline(yintercept = 50, linetype = "dashed", colour = "grey50") +
  coord_cartesian(ylim = c(0, 100))

# Put the original control mean beside each of its replications
original_means <- baseline %>% filter(is_original) %>%
  select(experiment_id, outcome, original_mean = control_mean)
pairs <- baseline %>% filter(!is_original) %>%
  inner_join(original_means, by = c("experiment_id", "outcome"))

identity_plot <- function(data) {
  ggplot(data, aes(x = original_mean, y = control_mean)) +
    geom_abline(colour = "grey40") +
    facet_wrap(~ outcome) +
    coord_equal(xlim = c(0, 100), ylim = c(0, 100)) +
    species_scales +
    labs(x = "Original control group (%)", y = "Replication control group (%)")
}
fig1b <- identity_plot(pairs) +
  geom_linerange(aes(ymin = ci_low, ymax = ci_high, colour = species), alpha = 0.45,
                 na.rm = TRUE, show.legend = FALSE) +
  geom_point_interactive(aes(colour = species, shape = species,
                             fill = species_fill(species, status), tooltip = label_control), size = 2)

fig1 <- fig1a / fig1b + plot_layout(heights = c(1, 0.95), guides = "collect") +
  plot_annotation(tag_levels = "A")
save_figure(fig1, "fig1_baseline", 13, 11)

# ---- Figure 2: effect sizes, original and replications -----------------------
# One row per study. Each experiment is a small panel with the original on top.
forest <- function(data, x, low, high, label, reference) {
  ggplot(data, aes(x = {{ x }}, y = fct_rev(source))) +
    geom_vline(xintercept = reference, colour = "grey50", linetype = "dashed") +
    geom_linerange(aes(xmin = {{ low }}, xmax = {{ high }}, colour = status),
                   na.rm = TRUE, show.legend = FALSE) +
    geom_point_interactive(aes(colour = status, fill = status, shape = status,
                               tooltip = {{ label }}), size = 2) +
    facet_grid(experiment_id ~ outcome, scales = "free_y", space = "free_y", switch = "y") +
    status_scales + labs(y = NULL) +
    theme(strip.placement = "outside", strip.text.y.left = element_text(angle = 0),
          panel.spacing.y = unit(3, "pt"), panel.grid.major.y = element_blank(),
          axis.text.y = element_text(size = 7.5))
}

# Mice above, rats below; heights follow the number of rows
split_by_species <- function(data, ..., x_label, x_limits) {
  panel <- function(which, title) {
    forest(filter(data, species == which), ...) +
      coord_cartesian(xlim = x_limits) + labs(x = x_label, subtitle = title)
  }
  rows <- epm %>% count(species) %>% deframe()
  (panel("Mouse", "Mice") + labs(x = NULL)) / panel("Rat", "Rats") +
    plot_layout(heights = c(rows[["Mouse"]], rows[["Rat"]]), guides = "collect")
}

effects <- long %>% filter(!is.na(d))
fig2 <- split_by_species(effects, d, d_low, d_high, label_d, reference = 0,
                         x_label = "Cohen's d (treated vs control)", x_limits = c(-3.2, 3.7))
save_figure(fig2, "fig2_effect_sizes", 9, 12)

# ---- Figure 3: statistical power ---------------------------------------------
# Power of each replication to detect the original effect, as given in the table.
# The table has no power for the originals. Figure X6 needs it, so it is computed
# here from the sample size and the effect observed in the original itself.
power_t <- function(d, n1, n2) {   # two-sided t test, alpha = 0.05
  df <- n1 + n2 - 2
  ncp <- abs(d) * sqrt(n1 * n2 / (n1 + n2))
  critical <- suppressWarnings(qt(0.975, df))   # NaN when a group has no animals
  pt(critical, df, ncp, lower.tail = FALSE) + pt(-critical, df, ncp)
}

power_outcomes <- c(time_open_arms = "Time in open arms",
                    pct_time_open_arms = "% time in open arms",
                    open_arm_entries = "Open-arm entries",
                    pct_open_arm_entries = "% open-arm entries")
# The table writes primary outcomes in words: link them to the column names.
# In EPM13, % time in closed arms is 100 - % time in open arms (both out of the
# time spent in the arms), so the effect size and the power are the same.
primary_names <- c("Time in open arms" = "time_open_arms",
                   "Percent time in open arms" = "pct_time_open_arms",
                   "Entries in open arms" = "open_arm_entries",
                   "Percent entries in open arms" = "pct_open_arm_entries",
                   "Percent time in closed arms" = "pct_time_open_arms")
primary <- epm %>% filter(!is_original) %>%
  transmute(experiment_id, source, primary = unname(primary_names[primary_outcome]))

power_data <- map_dfr(names(power_outcomes), ~ mutate(get_outcome(.x), column = .x)) %>%
  left_join(primary, by = c("experiment_id", "source")) %>%
  mutate(power = if_else(is_original, power_t(d, control_n, treated_n), power),
         group = case_when(is_original ~ "Original",
                           !is.na(primary) & primary == column ~ "Replication, primary outcome",
                           TRUE ~ "Replication, other outcome"),
         outcome = factor(power_outcomes[column], levels = power_outcomes),
         label = paste0(experiment_id, " - ", source, "\n", group, "\n",
                        if_else(status == "Replication (excluded)", "Excluded from primary analysis\n", ""),
                        "Power = ", round(100 * power), "%")) %>%
  filter(!is.na(power))

power_colour <- c("Original" = "black", "Replication, primary outcome" = "#1f8a7d",
                  "Replication, other outcome" = "grey62")
power_plot <- function(data) {
  data %>% mutate(x = spread_x(is_original) + if_else(is_original, runif(n(), -0.12, 0.12), 0)) %>%
  ggplot(aes(x = x, y = power)) +
  annotate("rect", xmin = -Inf, xmax = Inf, ymin = 0.8, ymax = Inf, fill = "grey95") +
  geom_hline(yintercept = 0.8, linetype = "dashed", colour = "grey50") +
  geom_point_interactive(aes(colour = group, shape = group, tooltip = label,
                             fill = if_else(status == "Replication (excluded)", "Excluded replication", group)),
                         size = 2.3, stroke = 0.7) +
  facet_wrap(~ outcome, nrow = 1, strip.position = "bottom") +
  scale_colour_manual(values = power_colour, breaks = names(power_colour), name = NULL) +
  scale_x_groups +
  scale_shape_manual(values = setNames(c(22, 21, 21), names(power_colour)),
                     breaks = names(power_colour), name = NULL) +
  scale_fill_manual(values = c(power_colour, "Excluded replication" = "white"),
                    breaks = "Excluded replication", name = NULL) +
  guides(colour = guide_legend(order = 1, override.aes = list(
           fill = power_colour[names(power_colour) %in% data$group])),
         shape = guide_legend(order = 1),
         fill = guide_legend(order = 2, override.aes = list(shape = 21, colour = "grey30"))) +
  scale_y_continuous(limits = c(0, 1.02), breaks = seq(0, 1, 0.2), labels = scales::percent) +
  labs(x = NULL, y = "Statistical power") +
  theme(strip.placement = "outside", panel.grid.major.x = element_blank())
}
fig3 <- power_plot(filter(power_data, !is_original)) +
  scale_x_continuous(breaks = NULL, limits = c(1.6, 2.4))
save_figure(fig3, "fig3_power", 9, 5.5)

# ---- Figure 4: characteristics of the studies --------------------------------
# Grey lines link each original to its own replications.
characteristics <- c(age_start_days = "Age at intervention start (days)",
                     age_epm_days = "Age at the EPM test (days)",
                     weight_g = "Body weight (g)",
                     lux = "Light intensity (lux)")
study_data <- epm %>%
  select(experiment_id, source, species, status, is_original, all_of(names(characteristics))) %>%
  pivot_longer(all_of(names(characteristics)), names_to = "variable") %>%
  filter(!is.na(value)) %>%
  mutate(variable = factor(characteristics[variable], levels = characteristics),
         x = spread_x(is_original),
         label = paste0(experiment_id, " - ", source, "\n", signif(value, 3)))

study_links <- study_data %>% filter(!is_original) %>%
  inner_join(study_data %>% filter(is_original) %>% select(experiment_id, variable, original = value),
             by = c("experiment_id", "variable"))

characteristics_plot <- function(data, links) {
  ggplot(data, aes(x = x, y = value)) +
    geom_segment(data = links, aes(x = 1, xend = x, y = original, yend = value),
                 colour = "grey80", linewidth = 0.35) +
    geom_point_interactive(aes(colour = status, fill = status, shape = status, tooltip = label), size = 2) +
    geom_text(data = count(data, variable, species, is_original),
              aes(x = if_else(is_original, 1, 2), label = paste0("n=", n), y = Inf),
              vjust = 1.4, size = 2.9, colour = "grey30") +
    facet_wrap(~ variable + species, scales = "free_y", ncol = 4,
               labeller = labeller(species = c(Mouse = "Mice", Rat = "Rats"), .multi_line = TRUE)) +
    scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0.03, 0.14))) +
    scale_x_groups + status_scales + labs(x = NULL, y = NULL) +
    theme(panel.grid.major.x = element_blank())
}
fig4 <- characteristics_plot(study_data, study_links)
save_figure(fig4, "fig4_characteristics", 10, 6.5)

# ---- Figure 5: risk of bias of the original studies --------------------------
rob_domains <- c(rob_sequence_generation = "Sequence generation",
                 rob_baseline_characteristics = "Baseline characteristics",
                 rob_allocation_concealment = "Allocation concealment",
                 rob_random_housing = "Random housing",
                 rob_experiment_blinding = "Blinding of caregivers and investigators",
                 rob_random_outcome_assessment = "Random outcome assessment",
                 rob_outcome_assessor_blinding = "Blinding of outcome assessors",
                 rob_incomplete_outcome_data = "Incomplete outcome data",
                 rob_selective_reporting = "Selective outcome reporting",
                 rob_pseudoreplication = "Other: pseudoreplication",
                 rob_procedural_equivalence = "Other: procedural equivalence")
rob_levels <- c(Yes = "Low risk", Unclear = "Unclear risk", No = "High risk")
rob_colour <- c("Low risk" = "#4a90c2", "Unclear risk" = "#f0e2b6", "High risk" = "#c8443a")
rob_symbol <- c("Low risk" = "+", "Unclear risk" = "?", "High risk" = "\u2013")

rob <- epm %>% filter(is_original) %>%
  select(experiment_id, all_of(names(rob_domains))) %>%
  pivot_longer(-experiment_id, names_to = "domain", values_to = "judgement") %>%
  mutate(domain = factor(rob_domains[domain], levels = rev(rob_domains)),
         judgement = factor(rob_levels[judgement], levels = rob_levels),
         label = paste0(experiment_id, "\n", domain, ": ", judgement))

fig5a <- ggplot(rob, aes(y = domain, fill = judgement)) +
  geom_bar(position = position_fill(reverse = TRUE), width = 0.75) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.04))) +
  labs(x = "Original studies (n = 17)", y = NULL) + theme(legend.position = "none")
fig5b <- ggplot(rob, aes(x = str_remove(experiment_id, "EPM"), y = domain, fill = judgement)) +
  geom_tile_interactive(aes(tooltip = label), colour = "white", linewidth = 0.7) +
  geom_text(aes(label = rob_symbol[judgement]), size = 3.6, colour = "black") +
  scale_x_discrete(expand = c(0, 0)) +
  labs(x = "Experiment (EPM number)", y = NULL) +
  theme(axis.text.y = element_blank(), axis.ticks.y = element_blank(), panel.grid = element_blank())
fig5 <- fig5a + fig5b + plot_layout(widths = c(1, 1.5), guides = "collect") +
  plot_annotation(tag_levels = "A") & scale_fill_manual(values = rob_colour, name = NULL)
save_figure(fig5, "fig5_risk_of_bias", 11, 4.6)

# ---- Figure 6: replication success -------------------------------------------
criteria_experiment <- c(
  original_within_replication_95pi = "Original within the replications' 95% prediction interval",
  replication_meta_within_original_95ci = "Meta-analytic estimate within the original 95% CI",
  fixed_effect_meta_significant_same_direction = "Meta-analytic estimate significant, same direction",
  majority_significant_same_direction = "At least 50% of replications significant, same direction",
  majority_subjective_replication_success = "At least 50% of laboratories judged it successful")
criteria_replication <- c(
  replication_within_original_95ci = "Replication within the original 95% CI",
  significant_same_direction = "Replication significant, same direction",
  subjective_replication_success = "Laboratory judged it successful")

count_success <- function(data, criteria, level) {
  data %>% select(all_of(names(criteria))) %>%
    pivot_longer(everything(), names_to = "criterion") %>%
    filter(value %in% c("Yes", "No")) %>%
    group_by(criterion) %>%
    summarise(yes = sum(value == "Yes"), n = n()) %>%
    mutate(level = level, criterion = criteria[criterion])
}
success <- bind_rows(
  count_success(filter(epm, is_original), criteria_experiment, "By experiment"),
  count_success(filter(epm, status == "Replication"), criteria_replication, "By replication")) %>%
  mutate(criterion = factor(criterion, levels = rev(c(criteria_experiment, criteria_replication))))

fig6 <- ggplot(success, aes(x = yes / n, y = criterion)) +
  geom_col_interactive(aes(tooltip = paste0(criterion, "\n", yes, " of ", n)), fill = "#1f8a7d", width = 0.65) +
  geom_text(aes(label = paste0(yes, "/", n)), hjust = -0.2, size = 3.3) +
  facet_grid(level ~ ., scales = "free_y", space = "free_y") +
  scale_x_continuous(limits = c(0, 1), labels = scales::percent, expand = c(0, 0)) +
  labs(x = "Criterion met", y = NULL) +
  theme(panel.grid.major.y = element_blank(), plot.margin = margin(5, 18, 5, 5))
save_figure(fig6, "fig6_replication_success", 9, 4)

# =============================================================================
# FIGURES S1 TO S12
# =============================================================================

# ---- Figure S1: reporting of methods -----------------------------------------
reporting_fields <- c(
  age_reported = "Age at intervention start", age_at_epm_reported = "Age at the EPM test",
  weight_reported = "Body weight", animal_source = "Animal source", handling = "Handling",
  prior_behavioral_testing = "Prior behavioural testing", illumination_description = "Lighting description",
  illuminance_lux = "Light intensity (lux)", test_start_period = "Time of testing",
  circadian_phase = "Circadian phase", room_habituation = "Room habituation",
  apparatus_material = "Apparatus material", open_arm_length_cm = "Arm length",
  closed_arm_wall_height_cm = "Closed-arm wall height", maze_height_cm = "Maze height",
  starting_position_orientation = "Starting position")
reporting_colour <- c("Reported" = "#4a90c2", "Unclear" = "#f0c96b",
                      "Not reported" = "#c8443a", "Not applicable (prenatal intervention)" = "grey85")

reporting <- epm %>%
  mutate(group = if_else(is_original, "Original studies (n = 17)", "Replications (n = 41)")) %>%
  select(group, all_of(names(reporting_fields))) %>%
  pivot_longer(-group, names_to = "field") %>%
  mutate(category = case_when(value %in% c("NA", "Prenatal intervention") ~ "Not applicable (prenatal intervention)",
                              value %in% c("Not reported", "Unclear") ~ value,
                              TRUE ~ "Reported"),
         category = factor(category, levels = names(reporting_colour)),
         field = factor(reporting_fields[field], levels = rev(reporting_fields))) %>%
  count(group, field, category) %>%
  group_by(group, field) %>% mutate(total = sum(n)) %>% ungroup()

figS1 <- ggplot(reporting, aes(x = n / total, y = field, fill = category)) +
  geom_col_interactive(aes(group = category, tooltip = paste0(field, "\n", category, ": ", n, " of ", total)),
                       position = position_stack(reverse = TRUE), width = 0.75) +
  facet_wrap(~ group) +
  scale_x_continuous(labels = scales::percent, expand = expansion(mult = c(0, 0.04))) +
  scale_fill_manual(values = reporting_colour, name = NULL) +
  labs(x = "Proportion", y = NULL) + theme(panel.spacing.x = unit(18, "pt"))
save_figure(figS1, "figS1_reporting", 10, 5.5)

# ---- Figure S2: replication success of each experiment -----------------------
success_colour <- c("Yes" = "#4a90c2", "No" = "#c8443a", "Not applicable" = "grey88")
success_tiles <- epm %>% filter(is_original) %>%
  select(experiment_id, all_of(names(criteria_experiment))) %>%
  pivot_longer(-experiment_id, names_to = "criterion") %>%
  mutate(criterion = factor(criteria_experiment[criterion], levels = rev(criteria_experiment)),
         value = factor(if_else(value == "NA", "Not applicable", value), levels = names(success_colour)))
figS2 <- ggplot(success_tiles, aes(x = str_remove(experiment_id, "EPM"), y = criterion, fill = value)) +
  geom_tile_interactive(aes(tooltip = paste0(experiment_id, "\n", criterion, ": ", value)),
                        colour = "white", linewidth = 0.8) +
  geom_text(aes(label = c(Yes = "+", No = "\u2013", "Not applicable" = "")[as.character(value)]), size = 4) +
  scale_fill_manual(values = success_colour, name = NULL) +
  scale_x_discrete(expand = c(0, 0)) + scale_y_discrete(expand = c(0, 0)) +
  labs(x = "Experiment (EPM number)", y = NULL) + theme(panel.grid = element_blank())
save_figure(figS2, "figS2_success_by_experiment", 10, 3.2)

# ---- Figure S3: why replications were excluded -------------------------------
excluded <- epm %>% filter(status == "Replication (excluded)") %>%
  transmute(replication = paste(experiment_id, source), reason = replication_exclusion_reason) %>%
  separate_rows(reason, sep = "; ")
figS3 <- ggplot(excluded, aes(x = reason, y = fct_rev(replication))) +
  geom_point_interactive(aes(tooltip = paste0(replication, "\n", reason)), size = 4, colour = "#1f8a7d") +
  scale_x_discrete(position = "top") + labs(x = NULL, y = NULL)
save_figure(figS3, "figS3_exclusion_reasons", 6.5, 4)

# ---- Figure S4: do time and entries agree? -----------------------------------
# One point per control group that has both measures.
# Excluded replications are drawn but do not enter the correlation.
agreement <- baseline %>% select(experiment_id, source, species, status, outcome, control_mean) %>%
  pivot_wider(names_from = outcome, values_from = control_mean) %>%
  rename(time = `% time in open arms`, entries = `% open-arm entries`) %>% drop_na(time, entries) %>%
  mutate(group = if_else(status == "Original", "Original studies", "Replications"),
         label = sprintf("%s - %s\n%% time: %.1f\n%% entries: %.1f", experiment_id, source, time, entries))
correlation <- agreement %>% filter(status != "Replication (excluded)") %>% group_by(group) %>%
  summarise(test = list(cor.test(time, entries)), n = n()) %>%
  mutate(text = map2_chr(test, n, ~ sprintf("r = %.2f [%.2f, %.2f], n = %d",
                                            .x$estimate, .x$conf.int[1], .x$conf.int[2], .y)))
figS4 <- ggplot(agreement, aes(x = time, y = entries)) +
  geom_abline(colour = "grey60") +
  geom_point_interactive(aes(colour = species, shape = species,
                             fill = species_fill(species, status), tooltip = label), size = 2.2) +
  geom_text(data = correlation, aes(x = 98, y = 4, label = text), hjust = 1, size = 3.3) +
  facet_wrap(~ group) + coord_equal(xlim = c(0, 100), ylim = c(0, 100)) + species_scales +
  labs(x = "% time in open arms (control mean)", y = "% open-arm entries (control mean)")
save_figure(figS4, "figS4_time_vs_entries", 8, 4.9)

# ---- Figure S5: variability of control groups --------------------------------
# Coefficient of variation = SD / mean. Medians leave out excluded replications.
variability <- baseline %>% filter(control_n > 1, control_mean > 0, !is.na(control_sd)) %>%
  mutate(cv = control_sd / control_mean, x = spread_x(is_original),
         label = sprintf("%s\nCV = %.2f", label, cv))
variability_links <- variability %>% filter(!is_original) %>%
  inner_join(variability %>% filter(is_original) %>% select(experiment_id, outcome, original = cv),
             by = c("experiment_id", "outcome"))
figS5 <- ggplot(variability, aes(x = x, y = cv)) +
  geom_segment(data = variability_links, aes(x = 1, xend = x, y = original, yend = cv),
               colour = "grey82", linewidth = 0.35) +
  geom_point_interactive(aes(colour = status, fill = status, shape = status, tooltip = label), size = 2.2) +
  stat_summary(data = filter(variability, status != "Replication (excluded)"),
               aes(x = if_else(is_original, 1.28, 2.32), group = is_original), fun = median,
               geom = "crossbar", width = 0.14, linewidth = 0.4) +
  facet_wrap(~ outcome) + scale_x_groups + status_scales + scale_y_continuous(limits = c(0, NA)) +
  labs(x = NULL, y = "Coefficient of variation (SD / mean)") + theme(panel.grid.major.x = element_blank())
save_figure(figS5, "figS5_variability", 7.5, 4.8)

# ---- Figure S6: study characteristics and baseline ---------------------------
moderators <- study_data %>% filter(variable != "Age at intervention start (days)") %>%
  inner_join(baseline %>% filter(outcome == "% time in open arms") %>%
               select(experiment_id, source, control_mean), by = c("experiment_id", "source")) %>%
  mutate(label = sprintf("%s - %s\n%s: %s\n%% time: %.1f", experiment_id, source, variable,
                         signif(value, 3), control_mean))
figS6 <- ggplot(moderators, aes(x = value, y = control_mean)) +
  geom_hline(yintercept = 50, linetype = "dashed", colour = "grey50") +
  geom_point_interactive(aes(colour = status, fill = status, shape = status, tooltip = label), size = 2.2) +
  facet_wrap(~ species + variable, scales = "free_x", ncol = 3,
             labeller = labeller(species = c(Mouse = "Mice", Rat = "Rats"))) +
  status_scales + coord_cartesian(ylim = c(0, 100)) +
  labs(x = NULL, y = "% time in open arms (control mean)")
save_figure(figS6, "figS6_moderators", 9, 6.2)

# ---- Figure S7: one figure per experiment ------------------------------------
# Left: control and treated groups of each source. Right: effect sizes.
# The primary outcome is shown; if it is not in the table, % time is used.
outcome_units <- c(time_open_arms = "Time in open arms (s)", pct_time_open_arms = "% time in open arms",
                   open_arm_entries = "Open-arm entries", pct_open_arm_entries = "% open-arm entries")

plot_experiment <- function(id) {
  info <- filter(epm, experiment_id == id)
  outcome <- unname(primary_names[info$primary_outcome[!info$is_original][1]])
  if (is.na(outcome)) outcome <- "pct_time_open_arms"
  data <- get_outcome(outcome) %>% filter(experiment_id == id) %>% mutate(source = fct_drop(source))
  groups <- bind_rows(
    transmute(data, source, status, group = "Control", mean = control_mean, sd = control_sd, n = control_n),
    transmute(data, source, status, group = "Treated", mean = treated_mean, sd = treated_sd, n = treated_n)) %>%
    filter(!is.na(mean)) %>%
    mutate(half = ci_half(sd, n), low = pmax(mean - half, 0),
           high = pmin(mean + half, if (str_starts(outcome, "pct")) 100 else Inf),
           label = sprintf("%s - %s\nMean = %.1f, n = %.0f", source, group, mean, n))
  left <- ggplot(groups, aes(x = group, y = mean, colour = status, fill = status, shape = status)) +
    geom_linerange(aes(ymin = low, ymax = high), na.rm = TRUE, show.legend = FALSE) +
    geom_point_interactive(aes(tooltip = label), size = 2.5, show.legend = TRUE) +
    facet_wrap(~ source, nrow = 1) + status_scales +
    scale_y_continuous(limits = c(0, NA), expand = expansion(mult = c(0.02, 0.06))) +
    labs(x = NULL, y = outcome_units[[outcome]]) + theme(panel.grid.major.x = element_blank())
  right <- data %>% filter(!is.na(d)) %>%
    ggplot(aes(x = d, y = fct_rev(source), colour = status, fill = status, shape = status)) +
    geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
    geom_linerange(aes(xmin = d_low, xmax = d_high)) +
    geom_point_interactive(aes(tooltip = sprintf("%s\nd = %.2f [%.2f, %.2f]", source, d, d_low, d_high)), size = 2.5) +
    status_scales + labs(x = "Cohen's d", y = NULL) + theme(legend.position = "none")
  original <- filter(info, is_original)
  left + right + plot_layout(widths = c(nrow(data), 2)) +
    plot_annotation(title = id, subtitle = str_wrap(paste(original$experimental_group, "vs", original$control_group), 110))
}
walk(unique(epm$experiment_id), ~ save_figure(plot_experiment(.x), paste0("by_experiment/figS7_", .x), 10, 4.2))

# ---- Figure S8: room for the effect (floor and ceiling) ----------------------
# Would the change seen in the original fit in each replication? The arrow starts
# at the control mean and has the size of the original change (treated - control).
original_change <- get_outcome("pct_time_open_arms") %>% filter(is_original) %>%
  transmute(experiment_id, change = treated_mean - control_mean)
room <- long %>% filter(outcome == "% time in open arms") %>%
  inner_join(original_change, by = "experiment_id") %>%
  left_join(distinct(epm, experiment_id, expected_effect), by = "experiment_id") %>%
  mutate(target = control_mean + change,
         label = sprintf("%s\nControl: %.1f%%\nWith the original change (%+.1f points): %.1f%%",
                         label, control_mean, change, target))
room_plot <- function(effect, title) {
  ggplot(filter(room, expected_effect == effect), aes(y = fct_rev(source))) +
    geom_vline(xintercept = c(0, 50), linetype = "dashed", colour = "grey50") +
    geom_segment(aes(x = control_mean, xend = target, yend = fct_rev(source)), colour = "grey55",
                 arrow = arrow(length = unit(4, "pt"), type = "closed")) +
    geom_point_interactive(aes(x = control_mean, colour = status, fill = status, shape = status,
                               tooltip = label), size = 2.2) +
    facet_grid(experiment_id ~ ., scales = "free_y", space = "free_y", switch = "y") +
    status_scales + coord_cartesian(xlim = c(-5, 100)) +
    labs(x = "% time in open arms (control mean)", y = NULL, subtitle = title) +
    theme(strip.placement = "outside", strip.text.y.left = element_text(angle = 0),
          panel.spacing.y = unit(3, "pt"), panel.grid.major.y = element_blank(),
          axis.text.y = element_text(size = 7.5))
}
figS8 <- room_plot("anxiolytic", "Anxiolytic treatments: increase expected") +
  room_plot("anxiogenic", "Anxiogenic treatments: decrease expected") +
  plot_layout(guides = "collect")
save_figure(figS8, "figS8_floor_ceiling", 11, 8)

# ---- Figure S9: meta-regression of baseline on age at the EPM test -----------
# Outcome: control mean of % time in open arms, weighted by its precision.
# Random effects: laboratory, experiment and study. Each original counts as its
# own laboratory. Excluded replications are drawn but do not enter the model.
age_data <- long %>% filter(outcome == "% time in open arms") %>%
  inner_join(select(epm, experiment_id, source, age_epm_days), by = c("experiment_id", "source")) %>%
  filter(!is.na(age_epm_days)) %>%
  mutate(age_months = age_epm_days / 30, variance = control_sd^2 / control_n,
         laboratory = if_else(is_original, paste("Original", experiment_id), as.character(source)),
         study = paste(experiment_id, source),
         label = sprintf("%s\nAge at the test: %.0f days\n%% time: %.1f", label, age_epm_days, control_mean))
age_model <- metafor::rma.mv(control_mean, variance, mods = ~ age_months,
                             random = list(~ 1 | laboratory, ~ 1 | experiment_id, ~ 1 | study),
                             data = filter(age_data, status != "Replication (excluded)"),
                             test = "t", dfs = "contain")
print(age_model)
age_line <- tibble(age_epm_days = seq(min(age_data$age_epm_days), max(age_data$age_epm_days), length.out = 100))
age_fit <- predict(age_model, newmods = age_line$age_epm_days / 30)
age_line <- mutate(age_line, fit = age_fit$pred, low = age_fit$ci.lb, high = age_fit$ci.ub)
figS9 <- ggplot(age_data, aes(x = age_epm_days)) +
  geom_hline(yintercept = 50, linetype = "dashed", colour = "grey50") +
  geom_ribbon(data = age_line, aes(ymin = low, ymax = high), fill = "grey85", alpha = 0.7) +
  geom_line(data = age_line, aes(y = fit), linewidth = 0.8) +
  geom_point_interactive(aes(y = control_mean, colour = status, fill = status, shape = status,
                             tooltip = label), size = 2.4) +
  status_scales + coord_cartesian(ylim = c(0, 100)) +
  labs(x = "Age at the EPM test (days)", y = "% time in open arms (control mean)")
save_figure(figS9, "figS9_age_regression", 7.5, 5)

# ---- Figure S10: weight and age of replications relative to the original -----
relative <- study_links %>%
  filter(variable %in% c("Body weight (g)", "Age at intervention start (days)")) %>%
  mutate(difference = 100 * (value / original - 1),
         variable = factor(str_remove(variable, " \\(.*"), levels = c("Body weight", "Age at intervention start")),
         label = sprintf("%s\nOriginal: %s\nDifference: %+.0f%%", label, signif(original, 3), difference))
relative_summary <- relative %>% filter(status == "Replication") %>% group_by(variable) %>%
  summarise(n = n(), experiments = n_distinct(experiment_id), median = median(difference),
            above = sum(difference > 0))
print(relative_summary)
figS10 <- ggplot(relative, aes(x = difference, y = fct_rev(experiment_id))) +
  geom_vline(xintercept = 0) +
  geom_point_interactive(aes(colour = status, fill = status, shape = status, tooltip = label), size = 2.6) +
  facet_grid(species ~ variable, scales = "free_y", space = "free_y",
             labeller = labeller(species = c(Mouse = "Mice", Rat = "Rats"))) +
  scale_x_continuous(labels = ~ paste0(ifelse(.x > 0, "+", ""), .x, "%")) +
  scale_colour_manual(values = status_colour, name = NULL) +
  scale_fill_manual(values = status_fill, name = NULL) +
  scale_shape_manual(values = status_shape, name = NULL) +
  labs(x = "Difference from the original study", y = NULL)
save_figure(figS10, "figS10_weight_and_age", 9, 5.5)

# ---- Figure S11: how much of the baseline variation comes from laboratories --
# Included replications only. The variance is split into laboratory, experiment,
# other differences between studies and sampling error. It is done twice: with
# % time as in the table, and with time / 300 s for every replication, because the
# table mixes two ways of calculating the percentage.
random_effects <- list(~ 1 | laboratory, ~ 1 | experiment_id, ~ 1 | study)
control_time <- get_outcome("time_open_arms") %>%
  transmute(experiment_id, source, time_mean = control_mean / 3, time_sd = control_sd / 3)
included <- long %>%
  filter(outcome == "% time in open arms", status == "Replication") %>%
  left_join(control_time, by = c("experiment_id", "source")) %>%
  mutate(laboratory = as.character(source), study = paste(experiment_id, source))

# Share of each source of variation, in %. The typical sampling variance follows
# Higgins and Thompson (2002).
variance_shares <- function(components, variance) {
  w <- 1 / variance
  sampling <- (length(w) - 1) * sum(w) / (sum(w)^2 - sum(w^2))
  100 * c(components, sampling) / (sum(components) + sampling)
}
split_variance <- function(mean, sd, definition) {
  d <- included %>% mutate(y = mean, v = sd^2 / control_n)
  model <- metafor::rma.mv(y, v, random = random_effects, data = d)
  # 95% interval from 400 simulated data sets (parametric bootstrap)
  simulated <- simulate(model, nsim = 400, seed = 1)
  shares <- map(simulated, function(y_new) {
    refit <- try(metafor::rma.mv(y_new, v, random = random_effects, data = d), silent = TRUE)
    if (inherits(refit, "try-error")) NULL else variance_shares(refit$sigma2, d$v)
  }) %>% compact() %>% do.call(what = rbind)
  tibble(definition,
         part = c("Laboratory", "Experiment", "Other differences\nbetween studies", "Sampling error"),
         share = variance_shares(model$sigma2, d$v),
         low = apply(shares, 2, quantile, 0.025), high = apply(shares, 2, quantile, 0.975))
}
variance_parts <- bind_rows(
  split_variance(included$control_mean, included$control_sd, "% time as in the table"),
  split_variance(included$time_mean, included$time_sd, "% of 300 s for all")) %>%
  mutate(part = factor(part, levels = rev(unique(part))), definition = fct_inorder(definition))
print(variance_parts)
figS11 <- ggplot(variance_parts, aes(x = share, y = part)) +
  geom_linerange(aes(xmin = low, xmax = high), colour = "#1f8a7d") +
  geom_point_interactive(aes(tooltip = sprintf("%s\n%s\n%.0f%% [%.0f, %.0f]", part, definition, share, low, high)),
                         size = 3, colour = "#1f8a7d") +
  geom_text(aes(label = sprintf("%.0f%%", share)), vjust = -1, size = 3.4) +
  facet_wrap(~ definition) +
  scale_x_continuous(limits = c(0, 100), labels = ~ paste0(.x, "%")) +
  labs(x = "Share of the variation between control groups", y = NULL) +
  theme(panel.spacing.x = unit(18, "pt"))
save_figure(figS11, "figS11_variance_by_laboratory", 9, 3.8)

# ---- Figure S12: meta-regression table ---------------------------------------
# Same model as Figure S9. First one variable at a time, then a small model.
regression_data <- long %>% filter(outcome == "% time in open arms", status != "Replication (excluded)") %>%
  left_join(select(epm, experiment_id, source, age_epm_days, weight_g, lux), by = c("experiment_id", "source")) %>%
  mutate(variance = control_sd^2 / control_n, study = paste(experiment_id, source),
         laboratory = if_else(is_original, paste("Original", experiment_id), as.character(source)),
         replication = as.numeric(!is_original), rat = as.numeric(species == "Rat"),
         age = age_epm_days / 30,              # per 30 days
         weight = log(weight_g) / log(1.1),    # per 10% increase
         light = log2(lux))                    # per doubling
run_regression <- function(formula, model_name) {
  d <- drop_na(regression_data, all_of(all.vars(formula)))
  m <- metafor::rma.mv(control_mean, variance, mods = formula, random = random_effects,
                       data = d, test = "t", dfs = "contain")
  tibble(model = model_name, variable = rownames(m$b), studies = m$k, estimate = as.numeric(m$b),
         ci_low = m$ci.lb, ci_high = m$ci.ub, p = m$pval)
}
regressions <- bind_rows(
  run_regression(~ replication, "One variable at a time"),
  run_regression(~ rat, "One variable at a time"),
  run_regression(~ age, "One variable at a time"),
  run_regression(~ weight + rat, "Weight, adjusted for species"),
  run_regression(~ light, "One variable at a time"),
  run_regression(~ replication + rat + age, "Three variables together"))
write_csv(mutate(regressions, across(c(estimate, ci_low, ci_high), ~ round(.x, 2)), p = signif(p, 2)),
          "data/meta_regression.csv")
print(regressions, n = 20)

term_names <- c(replication = "Replication vs original", rat = "Rat vs mouse",
                age = "Age at the test, each 30 days", weight = "Body weight, each 10% more*",
                light = "Light, each doubling of lux")
regression_rows <- regressions %>%
  filter(variable != "intrcpt", !(model == "Weight, adjusted for species" & variable == "rat")) %>%
  mutate(model = if_else(model == "Three variables together", model, "One variable at a time"),
         term = factor(term_names[variable], levels = rev(term_names)),
         result = sprintf("%.1f [%.1f, %.1f]", estimate, ci_low, ci_high),
         p_text = sprintf("%.2f", p))
column <- function(x, label) geom_text(data = regression_rows, aes(x = x, label = {{ label }}), size = 3.4, hjust = 0)
figS12 <- ggplot(regression_rows, aes(x = estimate, y = term)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_linerange(aes(xmin = ci_low, xmax = ci_high)) +
  geom_point_interactive(aes(tooltip = paste0(term, "\n", result, "\np = ", p_text, ", ", studies, " studies")), size = 2.6) +
  column(29, result) + column(49, p_text) + column(57, studies) +
  geom_text(data = tibble(model = "One variable at a time", x = c(29, 49, 57),
                          text = c("Difference [95% CI]", "p", "Studies")),
            aes(x = x, y = Inf, label = text), hjust = 0, vjust = 1.6, size = 3.4, fontface = "bold") +
  facet_grid(model ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_continuous(limits = c(-12, 63), breaks = seq(-10, 20, 10)) +
  scale_y_discrete(expand = expansion(add = c(0.6, 1.1))) +
  labs(x = "Difference in % time in open arms (percentage points)", y = NULL) +
  theme(panel.grid.major.y = element_blank(), strip.placement = "outside", axis.title.x = element_text(hjust = 0.1))
save_figure(figS12, "figS12_meta_regression", 10, 4.6)

# =============================================================================
# ALTERNATIVES - kept for reference
# =============================================================================

# ---- X1: effect sizes by laboratory ------------------------------------------
figX1 <- by_laboratory(effects, d, d_low, d_high, label_d) + geom_hline(yintercept = 0, colour = "grey40")
save_figure(figX1, "figX1_effect_sizes_by_laboratory", 13, 6)

# ---- X2: baseline by experiment ----------------------------------------------
figX2 <- split_by_species(baseline, control_mean, ci_low, ci_high, label_control, reference = 50,
                          x_label = "Control group (%)", x_limits = c(0, 100))
save_figure(figX2, "figX2_baseline_by_experiment", 9, 12)

# ---- X3: effect sizes without intervals, one line per experiment -------------
figX3 <- ggplot(effects, aes(x = d, y = fct_rev(experiment_id))) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_point_interactive(aes(colour = status, fill = status, shape = status, tooltip = label_d), size = 2.6) +
  facet_grid(species ~ outcome, scales = "free_y", space = "free_y",
             labeller = labeller(species = c(Mouse = "Mice", Rat = "Rats"))) +
  status_scales + labs(x = "Cohen's d (treated vs control)", y = NULL)
save_figure(figX3, "figX3_effect_sizes_compact", 9, 5.8)

# ---- X4: baseline against the original, one point per experiment -------------
# Mean and range of the replications in the primary analysis
experiment_means <- pairs %>% filter(status == "Replication") %>%
  group_by(experiment_id, species, outcome, original_mean) %>%
  summarise(low = min(control_mean), high = max(control_mean), labs = n(),
            control_mean = mean(control_mean), .groups = "drop") %>%
  mutate(label = sprintf("%s\nOriginal: %.1f%%\nReplications: %.1f%% (range %.1f to %.1f, %d labs)",
                         experiment_id, original_mean, control_mean, low, high, labs))
figX4 <- identity_plot(experiment_means) +
  geom_linerange(aes(ymin = low, ymax = high, colour = species)) +
  geom_point_interactive(aes(colour = species, shape = species, fill = species, tooltip = label), size = 2.6)
save_figure(figX4, "figX4_baseline_per_experiment", 8, 4.9)

# ---- X5: control-group size --------------------------------------------------
group_size <- long %>% filter(outcome == "% time in open arms", !is.na(control_n)) %>%
  transmute(experiment_id, source, species, status, is_original, value = control_n,
            variable = "Control-group size (n)", x = spread_x(is_original),
            label = paste0(experiment_id, " - ", source, "\nn = ", control_n))
size_links <- group_size %>% filter(!is_original) %>%
  inner_join(group_size %>% filter(is_original) %>% select(experiment_id, original = value), by = "experiment_id")
figX5 <- characteristics_plot(group_size, size_links)
save_figure(figX5, "figX5_control_group_size", 6, 4)

# ---- X6: power, with the original studies ------------------------------------
save_figure(power_plot(power_data), "figX6_power_with_originals", 10, 5.5)

message("Done. Figures are in ", out_dir)
