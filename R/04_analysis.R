# milestone 4 - first analysis
# outcome: log(asking price). we estimate how many % of its price a car loses
# per year of age, for each segment, and if this changes after age 5.
# run 01_clean_data.R first if data/vehicles_clean.csv.gz is missing

library(tidyverse)

dir.create("output", showWarnings = FALSE)
cars <- read_csv("data/vehicles_clean.csv.gz", show_col_types = FALSE)

# same 28 models as 02_first_look.R and 03_figures.R
models <- tribble(
  ~manufacturer, ~model_base, ~segment,
  "honda", "civic", "Compact car",
  "toyota", "corolla", "Compact car",
  "nissan", "sentra", "Compact car",
  "hyundai", "elantra", "Compact car",
  "volkswagen", "jetta", "Compact car",
  "toyota", "camry", "Midsize car",
  "honda", "accord", "Midsize car",
  "nissan", "altima", "Midsize car",
  "hyundai", "sonata", "Midsize car",
  "ford", "fusion", "Midsize car",
  "chevrolet", "malibu", "Midsize car",
  "toyota", "rav4", "SUV",
  "honda", "cr-v", "SUV",
  "nissan", "rogue", "SUV",
  "ford", "escape", "SUV",
  "chevrolet", "equinox", "SUV",
  "subaru", "forester", "SUV",
  "jeep", "wrangler", "SUV",
  "jeep", "grand cherokee", "SUV",
  "ford", "explorer", "SUV",
  "toyota", "highlander", "SUV",
  "toyota", "4runner", "SUV",
  "ford", "f-150", "Pickup",
  "chevrolet", "silverado", "Pickup",
  "ram", "1500", "Pickup",
  "gmc", "sierra", "Pickup",
  "toyota", "tacoma", "Pickup",
  "toyota", "tundra", "Pickup"
)

segs <- c("Compact car", "Midsize car", "SUV", "Pickup")

# same sample as milestone 3: age 1-15, normal mileage (8k-16k miles per year)
sample <- cars |>
  inner_join(models, by = c("manufacturer", "model_base")) |>
  filter(between(car_age, 1, 15),
         between(odometer, 8000 * car_age, 16000 * car_age)) |>
  mutate(
    segment = factor(segment, levels = segs),
    model = paste(manufacturer, model_base),
    log_price = log(price),
    # split age in two parts so each coefficient is the yearly slope in that part
    age_young = pmin(car_age, 5),        # years 1-5
    age_old = pmax(car_age - 5, 0),      # years 6-15
    miles_per_year = odometer / car_age / 1000,  # thousand miles per year
    # many sellers leave condition empty, so we keep "missing" as its own group
    cond = case_when(
      condition %in% c("new", "like new", "excellent", "good") ~ "good or better",
      is.na(condition) ~ "missing",
      TRUE ~ condition
    ),
    cond = fct_relevel(cond, "good or better"),
    clean_title = as.integer(title_status %in% "clean")
  )

cat("Listings:", nrow(sample), " Models:", n_distinct(sample$model),
    " States:", n_distinct(sample$state), "\n")

## models
# (1) one yearly slope per segment, nothing else
f1 <- log_price ~ segment + segment:car_age
# (2) + controls, model and state fixed effects
f2 <- log_price ~ model + state + miles_per_year + cond + seller + clean_title +
  segment:car_age
# (3) main model: slope can change after age 5
f3 <- log_price ~ model + state + miles_per_year + cond + seller + clean_title +
  segment:age_young + segment:age_old

m1 <- lm(f1, data = sample)
m2 <- lm(f2, data = sample)
m3 <- lm(f3, data = sample)

# coefficient on log price -> % change in price per year
to_pct <- function(b) 100 * (exp(b) - 1)

## bootstrap for model 3 (resample listings, Week 13)
X <- model.matrix(f3, data = sample)
y <- sample$log_price
B <- 1000
set.seed(2026)
boot_coef <- matrix(NA, B, ncol(X), dimnames = list(NULL, colnames(X)))
for (b in 1:B) {
  idx <- sample.int(nrow(X), replace = TRUE)
  boot_coef[b, ] <- lm.fit(X[idx, ], y[idx])$coefficients
}

