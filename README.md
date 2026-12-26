# weatherapi
Beckham Beauchemin

*Developed for UC Berkeley STAT 133 (Fall 2026).*

## Overview

weatherapi is an R package that pulls historical weather data from
Open-Meteo, a free weather API. I built it to answer one question: Are
Berkeley’s Septembers getting hotter?

The package has two functions. `weather_daily()` returns daily high,
low, and mean temperatures for any location and date range.
`weather_monthly()` takes that output and averages it by year for one
month. The package also includes `berkeley_septembers`, a data set of
daily September temperatures from 1990 to 2026.

**What I found:** The average September temperature did not show a clear
increase over the years I studied. But when I looked at particularly hot
days, more of them appeared in the later years of the dataset. I explain
both results below.

## Installation

``` r
# install.packages("remotes")
remotes::install_github("beckhambeauchemin/berkeley-weather-trends")
```

## Usage

- `weather_daily()` needs a start date and an end date. The location
  defaults to Berkeley. Here is the first week of September 2020.

``` r
weather_daily(start_date = "2020-09-01", end_date = "2020-09-07")
```

            date tmax tmin tmean
    1 2020-09-01 19.6 12.8  15.2
    2 2020-09-02 20.7 13.9  16.5
    3 2020-09-03 23.0 12.9  16.4
    4 2020-09-04 26.3 12.4  17.4
    5 2020-09-05 35.3 13.5  23.8
    6 2020-09-06 40.5 19.1  29.8
    7 2020-09-07 37.2 16.6  26.3

Notice the jump on September 5th. That is the start of a heat wave.

- `weather_monthly()` summarizes the daily data by year. You choose the
  month and which temperature to average.

``` r
d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
weather_monthly(d, month = 9, column = "tmax")
```

    # A tibble: 1 × 3
       year avg_temp n_days
      <dbl>    <dbl>  <int>
    1  2020     27.1     30

- `berkeley_septembers` shows daily September temperatures from 1990 to
  2026.

``` r
head(berkeley_septembers)
```

            date tmax tmin tmean
    1 1990-09-01 26.3 13.8  18.9
    2 1990-09-02 27.2 13.3  18.9
    3 1990-09-03 25.4 13.6  18.5
    4 1990-09-04 24.8 13.8  18.2
    5 1990-09-05 27.4 14.5  19.0
    6 1990-09-06 25.6 12.7  18.0

## Analysis

**Question:** How much warmer are Berkeley’s Septembers now than in the
1990s?

I started with the average. Each point below is one year’s mean
September temperature. The blue line is the linear trend. We can see
that the line has a slight decrease over time, but stays within the
18-19°C range. To test how much we can trust this result, I fit a
regression. The data shows that the 1990s averaged 18.3°C and the years
2017 to 2026 averaged 18.1°C. The trend is -0.006°C per year (p = 0.68).
Zero is inside the 95% interval, which is about -0.38 to +0.25°C per
decade.

``` r
yearly <- weather_monthly(berkeley_septembers, month = 9, column = "tmean")

ggplot(yearly, aes(x = year, y = avg_temp)) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  labs(x = "Year", y = "Mean September temperature (°C)")
```

    `geom_smooth()` using formula = 'y ~ x'

``` r
yearly |>
  mutate(period = case_when(
    year <= 1999 ~ "1990s",
    year >= 2017 ~ "2017-2026",
    TRUE ~ "middle"
  )) |>
  filter(period != "middle") |>
  group_by(period) |>
  summarize(mean_temp = mean(avg_temp))
```

    # A tibble: 2 × 2
      period    mean_temp
      <chr>         <dbl>
    1 1990s          18.3
    2 2017-2026      18.1

``` r
fit <- lm(avg_temp ~ year, data = yearly)
summary(fit)$coefficients
```

                    Estimate  Std. Error    t value  Pr(>|t|)
    (Intercept) 31.031398767 31.15654612  0.9959833 0.3260946
    year        -0.006358464  0.01551599 -0.4098007 0.6844496

``` r
confint(fit)
```

                      2.5 %      97.5 %
    (Intercept) -32.2197525 94.28255007
    year         -0.0378576  0.02514067

<div id="fig-trend">

![](man/figures/README-fig-trend-1.png)

Figure 1: Mean September temperature in Berkeley by year, 1990-2026,
with a nearly flat linear trend.

</div>

