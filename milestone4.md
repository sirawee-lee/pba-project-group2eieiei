---
title: "Milestone 4: First Analysis"
subtitle: "Which used cars lose the least money over 5 years?"
author:
  - "Group 2"
  - "Sirawee Wutinarongtrakul (李意如), Teepawin Mueanpetch (趙偉儒), Warunya Kumpunya (邱品寧)"
geometry: margin=2cm
fontsize: 11pt
CJKmainfont: "PingFang TC"
---

# Headline Result

**Table 1: Yearly change in asking price (%) by segment**

|                                         |    (1) |    (2) |            (3) |
|:----------------------------------------|-------:|-------:|---------------:|
| Compact car: all ages                   |  -11.3 |  -11.2 |                |
| Compact car: age 1–5                    |        |        |          -11.1 |
|                                         |        |        | [-12.0, -10.1] |
| Compact car: age 6–15                   |        |        |          -11.3 |
|                                         |        |        | [-11.5, -11.0] |
| Midsize car: all ages                   |  -12.0 |  -12.1 |                |
| Midsize car: age 1–5                    |        |        |          -11.1 |
|                                         |        |        | [-12.2, -10.2] |
| Midsize car: age 6–15                   |        |        |          -12.3 |
|                                         |        |        | [-12.6, -12.1] |
| SUV: all ages                           |  -12.2 |  -11.6 |                |
| SUV: age 1–5                            |        |        |           -8.7 |
|                                         |        |        |   [-9.2, -8.2] |
| SUV: age 6–15                           |        |        |          -12.2 |
|                                         |        |        | [-12.4, -12.0] |
| Pickup: all ages                        |  -10.8 |  -10.4 |                |
| **Pickup: age 1–5**                     |        |        |       **-5.9** |
|                                         |        |        |   [-6.5, -5.3] |
| Pickup: age 6–15                        |        |        |          -11.6 |
|                                         |        |        | [-11.8, -11.4] |
| **Pickup − Compact car, age 1–5 (pp)**  |        |        |        **5.2** |
|                                         |        |        |     [4.1, 6.3] |
| Miles per year, condition, seller, title|     No |    Yes |            Yes |
| Model and state fixed effects           |     No |    Yes |            Yes |
| Observations                            | 35,394 | 35,394 |         35,394 |
| R-squared                               |   0.74 |   0.84 |           0.84 |

\small
*Notes:* Outcome is log(asking price). Each number is the % change in price for one more year of car age, 100 × (exp(b) − 1). Column (3) lets the yearly change be different for age 1–5 and age 6–15. 95% confidence intervals in brackets come from 1,000 bootstrap samples (we resample listings). **One row of data is one Craigslist listing** (April–May 2021) of one of 28 popular models, age 1–15, with normal mileage (8,000–16,000 miles per year). The table uses **35,394 listings**. Code: `R/04_analysis.R`.
\normalsize

# Write-up

In column (3) we compare cars of the same model, in the same state, with the same miles per year, condition, seller type and title. One more year of age in the first five years is linked to a **5.9% lower asking price for a pickup**, but an **11.1% lower price for a compact car**. So a young pickup loses about **5.2 percentage points less of its price each year** (95% CI: 4.1 to 6.3). SUVs are in the middle (8.7% per year). After age 5 the difference almost disappears, and every segment loses about 11–12% per year. Columns (1) and (2) show why we split age in two parts: with only one slope, pickups look just a little better than other cars (10.4% vs 11.2%), because their advantage is only in the young years. Over a full ownership, buying at age 3 and selling at age 8, the model says a pickup keeps about 61% of its price (95% CI: 61–62%), a compact car 55% and a midsize car 53%. But a 3-year-old pickup costs about \$38,000, so it still loses more dollars (about \$14,700) than a compact car (about \$7,800). The controls also make sense: each extra 1,000 miles per year is linked to a 2.9% lower price, and private owners ask about 9% less than dealers.

We find this interesting because it is the opposite of the common idea in our H1, that cars lose value fastest when they are young. For compact and midsize cars, the yearly drop in percent is the same at every age. For pickups and SUVs the drop is actually *slower* when they are young. So, in percent, the “best age” to buy a pickup is a young one, and older cars are cheaper to own mostly because they are cheaper to buy. Our question is descriptive, so we do not need an assumption for a causal effect. But because we only have one month of data, we compare different cars at different ages at the same time. We assume that today's 8-year-old cars show what today's 3-year-old cars will be worth in 5 years. 2021 had a chip shortage that pushed up prices of young used cars, and this may be part of why young pickups look so strong. Next, we plan to (1) estimate the same slopes for each of the 28 models, to see which pickups and SUVs drive the result, (2) check if the result holds when we drop model years 2019–2021, which were hit most by the shortage, (3) make a dollar version of the table, and (4) add hypothesis tests in the final report.
