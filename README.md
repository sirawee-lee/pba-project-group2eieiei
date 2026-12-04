# pba-project-group2eieiei

PBA Fall 2026 team project, Group 2

## Team members

- Sirawee Wutinarongtrakul (李意如) - 110006226
- Teepawin Mueanpetch (趙偉儒) - 112006229
- Warunya Kumpunya (邱品寧) - 112006210

## Project

**Question:** Which used cars lose the least money over a 5-year ownership, and at what age is the best time to buy?

**Data:** [Used Cars Dataset](https://www.kaggle.com/datasets/austinreese/craigslist-carstrucks-data) by Austin Reese on Kaggle. It has about 427,000 used car listings from Craigslist in the U.S., posted in April and May 2021 (CC0 license).

- Milestone 2 proposal: [proposal.md](proposal.md)
- Milestone 3 first look (figures + write-up): [milestone3.md](milestone3.md)
- Milestone 4 first analysis (table + write-up): [milestone4.md](milestone4.md)
- Codebook: [data/codebook.md](data/codebook.md)

## How to run

Open `pba-project-group2eieiei.Rproj` in RStudio and run:

```r
source("R/01_clean_data.R")  # downloads the raw data (1.4 GB) and makes data/vehicles_clean.csv.gz
source("R/02_first_look.R")  # 5-year loss by model and by buying age
source("R/03_figures.R")     # Milestone 3 figures, saved in figures/
source("R/04_analysis.R")    # Milestone 4 regression table + bootstrap CI, saved in output/ (takes about 2 min)
source("R/05_robustness.R")  # check: same model without model years 2019-2021 (chip shortage)
```

The cleaned file is already in the repo, so you can skip the first step and run the other scripts directly.

## Main result so far

Pickups keep their value best when they are young. In their first 5 years, pickups lose
about 6% of their price per year, but compact cars lose about 11% (difference: 5.2
percentage points, 95% CI 4.1 to 6.3). After age 5, all segments lose about 11-12% per
year. See Table 1 in [milestone4.md](milestone4.md) and `output/table1_depreciation.md`.
