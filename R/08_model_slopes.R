# final report: yearly % price change at age 1-5 and age 6-15 for each of the 28 models
# same controls as the main model, but each model gets its own two slopes
# makes figures/fig3_model_slopes.png and output/table_a1_model_slopes.csv

source("R/00_setup.R")

f_model <- log_price ~ model + state + miles_per_year + cond + seller + clean_title +
  model:age_young + model:age_old
m <- lm(f_model, data = sample)
V <- vcov_hc2(m)

slopes <- tibble(term = rownames(V)) |>
  filter(str_detect(term, ":age_")) |>
  mutate(
    model = str_remove(str_remove(term, "^model"), ":age_.*$"),
    part = if_else(str_detect(term, "age_young"), "Age 1-5", "Age 6-15"),
    b = coef(m)[term],
    se = sqrt(diag(V))[term],
    pct = to_pct(b),
    lo = to_pct(b - 1.96 * se),
    hi = to_pct(b + 1.96 * se)
  ) |>
  left_join(distinct(sample, model, label, segment), by = "model") |>
  left_join(count(sample, model, name = "n"), by = "model")

# order models by the age 1-5 slope
ord <- slopes |> filter(part == "Age 1-5") |> arrange(pct) |> pull(label)
slopes <- slopes |> mutate(label = factor(label, levels = ord))

fig3 <- ggplot(slopes, aes(pct, label, color = segment)) +
  geom_vline(xintercept = 0, color = "grey60") +
  geom_errorbar(aes(xmin = lo, xmax = hi), width = 0, linewidth = 0.5, orientation = "y") +
  geom_point(size = 2) +
  facet_wrap(~part) +
  scale_color_manual(values = seg_colors, name = NULL) +
  scale_x_continuous(labels = function(x) paste0(x, "%")) +
  labs(title = "Young pickups and some SUVs lose the least per year",
       subtitle = "Yearly % change in asking price for each model, with 95% CI (HC2).\nSame controls as Table 2. Sorted by the age 1-5 slope.",
       x = "% change in price per year of age", y = NULL,
       caption = "Craigslist listings, Apr-May 2021. 35,394 listings, normal mileage only.") +
  theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), panel.grid.major.y = element_blank(),
        legend.position = "top", plot.title = element_text(face = "bold"),
        plot.caption = element_text(color = "grey40", size = 8))
fig3
ggsave("figures/fig3_model_slopes.png", fig3, width = 8, height = 7.5, dpi = 300, bg = "white")

# table for the appendix
tab_a1 <- slopes |>
  select(segment, label, part, pct, lo, hi, n) |>
  mutate(cell = paste0(fmt(pct), " [", fmt(lo), ", ", fmt(hi), "]")) |>
  select(-pct, -lo, -hi) |>
  pivot_wider(names_from = part, values_from = cell) |>
  arrange(segment, label) |>
  mutate(n = format(n, big.mark = ",")) |>
  select(Segment = segment, Model = label, `Age 1-5` = `Age 1-5`, `Age 6-15` = `Age 6-15`, Listings = n)
print(tab_a1, n = Inf)
write_csv(tab_a1, "output/table_a1_model_slopes.csv")
writeLines(knitr::kable(tab_a1, format = "pipe", align = "llrrr"), "output/table_a1_model_slopes.md")

# a strict check: treat each model as one data point and compare
# the age 1-5 slopes of the 6 pickups with the 5 compact cars (Welch t-test)
young <- slopes |> filter(part == "Age 1-5")
young |> group_by(segment) |> summarise(mean = mean(pct), min = min(pct), max = max(pct)) |> print()
t.test(young$pct[young$segment == "Pickup"], young$pct[young$segment == "Compact car"]) |> print()
