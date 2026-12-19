---
title: "Which Used Cars Lose the Least Money?"
subtitle: "Depreciation of 28 popular models in U.S. Craigslist listings, 2021"
author: |
  PBA Fall 2026 (Group 2)\
  `\makebox[\textwidth][c]{\footnotesize{}`{=latex}Sirawee Wutinarongtrakul (李意如) 110006226, Teepawin Mueanpetch (趙偉儒) 112006229, Warunya Kumpunya (邱品寧) 112006210`}`{=latex}
date: "Code and data: <https://github.com/sirawee-lee/pba-project-group2eieiei>"
geometry: margin=2.2cm
fontsize: 11pt
CJKmainfont: "PingFang TC"
colorlinks: true
header-includes:
  - \usepackage{float}
  - \floatplacement{figure}{H}
  - \usepackage{caption}
  - |
    ```{=latex}
    \makeatletter
    \newcommand{\needspace}[1]{\par\penalty-100\begingroup\setlength{\dimen@}{#1}\dimen@ii\pagegoal\advance\dimen@ii-\pagetotal\ifdim\dimen@>\dimen@ii\ifdim\dimen@ii>\z@\vfil\fi\break\fi\endgroup}
    \makeatother
    ```
  - \captionsetup{font=small}
  - \AtBeginDocument{\xeCJKDeclareCharClass{Default}{"2013,"2014,"2018,"2019,"201C,"201D}}
---

```{=latex}
\renewcommand{\contentsname}{Contents}
\tableofcontents
\newpage
```

# 1. Introduction

For most households a car is one of the largest purchases after a home, and most cars that Americans buy are used ones. When people choose a used car, they compare the price today. But the real cost of owning a car also depends on how much of that price is lost when they sell it again. Two cars with the same price can be very different deals if one keeps its value and the other does not.

Our research question is:

> **Which used cars lose the least money over a 5-year ownership, and at what age is the best time to buy?**

The question is **descriptive**. We want to measure how fast the prices of popular models fall with age, and to compare models and segments. We do not claim that a brand or a body type *causes* a car to keep its value.

We started with two hypotheses. **H1 (age):** cars lose value fastest when they are young, so a car bought at 3 to 5 years old loses less over the next 5 years than a car bought at 1 or 2. **H2 (model):** pickup trucks and models with a strong reliability reputation (for example the Toyota Tacoma, Toyota RAV4 and Honda Civic) keep a bigger share of their price than other cars in the same segment.

Using 35,394 Craigslist listings from April–May 2021, we find that **H1 is true in dollars but not in percent**. Compact and midsize cars lose about 11% of their price every year, at every age from 1 to 15. Pickups and SUVs are different: in their first five years they lose much less, about 6% (pickups) and 9% (SUVs) per year, and after age 5 they fall at the same 11–12% rate as other cars. The pickup advantage at age 1–5 is 5.2 percentage points per year (95% CI 4.1 to 6.3). It holds in a hypothesis test, for all six pickup models one by one, and in eight robustness checks. H2 is supported for pickups, but not for reliable sedans: the Civic and Camry lose value as fast as any car in their segment.

# 2. Earlier studies and what we add

**Depreciation follows a constant rate.** Economists have long used used-car prices to measure how assets lose value (for example, Wykoff 1970). Hulten and Wykoff (1981) studied prices of many used assets and found that depreciation is close to *geometric*: an asset loses about the same percent of its value every year. This means that on a log scale, price falls in a straight line with age. Storchmann (2004) compared car depreciation across many countries and found that the yearly rate differs a lot between countries.

**Why young cars are different.** Akerlof (1970) explained that buyers cannot see the quality of a used car, so prices of used cars are pushed down because buyers fear "lemons". An owner who sells a car after only one or two years may know something bad about it, so this idea predicts a fast drop in price in the first years, which is our H1. Gavazza, Lizzeri and Roketskiy (2014) showed that transaction costs strongly affect how many used cars are traded and who owns them.

**Why some models keep their value.** Hendel and Lizzeri (1999) studied adverse selection in durable goods markets and found that the prices of less reliable car brands fall faster with age. This is the idea behind our H2: models with a strong reliability reputation should keep more of their value.

**Mileage.** Engers, Hartmann and Stern (2009) showed that differences in annual miles across brands explain the price declines of used cars. Because age and mileage go together, a study of age must compare cars with similar mileage. We do this both by keeping only cars with normal mileage and by controlling for miles per year.

