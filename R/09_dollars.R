#final report: the money version of the result
# (a) table 4: same model as table 2 but the outcome is price in dollars,
#     so each slope is the $ change per year of age
# (b) figure 4: 5-year loss ($ and share kept) for every buying age 1-10,
#     from the main log model, with 95% bootstrap CI (200 samples)

source("R/00_setup.R")
library(patchwork)

## (a) dollar slopes
f_usd <- price ~ model + state + miles_per_year + cond + seller + clean_title +
  segment:age_young + segment:age_old
m_usd <- lm(f_usd, data = sample)
V_usd <- vcov_hc2(m_usd)

med_price <- sample |>
  mutate(ages = if_else(car_age <= 5, "age 1-5", "age 6-15")) |>
  group_by(segment, ages) |>
  summarise(median_price = median(price), .groups = "drop")

tab3 <- expand_grid(segment = segs, part = c("age_young", "age_old")) |>
  mutate(
    term = paste0("segment", segment, ":", part),
    usd = coef(m_usd)[term],
    se = sqrt(diag(V_usd))[term],
    ages = if_else(part == "age_young", "age 1-5", "age 6-15")
  ) |>
  left_join(med_price, by = c("segment", "ages")) |>
  transmute(
    Segment = segment, Ages = ages,
    `$ change per year` = fmt(usd, 0),
    `95% CI` = paste0("[", fmt(usd - 1.96 * se, 0), ", ", fmt(usd + 1.96 * se, 0), "]"),
    `Median price in this age group` = paste0("$", fmt(median_price, 0))
  )
print(tab3)
cat("Pickup - Compact car, age 1-5 ($):",
    round(coef(m_usd)["segmentPickup:age_young"] - coef(m_usd)["segmentCompact car:age_young"]), "\n")
write_csv(tab3, "output/table4_dollars.csv")
writeLines(knitr::kable(tab3, format = "pipe", align = "llrrr"), "output/table4_dollars.md")

## (b) 5-year loss by buying age, from the main log model
m <- lm(f_main, data = sample)
X <- model.matrix(f_main, data = sample)
y <- sample$log_price
# smearing factor: exp(fitted) is the median, we want the mean price
smear <- mean(exp(residuals(m)))

# average predicted price of the listings in segment s if they were `age` years old
pred_price <- function(cf, s, age) {
  rows <- which(sample$segment == s)
  Xs <- X[rows, ]
  young_cols <- paste0("segment", segs, ":age_young")
  old_cols <- paste0("segment", segs, ":age_old")
  Xs[, c(young_cols, old_cols)] <- 0
  Xs[, paste0("segment", s, ":age_young")] <- min(age, 5)
  Xs[, paste0("segment", s, ":age_old")] <- max(age - 5, 0)
  cf[is.na(cf)] <- 0
  mean(exp(Xs %*% cf)) * smear
}

loss_table <- function(cf) {
  expand_grid(segment = segs, buy_age = 1:10) |>
    mutate(
      p_buy = map2_dbl(segment, buy_age, ~ pred_price(cf, .x, .y)),
      p_sell = map2_dbl(segment, buy_age, ~ pred_price(cf, .x, .y + 5)),
      loss = p_buy - p_sell,
      kept = p_sell / p_buy
    )
}

est <- loss_table(coef(m))

set.seed(2026)
boot <- map_dfr(1:200, function(b) {
  idx <- sample.int(nrow(X), replace = TRUE)
  cf <- lm.fit(X[idx, ], y[idx])$coefficients
  loss_table(cf) |> mutate(rep = b)
})
ci_tab <- boot |>
  group_by(segment, buy_age) |>
  summarise(loss_lo = quantile(loss, 0.025), loss_hi = quantile(loss, 0.975),
            kept_lo = quantile(kept, 0.025), kept_hi = quantile(kept, 0.975),
            .groups = "drop")
est <- left_join(est, ci_tab, by = c("segment", "buy_age")) |>
  mutate(segment = factor(segment, levels = segs))

# data without a model: median price by segment and age
raw_med <- sample |>
  group_by(segment, car_age) |>
  summarise(p = median(price), .groups = "drop")
raw_loss <- raw_med |>
  inner_join(raw_med |> mutate(car_age = car_age - 5), by = c("segment", "car_age"),
             suffix = c("_buy", "_sell")) |>
  filter(car_age <= 10) |>
  transmute(segment, buy_age = car_age, loss = p_buy - p_sell, kept = p_sell / p_buy)

write_csv(est, "output/loss_by_buying_age.csv")
est |> select(segment, buy_age, p_buy, loss, kept) |>
  mutate(across(c(p_buy, loss), round), kept = round(kept, 3)) |>
  print(n = Inf)

p_loss <- ggplot(est, aes(buy_age, loss, color = segment, fill = segment)) +
  geom_ribbon(aes(ymin = loss_lo, ymax = loss_hi), alpha = 0.15, color = NA) +
  geom_line(linewidth = 1) +
  geom_point(data = raw_loss, shape = 1, size = 1.8) +
  scale_y_continuous(labels = scales::label_dollar()) +
  scale_x_continuous(breaks = 1:10) +
  labs(title = "Dollars lost over 5 years", x = "Age when you buy (years)", y = NULL)

p_kept <- ggplot(est, aes(buy_age, kept, color = segment, fill = segment)) +
  geom_ribbon(aes(ymin = kept_lo, ymax = kept_hi), alpha = 0.15, color = NA) +
  geom_line(linewidth = 1) +
  geom_point(data = raw_loss, shape = 1, size = 1.8) +
  scale_y_continuous(labels = scales::label_percent()) +
  scale_x_continuous(breaks = 1:10) +
  labs(title = "Share of price kept after 5 years", x = "Age when you buy (years)", y = NULL)

fig4 <- (p_loss + p_kept) +
  plot_layout(guides = "collect") +
  plot_annotation(
    caption = "Lines = main model (Table 2, col. 3) with 95% bootstrap CI. Circles = median prices in the data, no model.\nCraigslist listings, Apr-May 2021, normal mileage only."
  ) &
  scale_color_manual(values = seg_colors, name = NULL) &
  scale_fill_manual(values = seg_colors, name = NULL) &
  theme_minimal(base_size = 11) &
  theme(panel.grid.minor = element_blank(), legend.position = "top",
        plot.title = element_text(face = "bold", size = 11),
        plot.caption = element_text(color = "grey40", size = 8))
fig4
ggsave("figures/fig4_loss_by_buying_age.png", fig4, width = 9, height = 4.5, dpi = 300, bg = "white")