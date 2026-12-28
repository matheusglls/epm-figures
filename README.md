# Elevated plus maze: originals and replications

Data, code and figures for a paper on the elevated plus maze (EPM), using 17 original experiments and their 41 replications from the Brazilian Reproducibility Initiative.

Status: draft figures, under discussion among the authors.

## What is here

| Path | Content |
|---|---|
| `data/EPM_table.csv` | The data: one row per original study or replication |
| `data/data_dictionary.csv` | Meaning, type and coding rules of each column |
| `data/table_changes.csv` | Every cell that changed between the first table and the audited one |
| `code/00_update_table.R` | Copies a new version of the Excel table into `data/` |
| `code/01_data.R` | Reads the table and prepares it |
| `code/02_figures.R` | Draws all figures |
| `data/meta_regression.csv` | Results of the meta-regressions (Figure S12), with intercepts |
| `data/plot_data.csv` | Numbers used by the interactive page, made by `01_data.R` |
| `figures/draft/` | Current figures (PNG, PDF and SVG) |
| `figures/final/` | Final figures, once approved |
| `figures/previous/` | Earlier version of the figures, for comparison |
| `figures/figures.js` | Titles, captions and notes on what was discussed and changed |
| `index.html`, `explore.html`, `style.css` | Web page with the figures, and page to make your own |
| `comments.js`, `code/comments.gs` | Comments on the web page |

## Reproduce the figures

You need [R](https://www.r-project.org/) 4.1 or later. From the main folder:

```r
install.packages(c("tidyverse", "patchwork", "ggiraph", "ragg", "metafor"))
source("code/02_figures.R")
```

To use a new version of the table, run this in a terminal and then draw the figures again. Do not save the CSV by hand in Excel.

```
Rscript code/00_update_table.R "path/to/FINAL_EPM_table.xlsx"
```

## Reading the data

- `record_type` separates original studies from replications; `experiment_id` links them.
- `lab_id` is the code of the replicating laboratory.
- `replication_included_primary_analysis` tells whether a replication is in the primary analysis of the Initiative. Excluded ones are drawn with open symbols.
- Missing values are words, not blanks: `Not reported`, `Unclear`, `NA` (not applicable) and `Prenatal intervention`.
- Sample sizes of the replications follow the [data and code of the Initiative](https://github.com/BrazilianReproducibilityInitiative/bri-analysis): the unit is the litter in EPM13, the cage in EPM21 and the animal in the others.
- Effect sizes are Cohen's d, treated minus control. Positive values mean more open-arm exploration in the treated group.
- The replication success criteria were computed by the Initiative on another scale (log ratio of means), so they cannot be recalculated from Cohen's d.

## Make your own figure

`explore.html` plots any variable against another, with colours and filters. You can download the figure and its data, copy a link that opens the same figure, or propose it to the authors.

## Comments

Each figure has a form for a name and a comment. No account is needed. Comments are stored in a Google Sheet and shown on the page. To set it up once:

1. Create an empty Google Sheet and open **Extensions > Apps Script**.
2. Replace the code there with `code/comments.gs` and save.
3. Choose **Deploy > New deployment > Web app**. Set *Execute as* to **Me** and *Who has access* to **Anyone**. Authorise it.
4. Copy the web app address into `COMMENTS_URL`, at the top of `comments.js`.

To hide a comment, write anything in the `hide` column of the sheet.

## Licence

Code: [MIT](LICENSE). Data and figures: [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/).