But this doesn’t tell the whole story. This shows a trend in the average
temperature, but it is also valuable to track the high temperatures of
heat waves. To evaluate the heat waves, I counted the days each year
with a high of at least 35°C (95°F). From the graph you can tell that
there are more very hot days in more recent times (1990-2007 had 8 days
at or above 35°C while 2008-2026 had 19 in comparison). The last line
shows that there have been 4 days over 40°C and they have all been in
the last decade.

``` r
hot <- berkeley_septembers |>
  mutate(year = lubridate::year(date)) |>
  group_by(year) |>
  summarize(hot_days = sum(tmax >= 35), max_tmax = max(tmax))

ggplot(hot, aes(x = year, y = hot_days)) +
  geom_col() +
  labs(x = "Year", y = "Days with max temperature at or above 35°C")

berkeley_septembers |> filter(tmax >= 40)
```

            date tmax tmin tmean
    1 2017-09-01 41.2 20.0  30.7
    2 2017-09-02 42.6 22.1  31.3
    3 2020-09-06 40.5 19.1  29.8
    4 2022-09-06 43.2 17.5  26.3

<div id="fig-hot-days">

![](man/figures/README-fig-hot-days-1.png)

Figure 2: Number of September days per year with a maximum temperature
of at least 35°C in Berkeley, 1990-2026.

</div>

One limitation of this analysis is that the temperatures come from
historical weather data for one location in Berkeley, so they may not
represent temperatures across the whole city. The analysis also only
looks at September, meaning trends during other months could be
different.

I also used Open-Meteo’s default historical data rather than selecting
the same weather model for every year. This matters because the model
supplying the data can change over time, which makes long-term climate
comparisons less certain. I kept the original data for this project, so
I would treat these findings as an exploration of the dataset, not a
definitive conclusion about climate change. I also did not run a
statistical test on the number of very hot days; those counts describe
what I found in the data.

## Testing

The tests check what each function promises, not exact temperatures. A
temperature can be revised later, but the shape of the output should
stay the same.

**Typical inputs**

For `weather_daily()`, I tested that:

- the output has the correct column names and types
- a 30-day range returns 30 rows, the dates are within the requested
  range, and `tmin` never exceeds `tmax`

For `weather_monthly()`, I tested that:

- the output has the documented columns and one row per year
- the average temperature falls between the daily minimum and maximum

**Edge cases**

- `weather_daily()` works with a one-day range and a range ending
  yesterday
- `weather_monthly()` returns zero rows when the requested month has no
  data

**Errors**

- `weather_daily()` gives a clear error for a non-numeric latitude,
  multiple latitudes, and a reversed date range
- `weather_monthly()` gives an error when an unknown temperature column
  is requested

**The bug.** While trying inputs I had not planned for, I ran
`weather_daily()` with the end date before the start date. It failed
with only `HTTP 400 Bad Request`. That message tells the user nothing. I
added a check to `weather_daily()` that stops with “`start_date` must
not be after `end_date`” and the test passed.

That led to a second fix. The API explains its own errors in the
response, but httr2 was hiding the explanation. I added `req_error()` so
a bad latitude, a date out of range, or a badly formatted date now shows
the API’s reason.

``` r
devtools::test()
devtools::check()
```

    ℹ Testing weatherapi
    ✔ | F W  S  OK | Context
    ✔ |         13 | daily [1.5s]                                                                                                          
    ✔ |          7 | monthly                                                                                                               

    ══ Results ════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════════
    Duration: 2.4 s

    [ FAIL 0 | WARN 0 | SKIP 0 | PASS 20 ]

    ── R CMD check results ────────────────────────────────────────────────────────────────────────────────────────── weatherapi 0.1.0 ────
    Duration: 14.1s

    0 errors ✔ | 0 warnings ✔ | 0 notes ✔

## Data source and project context

The historical temperature data come from [Open-Meteo’s Historical
Weather API](https://open-meteo.com/en/docs/historical-weather-api). The
analysis uses the saved dataset in `data/berkeley_septembers.rda`, so
the figures do not depend on a live API request. The original
data-generation script is in `data-raw/berkeley_septembers.R`. For data
reuse, credit Open-Meteo under its [CC BY 4.0 attribution
terms](https://open-meteo.com/en/terms).

I completed this project for STAT 133: Concepts in Computing with Data
at UC Berkeley in Fall 2026. I kept the original functions, analysis,
and testing results here to show the work I submitted.
