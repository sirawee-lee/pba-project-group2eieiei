# shared setup for the final report scripts (06-10)
# builds the same analysis sample as 04_analysis.R:
# 28 models, age 1-15, normal mileage (8k-16k miles per year)

library(tidyverse)

dir.create("output", showWarnings = FALSE)
dir.create("figures", showWarnings = FALSE)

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
seg_colors <- c("Compact car" = "#1b9e77", "Midsize car" = "#7570b3",
                "SUV" = "#d95f02", "Pickup" = "#e7298a")

make_label <- function(x) {
  str_to_title(x) |>
    str_replace("Rav4", "RAV4") |>
    str_replace("Cr-V", "CR-V") |>
    str_replace("Gmc", "GMC") |>
    str_replace("4runner", "4Runner") |>
    str_replace("Volkswagen", "VW")
}

cars <- read_csv("data/vehicles_clean.csv.gz", show_col_types = FALSE)

sample <- cars |>
  inner_join(models, by = c("manufacturer", "model_base")) |>
  filter(between(car_age, 1, 15),
         between(odometer, 8000 * car_age, 16000 * car_age)) |>
  mutate(
    segment = factor(segment, levels = segs),
    model = paste(manufacturer, model_base),
    label = make_label(model),
    log_price = log(price),
    age_young = pmin(car_age, 5),
    age_old = pmax(car_age - 5, 0),
    miles_per_year = odometer / car_age / 1000,
    cond = case_when(
      condition %in% c("new", "like new", "excellent", "good") ~ "good or better",
      is.na(condition) ~ "missing",
      TRUE ~ condition
    ),
    cond = fct_relevel(cond, "good or better"),
    clean_title = as.integer(title_status %in% "clean")
  )

# main model (column 3 of table 1)
f_main <- log_price ~ model + state + miles_per_year + cond + seller + clean_title +
  segment:age_young + segment:age_old

to_pct <- function(b) 100 * (exp(b) - 1)
fmt <- function(x, d = 1) formatC(x, format = "f", digits = d, big.mark = ",")

# HC2 robust variance (we don't have the sandwich package, so we do it by hand)
vcov_hc2 <- function(m) {
  X <- model.matrix(m)
  keep <- !is.na(coef(m))
  X <- X[, keep, drop = FALSE]
  e <- residuals(m)
  XtX_inv <- solve(crossprod(X))
  h <- rowSums((X %*% XtX_inv) * X)
  meat <- crossprod(X * (e / sqrt(1 - h)))
  XtX_inv %*% meat %*% XtX_inv
}
