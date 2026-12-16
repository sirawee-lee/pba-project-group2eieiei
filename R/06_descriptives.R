# final report: describe the analysis sample (table in the data section)

source("R/00_setup.R")

cat("Clean listings:", nrow(cars), " Analysis sample:", nrow(sample),
    " Models:", n_distinct(sample$model), " States:", n_distinct(sample$state), "\n")
cat("Posting dates:", format(min(sample$posting_date)), "to", format(max(sample$posting_date)), "\n")

desc <- sample |>
  group_by(Segment = segment) |>
  summarise(
    Models = n_distinct(model),
    Listings = n(),
    `Median price ($)` = median(price),
    `Mean age (years)` = mean(car_age),
    `Miles per year (thousand)` = mean(miles_per_year),
    `Dealer (%)` = 100 * mean(seller == "dealer"),
    `Condition missing (%)` = 100 * mean(cond == "missing"),
    `Clean title (%)` = 100 * mean(clean_title)
  )
total <- sample |>
  summarise(
    Segment = "All",
    Models = n_distinct(model),
    Listings = n(),
    `Median price ($)` = median(price),
    `Mean age (years)` = mean(car_age),
    `Miles per year (thousand)` = mean(miles_per_year),
    `Dealer (%)` = 100 * mean(seller == "dealer"),
    `Condition missing (%)` = 100 * mean(cond == "missing"),
    `Clean title (%)` = 100 * mean(clean_title)
  )
desc <- bind_rows(mutate(desc, Segment = as.character(Segment)), total) |>
  mutate(Listings = fmt(Listings, 0), `Median price ($)` = fmt(`Median price ($)`, 0),
         across(c(`Mean age (years)`, `Miles per year (thousand)`), ~ fmt(.x, 1)),
         across(c(`Dealer (%)`, `Condition missing (%)`, `Clean title (%)`), ~ fmt(.x, 0)))
print(desc, width = Inf)
write_csv(desc, "output/table1_descriptives.csv")
writeLines(knitr::kable(desc, format = "pipe", align = "lrrrrrrrr"), "output/table1_descriptives.md")