**What we add.** Most earlier studies estimate one depreciation rate for all cars, or one rate per brand. We add three small new angles. (1) We let the yearly rate be different for young cars (age 1–5) and older cars (age 6–15) and for each segment. This shows that the "fast drop when young" pattern is not true for all cars, and that for pickups it goes in the *opposite* direction. (2) We translate the rates into the decision of a real buyer: how many dollars, and what share of the price, are lost over 5 years for every buying age from 1 to 10. (3) We use 2021 data, a year with a used-car price boom caused by a shortage of computer chips, and we check whether this boom drives our result.

# 3. Data

**Source.** We use the *Used Cars Dataset* by Austin Reese on Kaggle (Version 10, CC0 license). The author collected every used car and truck listing on Craigslist in the United States. Craigslist is a website where dealers and private owners post cars for sale.

**One row** is one car listing. The listings were posted between **April 4 and May 5, 2021**, in all 50 states and Washington, D.C.

**Cleaning** (`R/01_clean_data.R`). The raw file has 426,880 listings. We keep asking prices from \$1,000 to \$150,000 (many listings use \$0 or \$1 as a placeholder), odometer values from 500 to 400,000 miles, and model years 2001–2021. We drop listings with no brand, year or odometer, and keep one copy of listings that were posted more than once. This leaves **230,820 listings**.

**Analysis sample.** We study **28 popular models** in four segments: 5 compact cars, 6 midsize cars, 11 SUVs and 6 pickups (list in Table A1). We keep cars aged 1 to 15 years, and only cars with **normal mileage**, 8,000 to 16,000 miles per year of age. For example, a 5-year-old car must have 40,000 to 80,000 miles. The final sample has **35,394 listings**. Table 1 describes it.

**Variables.** The outcome is the **asking price** in dollars, and in most models its log. Car age is 2021 minus the model year. Controls are miles per year (in thousands), the condition stated by the seller (good or better, fair, salvage, or missing), seller type (dealer or private owner, taken from the listing link), and whether the title is clean. The codebook is in `data/codebook.md`.

\needspace{14\baselineskip}
\begingroup\small

**Table 1: The analysis sample**

| Segment     | Models | Listings | Median price (\$) | Mean age (years) | Miles per year (k) | Dealer (%) | Condition missing (%) | Clean title (%) |
|:--------------|------:|--------:|---------:|--------:|---------:|-------:|----------:|---------:|
| Compact car |      5 |    5,284 |             8,288 |              8.3 |               11.8 |         72 |                    35 |              92 |
| Midsize car |      6 |    7,457 |             8,500 |              8.8 |               12.0 |         71 |                    36 |              92 |
| SUV         |     11 |   11,188 |            14,995 |              8.1 |               11.9 |         82 |                    42 |              94 |
| Pickup      |      6 |   11,465 |            26,000 |              7.5 |               12.0 |         83 |                    45 |              94 |
| All         |     28 |   35,394 |            14,791 |              8.1 |               11.9 |         78 |                    41 |              94 |

*Notes:* One row of data is one Craigslist listing (April 4 – May 5, 2021), age 1–15, normal mileage. Code: `R/06_descriptives.R`.

\endgroup

Pickups are the most expensive segment (median \$26,000, three times a compact car), and they are a bit younger on average. Four out of five listings come from dealers. About 41% of sellers do not report the condition, so we keep "missing" as its own group instead of dropping these listings.

# 4. Method

**What we compare.** Our data are one month of listings, so we cannot follow the same car over time. Instead, we compare cars of **different ages that are for sale at the same time**. For each segment, we ask how much lower the asking price is for a car that is one year older, when the two cars are of the same model, in the same state, with the same miles per year, condition, seller type and title.

**Main model.** We regress the log of the asking price on car age, separately for each segment, and let the slope change at age 5:

$$
\log(\text{price}_i) = \alpha_{\text{model}(i)} + \gamma_{\text{state}(i)} + \sum_{s} \Big( \beta^{\text{young}}_s \cdot \text{age}^{1\text{–}5}_i + \beta^{\text{old}}_s \cdot \text{age}^{6\text{–}15}_i \Big) \cdot 1[\text{segment}_i = s] + X_i'\delta + \varepsilon_i
$$

Here $\text{age}^{1\text{–}5} = \min(\text{age}, 5)$ and $\text{age}^{6\text{–}15} = \max(\text{age}-5, 0)$, so $\beta^{\text{young}}_s$ is the yearly change at age 1–5 and $\beta^{\text{old}}_s$ the yearly change at age 6–15. $\alpha$ and $\gamma$ are model and state fixed effects, and $X_i$ are the controls. We report $100\,(e^{\beta}-1)$, the **percent change in price for one more year of age**. A log model fits the idea of geometric depreciation (Section 2): if a segment loses the same percent every year, its two slopes are equal.

