# final report: hypothesis tests for the main model (Week 14)
# test 1: do young pickups lose less % per year than young compact cars?
# test 2 (H1): in each segment, is the yearly drop at age 1-5 different from age 6-15?
# test 3: are the four age 1-5 slopes all the same?
# we use HC2 robust standard errors

source("R/00_setup.R")

m <- lm(f_main, data = sample)
b <- coef(m)
V <- vcov_hc2(m)
b <- b[rownames(V)]

# test a linear combination of coefficients: w = weights (named)
lin_test <- function(w) {
  w_full <- setNames(rep(0, length(b)), names(b))
  w_full[names(w)] <- w
  est <- sum(w_full * b)
  se <- sqrt(drop(t(w_full) %*% V %*% w_full))
  t <- est / se
  tibble(est = est, se = se, t = t, p = 2 * pnorm(-abs(t)))
}

nm <- function(s, part) paste0("segment", s, ":", part)

tests <- bind_rows(
  # test 1: pickup vs each other segment at age 1-5
  map_dfr(c("Compact car", "Midsize car", "SUV"), function(s) {
    w <- setNames(c(1, -1), c(nm("Pickup", "age_young"), nm(s, "age_young")))
    lin_test(w) |> mutate(test = paste0("Pickup vs ", s, ", age 1-5"))
  }),
  # test 2: young vs old slope inside each segment (H1)
  map_dfr(segs, function(s) {
    w <- setNames(c(1, -1), c(nm(s, "age_young"), nm(s, "age_old")))
    lin_test(w) |> mutate(test = paste0(s, ": age 1-5 vs age 6-15"))
  })
) |>
  mutate(diff_log_points = 100 * est, se_log_points = 100 * se) |>
  select(test, diff_log_points, se_log_points, t, p)

# test 3: Wald test that all four age 1-5 slopes are equal (3 restrictions)
young <- nm(segs, "age_young")
R <- matrix(0, 3, length(b), dimnames = list(NULL, names(b)))
for (i in 1:3) {
  R[i, young[i + 1]] <- 1
  R[i, young[1]] <- -1
}
rb <- R %*% b
wald <- drop(t(rb) %*% solve(R %*% V %*% t(R)) %*% rb)
wald_p <- pchisq(wald, df = 3, lower.tail = FALSE)

print(tests, width = Inf)
cat("Wald test, all age 1-5 slopes equal: chi2(3) =", round(wald, 1),
    " p =", format.pval(wald_p, digits = 2), "\n")

# compare normal and HC2 standard errors for the main slopes
se_compare <- tibble(
  term = c(young, nm(segs, "age_old")),
  normal_se = sqrt(diag(vcov(m)))[term],
  hc2_se = sqrt(diag(V))[term]
)
print(se_compare)

# table for the report
tab2 <- tests |>
  mutate(
    `Difference (log points)` = fmt(diff_log_points),
    `Robust SE` = fmt(se_log_points, 2),
    t = fmt(t, 1),
    `p-value` = if_else(p < 0.001, "< 0.001", fmt(p, 3))
  ) |>
  select(Test = test, `Difference (log points)`, `Robust SE`, t, `p-value`) |>
  bind_rows(tibble(Test = "All four age 1-5 slopes equal (Wald, 3 df)",
                   `Difference (log points)` = "",
                   `Robust SE` = "", t = paste0("chi2 = ", fmt(wald, 1)),
                   `p-value` = if_else(wald_p < 0.001, "< 0.001", fmt(wald_p, 3))))

write_csv(tab2, "output/table3_tests.csv")
writeLines(knitr::kable(tab2, format = "pipe", align = "lrrrr"), "output/table3_tests.md")

# check: listings in the same state are not independent, so we also
# resample whole states (cluster bootstrap, 500 samples)
X <- model.matrix(f_main, data = sample)
y <- sample$log_price
st <- sample$state
rows_by_state <- split(seq_len(nrow(X)), st)
set.seed(2026)
pc <- c(nm("Pickup", "age_young"), nm("Compact car", "age_young"))
diff_cl <- replicate(500, {
  pick <- sample(names(rows_by_state), replace = TRUE)
  idx <- unlist(rows_by_state[pick], use.names = FALSE)
  cf <- lm.fit(X[idx, ], y[idx])$coefficients
  to_pct(cf[pc[1]]) - to_pct(cf[pc[2]])
})
cat("Pickup - Compact car, age 1-5 (pp), state cluster bootstrap 95% CI:",
    round(quantile(diff_cl, c(0.025, 0.975), na.rm = TRUE), 1), "\n")
