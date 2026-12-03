# robustness check for table 1
# 2021 had a chip shortage that pushed up prices of young used cars.
# here we drop model years 2019-2021 (age 0-2) and run model (3) again
# to see if young pickups still lose less % per year than compact cars.

library(tidyverse)

cars <- read_csv("data/vehicles_clean.csv.gz", show_col_types = FALSE)

models <- tribble(
  ~manufacturer, ~model_base, ~segment,
  "honda", "civic", "Compact car", "toyota", "corolla", "Compact car",
  "nissan", "sentra", "Compact car", "hyundai", "elantra", "Compact car",
  "volkswagen", "jetta", "Compact car",
  "toyota", "camry", "Midsize car", "honda", "accord", "Midsize car",
  "nissan", "altima", "Midsize car", "hyundai", "sonata", "Midsize car",
  "ford", "fusion", "Midsize car", "chevrolet", "malibu", "Midsize car",
  "toyota", "rav4", "SUV", "honda", "cr-v", "SUV", "nissan", "rogue", "SUV",
  "ford", "escape", "SUV", "chevrolet", "equinox", "SUV",
  "subaru", "forester", "SUV", "jeep", "wrangler", "SUV",
  "jeep", "grand cherokee", "SUV", "ford", "explorer", "SUV",
  "toyota", "highlander", "SUV", "toyota", "4runner", "SUV",
  "ford", "f-150", "Pickup", "chevrolet", "silverado", "Pickup",
  "ram", "1500", "Pickup", "gmc", "sierra", "Pickup",
  "toyota", "tacoma", "Pickup", "toyota", "tundra", "Pickup"
)

segs <- c("Compact car", "Midsize car", "SUV", "Pickup")

sample <- cars |>
  inner_join(models, by = c("manufacturer", "model_base")) |>
  filter(between(car_age, 1, 15),
         between(odometer, 8000 * car_age, 16000 * car_age)) |>
  mutate(segment = factor(segment, levels = segs),
         model = paste(manufacturer, model_base),
         log_price = log(price),
         age_young = pmin(car_age, 5),
         age_old = pmax(car_age - 5, 0),
         miles_per_year = odometer / car_age / 1000,
         cond = case_when(
           condition %in% c("new", "like new", "excellent", "good") ~ "good or better",
           is.na(condition) ~ "missing",
           TRUE ~ condition),
         cond = fct_relevel(cond, "good or better"),
         clean_title = as.integer(title_status %in% "clean"))

f3 <- log_price ~ model + state + miles_per_year + cond + seller + clean_title +
  segment:age_young + segment:age_old

all_years <- lm(f3, data = sample)
no_shortage <- lm(f3, data = filter(sample, year <= 2018))

to_pct <- function(b) round(100 * (exp(b) - 1), 1)
slopes <- paste0("segment", rep(segs, 2), ":", rep(c("age_young", "age_old"), each = 4))

tibble(term = slopes,
       all_years = to_pct(coef(all_years)[slopes]),
       drop_2019_2021 = to_pct(coef(no_shortage)[slopes])) |>
  print()

cat("Listings: all years =", nobs(all_years),
    " without 2019-2021 =", nobs(no_shortage), "\n")