slope_names <- function(part) paste0("segment", segs, ":", part)

# main comparison: pickup minus compact car, yearly % drop at age 1-5
diff_est <- to_pct(coef(m3)["segmentPickup:age_young"]) -
  to_pct(coef(m3)["segmentCompact car:age_young"])
diff_boot <- to_pct(boot_coef[, "segmentPickup:age_young"]) -
  to_pct(boot_coef[, "segmentCompact car:age_young"])

ci <- function(x) quantile(x, c(0.025, 0.975), na.rm = TRUE)
fmt <- function(x) sprintf("%.1f", x)
fmt_ci <- function(x) paste0("[", fmt(ci(x)[1]), ", ", fmt(ci(x)[2]), "]")

## table
rows <- list()
for (s in segs) {
  b_all1 <- coef(m1)[paste0("segment", s, ":car_age")]
  b_all2 <- coef(m2)[paste0("segment", s, ":car_age")]
  b_y <- paste0("segment", s, ":age_young")
  b_o <- paste0("segment", s, ":age_old")
  rows[[length(rows) + 1]] <- tibble(
    term = c(paste0(s, ": all ages"), paste0(s, ": age 1-5"), "", paste0(s, ": age 6-15"), ""),
    `(1)` = c(fmt(to_pct(b_all1)), "", "", "", ""),
    `(2)` = c(fmt(to_pct(b_all2)), "", "", "", ""),
    `(3)` = c("", fmt(to_pct(coef(m3)[b_y])), fmt_ci(to_pct(boot_coef[, b_y])),
              fmt(to_pct(coef(m3)[b_o])), fmt_ci(to_pct(boot_coef[, b_o])))
  )
}
tab <- bind_rows(rows) |>
  bind_rows(tibble(
    term = c("Pickup - Compact car, age 1-5 (pp)", "",
             "Miles, condition, seller, title", "Model and state fixed effects",
             "Observations", "R-squared"),
    `(1)` = c("", "", "No", "No", format(nobs(m1), big.mark = ","),
              sprintf("%.2f", summary(m1)$r.squared)),
    `(2)` = c("", "", "Yes", "Yes", format(nobs(m2), big.mark = ","),
              sprintf("%.2f", summary(m2)$r.squared)),
    `(3)` = c(fmt(diff_est), fmt_ci(diff_boot), "Yes", "Yes",
              format(nobs(m3), big.mark = ","), sprintf("%.2f", summary(m3)$r.squared))
  ))

print(tab, n = Inf)
write_csv(tab, "output/table1_depreciation.csv")
writeLines(knitr::kable(tab, format = "pipe", align = "lrrr"), "output/table1_depreciation.md")

## numbers for the write-up
# control variables in model 3
coef(m3)[c("miles_per_year", "condfair", "condmissing", "sellerowner", "clean_title")] |>
  to_pct() |> round(1) |> print()

# share of price kept if you buy at 3 and sell at 8 (2 young years + 3 old years)
kept <- function(cf, s) {
  exp(2 * cf[paste0("segment", s, ":age_young")] + 3 * cf[paste0("segment", s, ":age_old")])
}
kept_tab <- tibble(
  segment = segs,
  share_kept = map_dbl(segs, ~ kept(coef(m3), .x)),
  ci_low = map_dbl(segs, ~ ci(apply(boot_coef, 1, function(r) kept(r, .x)))[1]),
  ci_high = map_dbl(segs, ~ ci(apply(boot_coef, 1, function(r) kept(r, .x)))[2]),
  median_price_age3 = map_dbl(segs, ~ median(sample$price[sample$segment == .x & sample$car_age == 3]))
) |>
  mutate(loss_5yr = median_price_age3 * (1 - share_kept))
print(kept_tab)
write_csv(kept_tab, "output/share_kept_buy3_sell8.csv")