**Why this comparison answers our question.** The question is about the price path of a car as it gets older. The model and state fixed effects make sure we compare, for example, a 3-year-old Civic with an 8-year-old Civic in the same state, not a Civic with a Tacoma or a car in Texas with a car in California. The mileage window and the controls make sure an older car is not cheaper only because it was driven more or is in worse condition.

**The assumption we need.** Our question is descriptive, so we do not need an assumption for a causal effect. But to read our slopes as *what a buyer will lose over time*, we assume that **today's older cars show what today's young cars will be worth when they reach that age**. In other words, the price gap between a 3-year-old and an 8-year-old car in 2021 tells us what a 3-year-old car will lose by 2026. This fails if newer model years are better cars than older ones (for example, with more equipment), or if the whole market moves (Section 7).

**Inference.** For the main table we use 1,000 bootstrap samples, resampling listings (Week 13), for 95% confidence intervals. For hypothesis tests (Week 14) we use t-tests and a Wald test with heteroskedasticity-robust standard errors (HC2). Because listings in the same state may not be independent, we also repeat the bootstrap by resampling whole states.

**Follow-up analyses.** (1) The same model with two slopes for each of the 28 models. (2) The same model with the price in dollars as the outcome, and the predicted 5-year loss for every buying age. (3) Robustness checks and two subgroup comparisons.

# 5. Results

## 5.1 Model-free evidence

![Median asking price by car age (log scale). Grey lines = one model, colored line = median of the segment. A straight line means the same percent loss every year. Code: `R/03_figures.R`.](figures/fig1_price_by_age.png){width=100%}

Figure 1 shows the data before any model. Because the y-axis is on a log scale, a straight line means the car loses the same percent of its price each year. For compact cars, midsize cars and SUVs the lines are close to straight. For pickups the line is clearly flatter at age 1–5 than after it. So the first look already suggests that the "fast drop when young" in H1 is not there in percent, and that pickups are special.

\needspace{44\baselineskip}

## 5.2 Headline result

\begingroup\small

**Table 2: Yearly change in asking price (%) by segment**

|                                          | (1) One slope | (2) + Controls | (3) Two slopes |
|:-------------------------------------------|---------------:|---------------:|-----------------:|
| Compact car: all ages                    |  -11.3 |  -11.2 |                |
| Compact car: age 1–5                     |        |        |          -11.1 |
|                                          |        |        | [-12.0, -10.1] |
| Compact car: age 6–15                    |        |        |          -11.3 |
|                                          |        |        | [-11.5, -11.0] |
| Midsize car: all ages                    |  -12.0 |  -12.1 |                |
| Midsize car: age 1–5                     |        |        |          -11.1 |
|                                          |        |        | [-12.2, -10.2] |
| Midsize car: age 6–15                    |        |        |          -12.3 |
|                                          |        |        | [-12.6, -12.1] |
| SUV: all ages                            |  -12.2 |  -11.6 |                |
| SUV: age 1–5                             |        |        |           -8.7 |
|                                          |        |        |   [-9.2, -8.2] |
| SUV: age 6–15                            |        |        |          -12.2 |
|                                          |        |        | [-12.4, -12.0] |
| Pickup: all ages                         |  -10.8 |  -10.4 |                |
| **Pickup: age 1–5**                      |        |        |       **-5.9** |
|                                          |        |        |   [-6.5, -5.3] |
| Pickup: age 6–15                         |        |        |          -11.6 |
|                                          |        |        | [-11.8, -11.4] |
| **Pickup − Compact car, age 1–5 (pp)**   |        |        |        **5.2** |
|                                          |        |        |     [4.1, 6.3] |
| Miles per year, condition, seller, title |     No |    Yes |            Yes |
| Model and state fixed effects            |     No |    Yes |            Yes |
| Observations                             | 35,394 | 35,394 |         35,394 |
| R-squared                                |   0.74 |   0.84 |           0.84 |

*Notes:* Outcome is log(asking price). Each number is $100\,(e^{b}-1)$, the % change in price for one more year of age. Column (3) lets the yearly change be different at age 1–5 and age 6–15. 95% confidence intervals in brackets from 1,000 bootstrap samples (resampling listings). Code: `R/04_analysis.R`.

