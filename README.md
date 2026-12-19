# pba-project-group2eieiei

PBA Fall 2026 team project, Group 2

## Team members

- Sirawee Wutinarongtrakul (李意如) - 110006226
- Teepawin Mueanpetch (趙偉儒) - 112006229
- Warunya Kumpunya (邱品寧) - 112006210

## Project

**Question:** Which used cars lose the least money over a 5-year ownership, and at what age is the best time to buy?

**Data:** [Used Cars Dataset](https://www.kaggle.com/datasets/austinreese/craigslist-carstrucks-data) by Austin Reese on Kaggle. It has about 427,000 used car listings from Craigslist in the U.S., posted in April and May 2021 (CC0 license). The raw file (1.4 GB) is not in the repo. `R/01_clean_data.R` downloads it and makes the cleaned file `data/vehicles_clean.csv.gz`, which is in the repo.

- **Final report: [final_report.md](final_report.md)**
- Milestone 2 proposal: [proposal.md](proposal.md)
- Milestone 3 first look (figures + write-up): [milestone3.md](milestone3.md)
- Milestone 4 first analysis (table + write-up): [milestone4.md](milestone4.md)
- Codebook: [data/codebook.md](data/codebook.md)

## Main result

Most cars lose about the same percent of their price every year (about 11%), so older cars are cheaper to own mainly because they are cheaper to buy. Pickups are different: in their first 5 years they lose about 6% of their price per year, while compact cars lose about 11% (difference: 5.2 percentage points, 95% CI 4.1 to 6.3). This holds for all six pickup models, in hypothesis tests, and in our robustness checks. After age 5, all segments lose about 11-12% per year.

In dollars, young pickups still lose more money per year than young compact cars, because they cost much more. For compact and midsize cars there is no "best age" to buy, only a cheapest one. For pickups, a 1- or 2-year-old one loses fewer dollars over 5 years than a 5-year-old one.

## How to run

Open `pba-project-group2eieiei.Rproj` in RStudio and run the scripts in order. You need the packages `tidyverse`, `knitr`, `scales`, `patchwork` and `quantreg`.

```r
source("R/01_clean_data.R")            # downloads the raw data (1.4 GB) and makes data/vehicles_clean.csv.gz
source("R/02_first_look.R")            # 5-year loss by model and by buying age
source("R/03_figures.R")               # Figure 1 (and Milestone 3 figure 2), saved in figures/
source("R/04_analysis.R")              # Table 2: main regression + bootstrap CI (takes about 2 min)
source("R/05_robustness.R")            # Milestone 4 check without model years 2019-2021
source("R/06_descriptives.R")          # Table 1: the analysis sample
source("R/07_tests.R")                 # Table 3: hypothesis tests (HC2) + state cluster bootstrap
source("R/08_model_slopes.R")          # Figure 2 + Table A1: slopes for each of the 28 models
source("R/09_dollars.R")               # Table 4 + Figure 3: dollar loss and best buying age (about 1 min)
source("R/10_robustness_subgroups.R")  # Table 5: robustness checks and subgroups
```

Scripts 06-10 use `R/00_setup.R`, which builds the analysis sample. The cleaned file is already in the repo, so you can skip the first step. Tables are saved in `output/` and figures in `figures/`.

## Files

| Folder | What is inside |
|---|---|
| `R/` | All R code |
| `data/` | Cleaned data and codebook (raw data is downloaded by `R/01_clean_data.R`) |
| `output/` | Tables of the final report (`.md` and `.csv`) |
| `figures/` | Figures of the final report |