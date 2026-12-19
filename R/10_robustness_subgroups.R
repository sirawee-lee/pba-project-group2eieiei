# final report: robustness checks and subgroups for the main result
# each column runs the main model (table 2, col. 3) on a different sample or
# with a different model, and reports the age 1-5 slopes and the
# pickup - compact car difference
# (the 2019-2021 check is the same as 05_robustness.R)

source("R/00_setup.R")
library(quantreg)

# states where pickups are a big part of the used car market
# (share of pickups among ALL clean listings, not only our 28 models)
truck_share <- cars |>
  group_by(state) |>
  summarise(share = mean(type %in% c("pickup", "truck")), n = n())
truck_states <- truck_share |> filter(share > median(share)) |> pull(state)
cat("Pickup share by state: median =", round(median(truck_share$share), 3),
    " truck states:", paste(sort(truck_states), collapse = " "), "\n")

wide_sample <- cars |>
  inner_join(models, by = c("manufacturer", "model_base")) |>
  filter(between(car_age, 1, 15),
         between(odometer, 5000 * car_age, 20000 * car_age)) |>
  mutate(
    segment = factor(segment, levels = segs),
    model = paste(manufacturer, model_base),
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

young <- paste0("segment", segs, ":age_young")

run_ols <- function(data, f = f_main) {
  m <- lm(f, data = data)
  V <- vcov_hc2(m)
  b <- coef(m)[young]
  d <- b["segmentPickup:age_young"] - b["segmentCompact car:age_young"]
  w <- setNames(c(1, -1), young[c(4, 1)])
  se_d <- sqrt(drop(t(w) %*% V[names(w), names(w)] %*% w))
  list(b = b, se = sqrt(diag(V))[young], d = d, se_d = se_d, n = nobs(m))
}

# the seller dummy can't be used inside a one-seller sample
f_no_seller <- update(f_main, . ~ . - seller)
# same for condition and title when we keep only clean, good cars
f_no_cond <- update(f_main, . ~ . - cond - clean_title)

checks <- list(
  "Main model" = run_ols(sample),
  "Drop model years 2019-2021" = run_ols(filter(sample, year <= 2018)),
  "Clean title, condition good or better" =
    run_ols(filter(sample, clean_title == 1, cond == "good or better"), f_no_cond),
  "Wider mileage (5k-20k per year)" = run_ols(wide_sample),
  "Dealers only" = run_ols(filter(sample, seller == "dealer"), f_no_seller),
  "Private owners only" = run_ols(filter(sample, seller == "owner"), f_no_seller),
  "Truck states" = run_ols(filter(sample, state %in% truck_states)),
  "Other states" = run_ols(filter(sample, !state %in% truck_states))
)

# median regression: less sensitive to very high or very low asking prices
m_q <- rq(f_main, tau = 0.5, data = sample, method = "fn")
bq <- coef(m_q)[young]
checks[["Median regression"]] <- list(
  b = bq, se = rep(NA, 4),
  d = bq["segmentPickup:age_young"] - bq["segmentCompact car:age_young"],
  se_d = NA, n = nrow(sample)
)

cell <- function(b, se) {
  if (is.na(se)) return(fmt(to_pct(b)))
  paste0(fmt(to_pct(b)), " (", fmt(100 * se, 1), ")")
}

tab4 <- imap_dfr(checks, function(r, name) {
  tibble(
    Sample = name,
    `Compact` = cell(r$b[1], r$se[1]),
    `Midsize` = cell(r$b[2], r$se[2]),
    `SUV` = cell(r$b[3], r$se[3]),
    `Pickup` = cell(r$b[4], r$se[4]),
    # difference in log points, so its SE matches
    `Pickup - Compact (log points)` = if (is.na(r$se_d)) fmt(100 * r$d) else
      paste0(fmt(100 * r$d), " (", fmt(100 * r$se_d, 1), ")"),
    Listings = format(r$n, big.mark = ",")
  )
})
print(tab4, width = Inf)
write_csv(tab4, "output/table5_robustness.csv")
writeLines(knitr::kable(tab4, format = "pipe", align = "lrrrrrr"), "output/table5_robustness.md")

# are the subgroup differences different from each other? (z-test, independent samples)
z_diff <- function(a, b) {
  z <- (checks[[a]]$d - checks[[b]]$d) / sqrt(checks[[a]]$se_d^2 + checks[[b]]$se_d^2)
  cat(a, "vs", b, ": gap =", round(100 * (checks[[a]]$d - checks[[b]]$d), 1),
      "log points, z =", round(z, 2), " p =", round(2 * pnorm(-abs(z)), 3), "\n")
}
z_diff("Dealers only", "Private owners only")
z_diff("Truck states", "Other states")