\endgroup

Table 2 is our headline result. In column (3), one more year of age in the first five years is linked to a **5.9% lower asking price for a pickup, but an 11.1% lower price for a compact car**. A young pickup therefore loses about **5.2 percentage points less of its price each year** (95% CI 4.1 to 6.3). SUVs are in the middle with 8.7% per year. After age 5 the differences almost disappear, and every segment loses 11–12% a year.

Columns (1) and (2) show why splitting age in two parts matters. With only one slope, pickups look only a little better than compact cars (10.4% vs 11.2% per year in column 2), because their advantage is only in the young years. Adding controls and fixed effects (column 2) changes the slopes very little, but raises the R-squared from 0.74 to 0.84. The controls behave as expected: each extra 1,000 miles per year is linked to a 2.9% lower price, and private owners ask about 9% less than dealers.

\needspace{20\baselineskip}

## 5.3 Hypothesis tests

\begingroup\small

**Table 3: Hypothesis tests on the main model (Table 2, column 3)**

| Null hypothesis: no difference between ...   | Difference (log points) | Robust SE | t (or $\chi^2$) | p-value |
|:----------------------------------------------------|------------:|---------:|----------:|---------:|
| Pickup vs Compact car, age 1–5               |                     5.7 |      0.61 |     9.2 | < 0.001 |
| Pickup vs Midsize car, age 1–5               |                     5.7 |      0.67 |     8.6 | < 0.001 |
| Pickup vs SUV, age 1–5                       |                     3.1 |      0.42 |     7.3 | < 0.001 |
| Compact car: age 1–5 vs age 6–15             |                     0.2 |      0.62 |     0.3 |   0.742 |
| Midsize car: age 1–5 vs age 6–15             |                     1.4 |      0.69 |     2.0 |   0.048 |
| SUV: age 1–5 vs age 6–15                     |                     3.9 |      0.36 |    10.7 | < 0.001 |
| Pickup: age 1–5 vs age 6–15                  |                     6.3 |      0.38 |    16.5 | < 0.001 |
| All four age 1–5 slopes equal (Wald $\chi^2$, 3 df) |                       |           | 136.0 | < 0.001 |

*Notes:* Differences are in log points ($100 \times$ the difference of the coefficients), so they are a little larger than the differences in percent in Table 2. A positive number means the first group loses value more slowly. HC2 robust standard errors. Code: `R/07_tests.R`.

\endgroup

Table 3 tests the comparisons formally. The first three rows reject the null that young pickups lose value at the same rate as young cars of the other segments (all p < 0.001). The Wald test also rejects that all four segments have the same slope at age 1–5.

The middle rows test **H1** directly. H1 says the yearly drop is larger at age 1–5 than at age 6–15, which would be a *negative* difference here. We find no difference for compact cars (p = 0.74), and a small *positive* difference for midsize cars (p = 0.048). For SUVs and pickups the difference is large and positive: they lose value **more slowly** when they are young. So, in percent, we reject H1 for every segment.

The tests above treat every listing as independent. Two stricter checks give the same answer. If we resample whole states instead of listings, the 95% CI for the pickup–compact difference becomes wider, **2.8 to 6.8 pp**, but it is still far from zero. If we treat each *model* as one data point and compare the six pickups with the five compact cars (using the slopes in Section 5.4), the Welch t-test gives p = 0.02 even with only 11 data points.

## 5.4 Results for each model

![Yearly % change in asking price for each of the 28 models at age 1–5 (left) and age 6–15 (right), with 95% CI (HC2). Same controls as Table 2. Full numbers in Table A1. Code: `R/08_model_slopes.R`.](figures/fig3_model_slopes.png){width=82%}

Figure 2 estimates the two slopes for each model. It shows that the pickup result is not driven by one model: **all six pickups** lose between 3.3% (Toyota Tacoma) and 7.3% (GMC Sierra) per year at age 1–5, while most cars lose 10–14%. The models that keep their value best when young are the Tacoma, the Toyota Highlander, the Toyota 4Runner, the Tundra and the Ford F-150. The Jeep Wrangler and Tacoma are also the slowest to lose value after age 5 (8–9% per year). The estimate for the young Chevrolet Malibu is very uncertain (CI from −10.3% to +3.1%), because few young Malibus with normal mileage are listed.

