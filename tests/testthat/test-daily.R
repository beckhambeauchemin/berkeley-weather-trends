test_that("weather_daily returns the documented columns and types", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  expect_named(d, c("date", "tmax", "tmin", "tmean"))
  expect_s3_class(d$date, "Date")
  expect_type(d$tmax, "double")
})

test_that("weather_daily output follows its rules", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
  expect_equal(nrow(d), 30)
  expect_true(all(d$date >= as.Date("2020-09-01") & d$date <= as.Date("2020-09-30")))
  expect_true(all(d$tmin <= d$tmax))
})

test_that("a one-day range returns one row", {
  d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-01")
  expect_equal(nrow(d), 1)
})

test_that("non-numeric latitude gives a clear error", {
  expect_error(
    weather_daily(latitude = "north", start_date = "2020-09-01", end_date = "2020-09-02"),
    "single number"
  )
})

test_that("a recent date range returns one row per day, with NAs only allowed in temperatures", {
  d <- weather_daily(start_date = (Sys.Date() - 10), end_date = (Sys.Date() - 1))
  expect_equal(nrow(d), 10)
  expect_false(anyNA(d$date))
  expect_true(all(d$tmin <= d$tmax, na.rm = TRUE))
})



test_that("a reversed date range gives a clear error", {
  expect_error(
    weather_daily(start_date = "2020-09-30", end_date = "2020-09-01"),
    "must not be after"
  )
})

test_that("more than one latitude gives a clear error", {
  expect_error(
    weather_daily(latitude = c(37, 38), start_date = "2020-09-01", end_date = "2020-09-02"),
    "single number"
  )
})