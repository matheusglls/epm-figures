// Texts shown on the web page (index.html), one block per figure.
//   stage      "figures" or "alternatives": the section of the page
//   file       path of the figure without extension; use figures/final/... once approved
//   previous   slides that showed the earlier version
//   discussed  slide comments and meeting of 14 December 2026
//   analysis   how the numbers were obtained
//   changed    what changed in this version, and why
//   open       questions to decide
const FIGURES = [
  {
    id: "Figure 1", stage: "figures", file: "figures/draft/fig1_baseline", previous: [1, 5],
    title: "Baseline exploration of the open arms",
    caption: "Open-arm exploration in control groups. (A) Mean and 95% CI by laboratory; each point is the control group of one experiment. Dashed line: 50%. (B) Each replication (y-axis) against its original study (x-axis); above the diagonal, replication controls explored the open arms more than original controls. Intervals are cut at 0% and 100%. Open symbols: replications excluded from the primary analysis. EPM37 LAB76 has no interval because it had one control animal. % time was calculated in two ways: out of the whole test (300 s) or only out of the time spent in the arms, usually following the original study. The first gives lower values, so laboratories are not strictly comparable (see Figure S11).",
    discussed: [
      "Rats and mice can share the plot: the test has the same principle in both species.",
      "Some filled points had no error bar. Was n equal to 1?",
      "Excluded replications stay in the plot and are marked, because the paper of the Initiative shows fewer replications.",
      "Panels A and B show the same measure and should be one figure."],
    analysis: [
      "Each point is the mean of the control group. The interval is the 95% CI of the mean, from the t distribution, with the SD and n in the table.",
      "A percentage cannot be below 0 or above 100, so intervals are cut at these limits.",
      "Panel B compares each replication with the control mean of its original. It is descriptive, without a test."],
    changed: [
      "The laboratory plot (slide 1) and the diagonal plot (slide 5) were joined, with one legend.",
      "Nine confidence intervals were missing because the old code dropped any interval that went below 0%. They are back. LAB86 had 7 control animals in EPM31 and 3 in EPM46.",
      "Species have different shapes, so the figure can be read in greyscale."],
    open: []
  },
  {
    id: "Figure 2", stage: "figures", file: "figures/draft/fig2_effect_sizes", previous: [6],
    title: "Effect sizes of originals and replications",
    caption: "Cohen's d (treated vs control) and 95% CI. Positive values: more open-arm exploration in the treated group. Empty rows: no data for that outcome. EPM37 LAB76 is not shown because it had no treated animals.",
    discussed: [
      "Effects should be grouped by experiment, but the plot was crowded.",
      "Suggestions: more space, the layout of slide 1, or no confidence intervals.",
      "The meeting kept the intervals and asked for more space.",
      "It should look different from Figure 1, which shows percentages and not effects."],
    analysis: [
      "Cohen's d is the treated mean minus the control mean, divided by the pooled SD. The values and intervals come from the table.",
      "When a study reports a range of sample sizes, the lower one is used."],
    changed: [
      "Each experiment has its own strip and each row has the laboratory code, to separate the experiments.",
      "Mice and rats are in separate blocks, because the old version did not show the species.",
      "The original comes first and experiments are in ascending order, as noted on the slides."],
    open: ["Keep the intervals, or use the version without them (Figure X3)?"]
  },
  {
    id: "Figure 3", stage: "figures", file: "figures/draft/fig3_power", previous: [7],
    title: "Statistical power of the replications",
    caption: "Power of each replication to detect the original Cohen's d with its own sample size (two-sided t test, alpha = 0.05). Green: the primary outcome of that replication. Shaded area: power of at least 80%. The primary outcome of EPM13 is % time in closed arms, which has the same power as % time in open arms because one is 100 minus the other. EPM27 has no green point because its primary outcome (distance travelled) is not in the table; EPM37 LAB76 has none because it had no treated animals.",
    discussed: [
      "Sample sizes were calculated for one primary outcome per experiment, but the plot showed all outcomes in the same way.",
      "The meeting chose to highlight the primary outcome instead of removing the others.",
      "The meeting also asked for a black point for each original study."],
    analysis: [
      "Power is the chance that the replication would find a significant difference if the original effect were true. It is calculated from the original Cohen's d and the sample size of the replication (two-sided t test, alpha = 0.05).",
      "The values come from the table and were recalculated as a check.",
      "Original effects tend to be overestimated in the literature. If so, the true power is lower than shown."],
    changed: [
      "Primary outcomes are green and other outcomes are grey. Of the 27 included replications with a green point, 26 have at least 80% power. The exception is EPM13 LAB91 (66%), where the unit is the litter.",
      "The boxplots were removed because they mixed primary and other outcomes.",
      "The original studies are in Figure X6 and not here, because the table has no power for them."],
    open: [
      "Use this version or the one with the originals (Figure X6)?"]
  },
  {
    id: "Figure 4", stage: "figures", file: "figures/draft/fig4_characteristics", previous: [8],
    title: "Characteristics of originals and replications",
    caption: "Each point is one study, at the midpoint of the reported range. Lines link each original to its replications. Only reported values are shown. Animals exposed before birth (EPM13 and EPM15) have no age or weight at intervention start.",
    discussed: [
      "The comparison of interest is original against replication, not rat against mouse.",
      "The plot did not show which replication belonged to which original.",
      "The weights of mice were flattened by the scale of the rats.",
      "Animals were matched by age, and replication animals tended to be heavier.",
      "Control-group size should leave the figure: larger samples were planned."],
    changed: [
      "Original and replication are side by side within each species.",
      "Lines link each original to its replications.",
      "Each species has its own axis, so the weights of mice can be read.",
      "Age at the EPM test was added, because the intervention can happen weeks before the test.",
      "Control-group size moved to Figure X5.",
      "\"Illuminance\" was replaced by \"light intensity\"."],
    open: []
  },
  {
    id: "Figure 5", stage: "figures", file: "figures/draft/fig5_risk_of_bias", previous: [10, 11],
    title: "Risk of bias of the original studies",
    caption: "Assessment based on the SYRCLE tool, with two added items. (A) Share of the 17 original studies with each judgement. (B) Judgement for each study.",
    discussed: ["Join the two plots as panels A and B.", "The labels at the top overlapped."],
    changed: [
      "The two plots are one figure and share the item names, so the labels no longer overlap.",
      "Red and green were replaced and symbols were added, for colour-blind readers."],
    open: []
  },
  {
    id: "Figure 6", stage: "figures", file: "figures/draft/fig6_replication_success", previous: [12],
    title: "Replication success",
    caption: "Share of experiments (top) and of the 29 replications in the primary analysis (bottom) that met each criterion. Numbers: successes / cases in which the criterion could be evaluated. Criteria from the primary analysis of the Brazilian Reproducibility Initiative.",
    discussed: [
      "One comment asked if it only repeats the paper of the Initiative.",
      "The meeting kept it, because the discussion of the EPM depends on this result.",
      "The axis seemed to go beyond 100%."],
    analysis: [
      "The Brazilian Reproducibility Initiative calculated the criteria, using the log ratio of means and not Cohen's d. They were not recalculated here.",
      "Only replications of the primary analysis are counted. A criterion is counted only when it could be evaluated."],
    changed: ["The axis ends at 100%."],
    open: ["Figure or table?"]
  },
  {
    id: "Figure S1", stage: "figures", file: "figures/draft/figS1_reporting", previous: [9],
    title: "Reporting of methods",
    caption: "Share of original studies and replications with information on each item. In replications, \"Not reported\" means that the item was not recorded in the project files.",
    discussed: [
      "The protocol asked about all items. What does \"not reported\" mean for a replication?",
      "What does \"not applicable\" mean for age, weight and handling?",
      "The meeting kept the replications, to show that planned data collection also has gaps."],
    changed: [
      "The categories were corrected in the audit. \"Not applicable\" is now used only for animals exposed before birth.",
      "Age at the EPM test was added, because it was collected in the audit."],
    open: ["Show only the original studies, as one comment suggests?"]
  },
  {
    id: "Figure S2", stage: "figures", file: "figures/draft/figS2_success_by_experiment", previous: [13],
    title: "Replication success of each experiment",
    caption: "Experiment-level criteria. Grey: not enough included replications to evaluate the criterion.",
    discussed: [
      "EPM09 met all criteria and EPM31 met three.",
      "It says little about the technique."],
    changed: ["Red and green were replaced and symbols were added, for colour-blind readers."],
    open: []
  },
  {
    id: "Figure S3", stage: "figures", file: "figures/draft/figS3_exclusion_reasons",
    title: "Reasons for excluding replications",
    caption: "The 12 replications excluded from the primary analysis and the recorded reasons. A replication can have more than one reason.",
    discussed: ["The other figures show the excluded replications, so readers need to know why they were excluded."],
    changed: ["New figure. The reasons were collected in the audit."],
    open: ["Figure or table?"]
  },
  {
    id: "Figure S4", stage: "figures", file: "figures/draft/figS4_time_vs_entries",
    title: "Agreement between time and entries",
    caption: "Control-group means of the two measures. Diagonal: equal values. r: Pearson correlation and 95% CI, without the excluded replications (open symbols). The calculation treats groups as independent, although some share a laboratory or an experiment.",
    discussed: ["The group did not agree on whether the two measures match, and suggested a correlation."],
    analysis: [
      "Pearson correlation between the two control means of each group, separately for originals and replications, without the excluded replications.",
      "The groups are treated as independent, although some share a laboratory or an experiment. The interval is therefore narrower than it should be."],
    changed: ["New figure. The measures are correlated, and the percentage of entries is usually higher than the percentage of time."],
    open: []
  },
  {
    id: "Figure S5", stage: "figures", file: "figures/draft/figS5_variability",
    title: "Variability of control groups",
    caption: "Coefficient of variation (SD / mean) of control groups. Lines link each original to its replications. Bars: medians, without the excluded replications.",
    discussed: ["A comment on the power plot suggested comparing the coefficients of variation of originals and replications, for time and for entries."],
    analysis: [
      "Coefficient of variation: SD divided by the mean of the control group. It allows the comparison of groups with different means.",
      "Bars are medians. There is no test."],
    changed: ["New figure, made from that comment."],
    open: ["Groups with means close to zero have high coefficients. Use another measure?"]
  },
  {
    id: "Figure S6", stage: "figures", file: "figures/draft/figS6_moderators",
    title: "Study characteristics and baseline exploration",
    caption: "Percentage of time in the open arms of control groups against age at the test, body weight and light intensity. Weight was measured at or near intervention start, which can be weeks before the test. Descriptive.",
    discussed: ["A comment on the characteristics plot asked if these variables make a difference, and suggested one scatter plot for each."],
    changed: ["New figure, made from that comment. It uses age at the EPM test and not at intervention start."],
    open: []
  },
  {
    id: "Figure S7", stage: "figures", file: "figures/draft/by_experiment/figS7_EPM01", previous: [14],
    experiments: ["EPM01","EPM02","EPM05","EPM09","EPM11","EPM13","EPM15","EPM19","EPM21","EPM25","EPM27","EPM28","EPM29","EPM31","EPM37","EPM43","EPM46"],
    title: "Each experiment",
    caption: "Left: mean and 95% CI of control and treated groups. Right: Cohen's d and 95% CI. The primary outcome is shown, with two exceptions that show % time in open arms: EPM13 (primary outcome: % time in closed arms) and EPM27 (distance travelled).",
    discussed: [
      "It goes next to the text summary of each experiment.",
      "The lines between groups suggest change over time.",
      "The y-axis should start at zero, and the legend was repeated.",
      "Show individual animals if possible."],
    changed: ["The lines were removed, the y-axis starts at zero and there is one legend."],
    open: []
  },
  {
    id: "Figure S8", stage: "figures", file: "figures/draft/figS8_floor_ceiling",
    title: "Floor and ceiling by type of effect",
    caption: "Symbols: control means. Arrows: the change found in the original study (treated minus control), starting at each control mean. Dashed lines: 0% (floor) and 50% (used here as the ceiling for an anxiolytic effect). At 50% there is no preference for the closed arms if % time was calculated out of the time in the arms; if it was calculated out of the whole test, this point is reached below 50%. EPM27 is not shown because its effect was not classified as anxiolytic or anxiogenic.",
    discussed: ["Asked after the meeting: does the baseline limit the effect, depending on the type of experiment?"],
    analysis: [
      "The change in the original study (treated mean minus control mean, in percentage points) is added to the control mean of each replication. The arrow ends at the result.",
      "If the arrow passes 0%, a decrease of that size is not possible (floor).",
      "For anxiolytic effects, 50% is used as a reference for the ceiling. There is no test."],
    changed: ["New figure. The arrow passes 0% in one replication (EPM05 LAB07) and ends below 2% in two (EPM25 LAB62 and EPM28 LAB07). In anxiolytic experiments, three replications had controls at 50% or more (EPM31 LAB10, EPM37 LAB76 and EPM37 LAB82)."],
    open: ["Is 50% the right ceiling for an anxiolytic effect?"]
  },
  {
    id: "Figure S9", stage: "figures", file: "figures/draft/figS9_age_regression",
    title: "Meta-regression: baseline and age at the EPM test",
    caption: "Percentage of time in the open arms of control groups against age at the test. Line and band: meta-regression with 95% CI, weighted by precision, with random effects for laboratory, experiment and study (36 studies). The excluded replications (open symbols) are not in the model. Nine original studies and EPM37 LAB82 are not shown because their age at the test is not known.",
    discussed: [
      "The meta-regression should use age at the EPM test. Age and weight were recorded at intervention start, which can be weeks before the test.",
      "Weight on the day of the test was not used, because not all laboratories measured it."],
    analysis: [
      "Question: do control animals tested at older ages spend more or less time in the open arms?",
      "Model: meta-regression, which is a regression between studies. Each study is one control mean, and studies with a more precise mean have more weight (1 / variance).",
      "Control groups from the same laboratory or experiment tend to be alike, so they are not independent. The model includes random effects for laboratory, experiment and study to account for this. Each original study counts as its own laboratory.",
      "Result: the slope is the change in % time for each 30 days of age. The band is the 95% CI of the line.",
      "Tests and intervals use the t distribution. The model was fitted by REML with the R package metafor.",
      "Excluded replications are drawn but not used in the model."],
    changed: ["New figure. No clear association: -1.8 percentage points for each 30 days (95% CI -5.3 to 1.7; p = 0.30). The result is similar with the excluded replications, without EPM27 (tested at 28 to 30 days) and after adjusting for species and type of study."],
    open: ["Age at the test is known for only 8 of the 17 original studies. Is this enough? Figure S12 has the other variables."]
  },
  {
    id: "Figure S10", stage: "figures", file: "figures/draft/figS10_weight_and_age",
    title: "Weight and age of the replications compared with the originals",
    caption: "Difference between each replication and its original, using the midpoint of the reported range. Zero: same as the original. Both measures refer to intervention start. Rows without points on one side: the original study did not report that measure. Experiments without either measure are not shown.",
    discussed: [
      "Animals were chosen by age, and those of the replications were heavier than those of the originals.",
      "Figure 4 shows this together with other variables."],
    analysis: [
      "Difference = 100 x (replication / original - 1), with the midpoint of each reported range.",
      "Medians use the replications of the primary analysis. There is no test."],
    changed: ["New figure, to show weight next to age. In the primary analysis, 18 of 22 replications used heavier animals (median difference: +40%), while the median difference in age was +3% (17 replications)."],
    open: []
  },
  {
    id: "Figure S11", stage: "figures", file: "figures/draft/figS11_variance_by_laboratory",
    title: "How much of the baseline variation comes from the laboratory",
    caption: "Variation in % time in open arms between the control groups of the 29 included replications, divided into four sources with a random-effects model. Points: estimates. Lines: 95% intervals from 400 simulations. Left: % time as in the table, which mixes two ways of calculating it. Right: time in open arms divided by 300 s for every replication.",
    discussed: ["Comments on slide 1 asked how much of the variation between baselines comes from the laboratory, and how much from the species."],
    analysis: [
      "Question: when control groups differ from each other, how much of this difference comes from the laboratory?",
      "Model: a random-effects model with only an intercept (R package metafor, REML) divides the variance into four parts.",
      "Laboratory: differences shared by all control groups of the same laboratory. Experiment: differences shared by all replications of the same experiment. Other differences between studies: what is left after laboratory and experiment. Sampling error: chance variation because each group has few animals.",
      "The share of each part is its variance divided by the sum of the four, so the shares add up to 100%.",
      "The 95% intervals come from 400 data sets simulated from the model and analysed in the same way (parametric bootstrap).",
      "Laboratory can only be separated from the rest because 8 of the 14 laboratories did two or more experiments.",
      "Only the included replications are used, because each original study comes from a different laboratory."],
    changed: ["New figure. The laboratory is the largest source: 60% with the values in the table (95% interval: 1 to 85%) and 78% when % time is calculated in the same way for all (43 to 92%). The experiment explains almost nothing. Species is in Figure S12: rats and mice do not clearly differ."],
    open: ["There are 14 laboratories, and 6 of them have only one included replication, so the estimates are imprecise.", "Which of the two calculations should be the main one?"]
  },
  {
    id: "Figure S12", stage: "figures", file: "figures/draft/figS12_meta_regression",
    title: "Meta-regression of baseline exploration",
    caption: "Difference in % time in open arms of control groups for each variable. Points and lines: estimate and 95% CI, from the same model as Figure S9. Studies: number of originals and included replications with that information. *Adjusted for species, because rats and mice have very different weights. Weight was measured at or near intervention start. Intercepts are in data/meta_regression.csv.",
    discussed: [
      "Test the variables that could explain the baseline, and show the results as a table.",
      "Laboratory, species, age, weight and light were mentioned."],
    analysis: [
      "Question: which characteristics are associated with the time that control animals spend in the open arms?",
      "Model: the same as in Figure S9. Studies are weighted by precision, with random effects for laboratory, experiment and study.",
      "Each row is the change in percentage points: between two groups (replication and original, rat and mouse) or for an increase of the variable (30 days, 10% more weight, twice the lux).",
      "Weight and light are on a log scale, because their values vary many times between studies.",
      "In the upper part, each variable has its own model. In the lower part, the three variables are in one model, and each result is adjusted for the other two.",
      "Studies without the information are left out of that model, so the number of studies changes between rows.",
      "The p-values are not corrected for the number of tests. These associations do not show cause: laboratories differ in many ways at the same time."],
    changed: [
      "New figure. Variables were tested one at a time because only 20 of 46 studies have age, weight and light together. The small model has the three variables with least missing data.",
      "Control animals of the replications spent 12.7 percentage points more time in the open arms than those of the originals (95% CI 3.0 to 22.4).",
      "More light was associated with less time in the open arms, but this depends on one replication with 0.09 lux (EPM09 LAB07). Without it, the interval includes zero (-1.3; -4.0 to 1.3)."],
    open: ["Are these the right variables? With so few studies, more variables in one model would give unstable results."]
  },
  {
    id: "Figure X1", stage: "alternatives", file: "figures/draft/figX1_effect_sizes_by_laboratory", previous: [2],
    title: "Effect sizes by laboratory",
    caption: "Data of Figure 2, grouped by laboratory. Positive values: more open-arm exploration in the treated group.",
    discussed: ["Laboratories ran different experiments, so their effects cannot be compared. Figure 2 was preferred."],
    changed: ["New data and symbols."], open: []
  },
  {
    id: "Figure X2", stage: "alternatives", file: "figures/draft/figX2_baseline_by_experiment", previous: [3, 4],
    title: "Baseline by experiment",
    caption: "Data of Figure 1, grouped by experiment. Mean and 95% CI of control groups. Dashed line: 50%.",
    discussed: ["For the baseline, the laboratory matters more than the experiment, because its animals come from the same facility. Figure 1 was preferred."],
    changed: ["Slides 3 and 4 were joined. The original comes first and experiments are in ascending order, as noted on the slides."], open: []
  },
  {
    id: "Figure X3", stage: "alternatives", file: "figures/draft/figX3_effect_sizes_compact",
    title: "Effect sizes without intervals",
    caption: "Data of Figure 2 without confidence intervals, with one line per experiment.",
    discussed: ["A comment suggested this format, used in the paper of the Initiative. The meeting preferred to keep the intervals."],
    changed: ["Made to compare with Figure 2."], open: []
  },
  {
    id: "Figure X4", stage: "alternatives", file: "figures/draft/figX4_baseline_per_experiment", previous: [5],
    title: "Baseline against the original, by experiment",
    caption: "Mean of the replications of each experiment against the original. Bars: range across laboratories. Excluded replications are left out, so EPM15, EPM43 and EPM46 are not shown.",
    discussed: ["A comment suggested one point per experiment, to reduce clutter. The reply was that this hides the variation between replications."],
    analysis: [
      "Mean of the replication control means of each experiment, with the same weight for each laboratory. Bars show the lowest and highest laboratory."],
    changed: ["Made to compare with Figure 1B."], open: []
  },
  {
    id: "Figure X5", stage: "alternatives", file: "figures/draft/figX5_control_group_size", previous: [8],
    title: "Control-group size",
    caption: "Number of independent units in each control group. Units follow the Initiative: litters in the replications of EPM13, cages in those of EPM21 and animals in the others. EPM15 is also a prenatal intervention, but its litters were not recorded; it was excluded for this reason.",
    discussed: ["It only shows that replications had larger samples, which was planned."],
    changed: ["Taken out of Figure 4."], open: []
  },
  {
    id: "Figure X6", stage: "alternatives", file: "figures/draft/figX6_power_with_originals", previous: [7],
    title: "Statistical power, with the original studies",
    caption: "Figure 3 with the original studies in black. The power of each original was calculated for this figure from its own sample size and its own observed effect. It is not in the table.",
    discussed: [
      "The meeting asked for a black point for each original study.",
      "It was also said that post-hoc power does not make sense for the originals."],
    analysis: [
      "Replications: as in Figure 3. Originals: the same formula, with the sample size and the effect observed in the original itself.",
      "This is post-hoc power. It is a transformation of the p-value and does not tell the true power of the original study."],
    changed: ["Black points added. This power depends only on the p-value and sample size of the original study, so it adds little information."],
    open: ["Keep this version?"]
  }
];