This answers the model part of H2. Pickups do keep more of their value, and so do three Toyota SUVs and pickups. But a reliable reputation alone does not explain it: the Honda Civic (−13.6%), Toyota Camry (−13.1%) and Honda Accord (−12.6%) are among the *fastest* to lose value when young. The Toyota RAV4 is close to the average SUV. So the link between reliability and slower depreciation that Hendel and Lizzeri (1999) found across brands does not show up clearly for these popular sedans.

## 5.5 In dollars: what a buyer loses, and the best age to buy

Percent is not the same as dollars. A slow percent loss on an expensive car can still be a large dollar loss.

\needspace{16\baselineskip}
\begingroup\small

**Table 4: Yearly change in asking price in dollars**

| Segment     | Ages     | \$ change per year |           95% CI | Median price in this age group |
|:------------|:---------|-------------------:|-----------------:|-------------------------------:|
| Compact car | age 1–5  |             -2,359 | [-2,483, -2,234] |                        \$16,000 |
| Compact car | age 6–15 |               -938 |     [-965, -912] |                         \$6,995 |
| Midsize car | age 1–5  |             -2,600 | [-2,733, -2,468] |                        \$17,590 |
| Midsize car | age 6–15 |             -1,108 | [-1,131, -1,086] |                         \$7,000 |
| SUV         | age 1–5  |             -3,178 | [-3,313, -3,044] |                        \$27,495 |
| SUV         | age 6–15 |             -1,623 | [-1,657, -1,589] |                        \$10,995 |
| Pickup      | age 1–5  |             -3,602 | [-3,801, -3,402] |                        \$38,590 |
| Pickup      | age 6–15 |             -2,483 | [-2,529, -2,436] |                        \$19,995 |

*Notes:* Same model as Table 2, column (3), but the outcome is the asking price in dollars. 95% CI from HC2 robust standard errors. 35,394 listings. Code: `R/09_dollars.R`.

\endgroup

Table 4 repeats the main model with the price in dollars. In dollars, H1 *is* true: every segment loses more dollars per year when it is young. A young compact car loses about \$2,400 per year, but after age 5 only about \$940. And in dollars the ranking turns around: a young pickup loses about **\$1,240 more per year** than a young compact car, because it costs more than twice as much.

![Predicted loss over 5 years for each age at which the car is bought. Left: dollars lost. Right: share of the price kept. Lines = main model with 95% bootstrap CI (200 samples). Circles = median prices in the data without a model. Code: `R/09_dollars.R`.](figures/fig4_loss_by_buying_age.png){width=100%}

Figure 3 puts both measures together for a buyer who keeps the car for 5 years. For compact and midsize cars, the share of the price kept is about the same (52–55%) whatever the buying age, so the dollar loss simply falls as the car gets older and cheaper: from about \$9,500 when buying a 1-year-old compact car to \$3,300 when buying a 10-year-old one. **For these cars there is no "best age", only a cheapest one**: an older car loses fewer dollars because it costs less.

For pickups the picture is different. A pickup bought at age 1 keeps 69% of its price after 5 years, but one bought at age 5 keeps only 54%. In dollars, the 5-year loss even goes *up* from about \$14,000 (buy at 1) to \$16,500 (buy at 5), and only falls when the pickup is bought after age 5. So for someone who wants a pickup, a 1- or 2-year-old one is the best deal among young pickups: it costs more, but it loses fewer dollars than a 4- or 5-year-old one. SUVs are in between.

The circles in Figure 3 are simple medians of the data without a model. They follow the model for the dollar loss, but jump around for the share kept after age 5, because the mix of models at each age changes. Our model compares the same model across ages, so it does not have this problem.

## 5.6 Robustness checks and subgroups

\needspace{22\baselineskip}
\begingroup\small

\footnotesize

**Table 5: Age 1–5 yearly change (%) in other samples and models**

