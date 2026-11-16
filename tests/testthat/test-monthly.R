test_that("weather_monthly returns the documented columns and one row per year", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  m <- weather_monthly(d, month = 9, column = "tmax")
  expect_named(m, c("year", "avg_temp", "n_days"))
  expect_equal(nrow(m), 1)
  expect_equal(m$year, 2020)
  expect_equal(m$n_days, 30)
})

test_that("average temperature lies between the daily min and max", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  m <- weather_monthly(d, month = 9, column = "tmean")
  expect_true(m$avg_temp >= min(d$tmin) && m$avg_temp <= max(d$tmax))
})

test_that("a month with no data returns zero rows", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  m <- weather_monthly(d, month = 1)
  expect_equal(nrow(m), 0)
})

test_that("an unknown column gives an error", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  expect_error(weather_monthly(d, month = 9, column = "humidity"))
})