| Sample | Compact | Midsize | SUV | Pickup | Pickup − Compact (log points) | Listings |
|:----------------------------------------|---------:|---------:|---------:|---------:|------------:|---------:|
| (1) Main model | -11.1 | -11.1 | -8.7 | -5.9 | 5.7 | 35,394 |
|  | (0.5) | (0.6) | (0.3) | (0.3) | (0.6) |  |
| (2) Drop model years 2019–2021 | -12.4 | -11.7 | -8.1 | -3.6 | 9.5 | 32,810 |
|  | (0.9) | (0.8) | (0.4) | (0.5) | (1.1) |  |
| (3) Clean title, condition good or better | -11.4 | -10.7 | -7.8 | -5.0 | 7.0 | 18,962 |
|  | (0.8) | (0.9) | (0.4) | (0.4) | (0.9) |  |
| (4) Wider mileage (5k–20k per year) | -11.3 | -11.2 | -9.0 | -5.8 | 6.0 | 53,072 |
|  | (0.4) | (0.5) | (0.2) | (0.2) | (0.5) |  |
| (5) Median regression | -11.4 | -10.6 | -8.5 | -5.9 | 6.0 | 35,394 |
| (6) Dealers only | -11.6 | -11.2 | -9.0 | -6.0 | 6.1 | 27,701 |
|  | (0.6) | (0.7) | (0.3) | (0.3) | (0.7) |  |
| (7) Private owners only | -10.4 | -12.8 | -9.3 | -6.5 | 4.3 | 7,693 |
|  | (1.0) | (1.1) | (1.0) | (1.3) | (1.6) |  |
| (8) States with many pickups | -9.0 | -11.6 | -8.1 | -6.2 | 3.0 | 13,609 |
|  | (1.4) | (1.0) | (0.4) | (0.4) | (1.5) |  |
| (9) Other states | -11.7 | -10.9 | -9.2 | -5.4 | 6.9 | 21,785 |
|  | (0.5) | (0.8) | (0.4) | (0.4) | (0.6) |  |

*Notes:* Each row runs the main model (Table 2, column 3) again and reports the yearly % change at age 1–5. HC2 robust standard errors (in log points) in parentheses below each estimate. Row (5) estimates the median instead of the mean (no SE reported). Rows (8)–(9) split states by the share of pickups among all their Craigslist listings (above or below the median state, 17.7%). Code: `R/10_robustness_subgroups.R`.

\endgroup

**Robustness.** Table 5 runs the main model again in other samples. The pickup advantage stays between 3 and 10 log points in every row.

- **Chip shortage (row 2).** In 2021 a shortage of computer chips cut the production of new cars, and many buyers moved to young used cars. This could make young cars look like they keep their value. If we drop model years 2019–2021, which were hit most, the pickup advantage becomes *larger*, not smaller (9.5 log points). So the shortage does not create our result.
- **Condition and title (row 3).** Many sellers do not report the condition. If we keep only cars with a clean title and a reported condition of good or better (about half the sample), the result is the same.
- **Mileage window (row 4).** Using a wider definition of normal mileage (5,000–20,000 miles per year) adds 18,000 listings and gives the same slopes.
- **Outliers (row 5).** Some asking prices are very high or very low. A median regression, which is less sensitive to them, gives almost the same numbers.

**Subgroups.** We look at two subgroups where we had a reason to expect a difference.

- **Dealers vs private owners (rows 6–7).** Dealers set prices with price guides and add their own costs, while private owners may know less about the market. We expected private owners' prices to follow age less closely. The pickup advantage is a bit smaller among private owners (4.3 vs 6.1), but the difference between the two groups is not statistically significant (z = 1.0, p = 0.30). The result is not only a dealer pricing pattern.
- **States with many pickups (rows 8–9).** If pickups keep their value because people need them for work, we expected the advantage to be *larger* in states where pickups are a large part of the market (for example Texas, Montana and Oklahoma). We find the opposite: the gap is smaller there (3.0 vs 6.9, p = 0.02). But the reason is not pickups. Young pickups lose about the same in both groups (6.2% vs 5.4% per year). The difference comes from compact cars, which lose value more slowly in pickup states (9.0% vs 11.7%, with a wide SE). One explanation is that compact cars are less common there, so there is less competition between sellers. So the pickup advantage looks like a national pattern, not one that comes from local demand for trucks.

# 6. Discussion

**What we predicted and what we found.** Following the "lemons" idea (Akerlof 1970), we expected a fast drop in price in the first years (H1). In percent, we do not find it. Compact and midsize cars lose about the same 11% every year, which fits the geometric depreciation found by Hulten and Wykoff (1981). One reason the lemons effect does not show up is that our sample starts at age 1: the biggest drop, when a new car becomes a used car, happens before that. In dollars, H1 holds, but only because the same percent is taken from a higher price.

Pickups and some SUVs lose value *more slowly* when they are young. We think three things can explain this. First, pickups are used for work and towing, and they are built to last longer, so buyers still value a 5-year-old pickup almost like a new one. Second, new pickups were hard to get in 2021 because of the chip shortage, so a nearly new pickup was a close substitute for a new one. Third, as we discuss below, newer pickups may be better equipped than older ones, which makes the price gap between old and young pickups look larger than the real loss of one car.

**Answer to our question.** In percent, the cars that lose the least are young pickups (especially the Toyota Tacoma, Toyota Tundra and Ford F-150) and some SUVs (Toyota Highlander, Toyota 4Runner, Jeep Wrangler). In dollars, the cheapest choice is an older compact car, because it is cheap to buy. For compact and midsize cars, the share lost does not depend on the buying age, so there is no "best age" to buy. For pickups, buying at 1–2 years old loses the fewest dollars among pickups up to age 5.

**Limitations and threats to our conclusion.**

1. **One month of data.** We compare different cars at different ages, not one car over time. If newer model years are better or more expensive cars, the gap between a 3- and an 8-year-old car is partly a quality gap, not depreciation. This may matter most for pickups, whose new prices and equipment levels rose a lot in the 2010s. Then the true depreciation of young pickups would be even *smaller* than our estimate, but the comparison between segments could still be affected.
2. **2021 was not a normal year.** Used-car prices rose fast during our data period. Dropping model years 2019–2021 does not change our result, but the whole market in 2026 may be different, so our dollar numbers may not hold today.
3. **Asking prices, not sale prices.** Sellers may ask more than they get, and the gap could differ between dealers and private owners or between segments.
4. **Which cars are listed.** Cars that are sold on Craigslist may not represent all cars. For example, owners of good young pickups may keep them, and a young car that is sold may have hidden problems.
5. **Missing condition.** About 41% of listings do not report the condition, and sellers decide what "good" means. Our check with only good-condition cars helps, but cannot fix this fully.
6. **Total cost of ownership.** We only measure lost value. Pickups use more fuel and cost more to insure and repair, so a pickup that keeps its value can still be more expensive to own.
7. **The kink at age 5.** We chose age 5 before looking at the model, from Figure 1. The real change is probably smoother, and the flat lines after age 5 in Figure 3 come from this choice.

**How the analysis could be improved.** Data from several years, for example the same listing sites in 2019, 2021 and 2023, would let us follow the same model year over time and separate depreciation from quality differences between model years. Data on the new-car price (MSRP) of each model and trim would let us measure the loss from new and control for equipment. Sale prices from auctions would remove the gap between asking and sale prices. Finally, adding fuel, insurance and repair costs would turn our "money lost" into a full cost of ownership.

# 7. Conclusion

Most cars in our data lose about the same percent of their price every year, so an older car is cheaper to own mainly because it is cheaper to buy. Pickups are the clear exception. In their first five years they lose about 6% of their price per year, about half the rate of a compact car, and this holds for all six pickup models, in hypothesis tests and in all our robustness checks. For a buyer, this means that the "best age to buy" depends on the kind of car: for compact and midsize cars there is no best age, but for a pickup a nearly new one loses fewer dollars than a 5-year-old one.

All code that makes the tables and figures in this report is in our repository: <https://github.com/sirawee-lee/pba-project-group2eieiei>.

# References

Akerlof, G. A. (1970). The market for "lemons": Quality uncertainty and the market mechanism. *Quarterly Journal of Economics*, 84(3), 488–500.

Engers, M., Hartmann, M., & Stern, S. (2009). Annual miles drive used car prices. *Journal of Applied Econometrics*, 24(1), 1–33.

Gavazza, A., Lizzeri, A., & Roketskiy, N. (2014). A quantitative analysis of the used-car market. *American Economic Review*, 104(11), 3668–3700.

Hendel, I., & Lizzeri, A. (1999). Adverse selection in durable goods markets. *American Economic Review*, 89(5), 1097–1115.

Hulten, C. R., & Wykoff, F. C. (1981). The estimation of economic depreciation using vintage asset prices: An application of the Box-Cox power transformation. *Journal of Econometrics*, 15(3), 367–396.

Reese, A. (2021). *Used Cars Dataset* (Craigslist cars and trucks, Version 10) [Data set]. Kaggle. <https://www.kaggle.com/datasets/austinreese/craigslist-carstrucks-data/versions/10>

Storchmann, K. (2004). On the depreciation of automobiles: An international comparison. *Transportation*, 31(4), 371–408.

Wykoff, F. C. (1970). Capital depreciation in the postwar period: Automobiles. *Review of Economics and Statistics*, 52(2), 168–172.

\newpage

# Appendix

\needspace{40\baselineskip}
\begingroup\small

**Table A1: Yearly change in asking price (%) for each model, with 95% CI**

| Segment     | Model               |              Age 1–5 |             Age 6–15 | Listings |
|:------------|:--------------------|---------------------:|---------------------:|---------:|
| Compact car | Honda Civic         | -13.6 [-14.9, -12.3] | -11.3 [-11.7, -10.9] |    1,880 |
| Compact car | VW Jetta            | -12.9 [-14.4, -11.5] | -11.3 [-12.0, -10.7] |      944 |
| Compact car | Nissan Sentra       |  -10.3 [-13.7, -6.7] | -11.9 [-12.6, -11.2] |      670 |
| Compact car | Toyota Corolla      |    -7.5 [-9.8, -5.0] |  -10.1 [-10.7, -9.5] |    1,103 |
| Compact car | Hyundai Elantra     |    -7.3 [-9.8, -4.6] | -13.0 [-13.7, -12.2] |      687 |
| Midsize car | Nissan Altima       | -14.2 [-15.8, -12.5] | -12.6 [-13.1, -12.0] |    1,309 |
| Midsize car | Toyota Camry        | -13.1 [-15.4, -10.6] | -10.7 [-11.2, -10.1] |    1,506 |
| Midsize car | Honda Accord        | -12.6 [-14.3, -10.7] | -11.9 [-12.4, -11.3] |    1,789 |
| Midsize car | Hyundai Sonata      |  -10.0 [-11.6, -8.4] | -13.4 [-14.1, -12.7] |      900 |
| Midsize car | Ford Fusion         |   -9.3 [-11.5, -7.0] | -13.9 [-14.6, -13.3] |    1,172 |
| Midsize car | Chevrolet Malibu    |    -3.8 [-10.3, 3.1] | -14.0 [-14.7, -13.3] |      781 |
| SUV         | Ford Explorer       | -11.6 [-12.7, -10.4] | -14.5 [-15.1, -13.9] |      991 |
| SUV         | Ford Escape         | -11.5 [-12.6, -10.4] | -12.9 [-13.4, -12.4] |    1,430 |
| SUV         | Nissan Rogue        |  -11.4 [-13.7, -9.1] | -12.9 [-13.8, -12.0] |      787 |
| SUV         | Toyota RAV4         |  -11.1 [-12.7, -9.4] |  -10.3 [-10.8, -9.8] |      858 |
| SUV         | Subaru Forester     |  -10.8 [-12.3, -9.3] | -12.7 [-13.3, -12.2] |      753 |
| SUV         | Chevrolet Equinox   |   -9.0 [-10.8, -7.1] | -13.3 [-14.1, -12.5] |      972 |
| SUV         | Jeep Grand Cherokee |    -7.6 [-9.2, -6.0] | -15.2 [-15.8, -14.6] |    1,161 |
| SUV         | Honda CR-V          |    -7.3 [-9.3, -5.3] | -11.9 [-12.4, -11.4] |    1,003 |
| SUV         | Jeep Wrangler       |    -6.7 [-7.7, -5.7] |    -8.4 [-8.9, -8.0] |    2,070 |
| SUV         | Toyota 4Runner      |    -5.1 [-7.0, -3.1] | -10.9 [-11.5, -10.3] |      554 |
| SUV         | Toyota Highlander   |    -3.7 [-5.7, -1.7] | -13.1 [-13.6, -12.6] |      609 |
| Pickup      | GMC Sierra          |    -7.3 [-9.0, -5.7] | -11.4 [-12.0, -10.7] |    1,665 |
| Pickup      | Chevrolet Silverado |    -6.6 [-7.8, -5.4] | -11.4 [-11.8, -11.0] |    3,449 |
| Pickup      | Ram 1500            |    -6.1 [-7.1, -5.1] | -11.8 [-12.3, -11.3] |    2,061 |
| Pickup      | Ford F-150          |    -5.4 [-6.6, -4.2] | -14.1 [-14.5, -13.6] |    2,248 |
| Pickup      | Toyota Tundra       |    -5.1 [-6.8, -3.4] |  -10.3 [-10.8, -9.8] |      832 |
| Pickup      | Toyota Tacoma       |    -3.3 [-4.6, -2.0] |    -8.9 [-9.4, -8.3] |    1,210 |

*Notes:* Main model (Table 2, column 3), but each model gets its own two slopes. 95% CI from HC2 robust standard errors. Code: `R/08_model_slopes.R`.

\endgroup

**How to reproduce.** Open `pba-project-group2eieiei.Rproj` in RStudio and run the scripts in `R/` in order (see `README.md`). The cleaned data file is in the repository, so `R/01_clean_data.R`, which downloads the 1.4 GB raw file, can be skipped.
