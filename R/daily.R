#' Daily temperatures from Open-Meteo's historical API
#'
#' @param latitude,longitude Single numbers: location in degrees.
#'   Defaults to Berkeley, CA.
#' @param start_date,end_date Dates as "YYYY-MM-DD" strings.
#' @returns A data frame with one row per day: `date` (Date) and
#'   `tmax`, `tmin`, `tmean` (numeric, degrees Celsius).
#' @examples
#' weather_daily(start_date = "2020-09-01", end_date = "2020-09-07")
#' @export
weather_daily <- function(latitude = 37.87, longitude = -122.27,
                          start_date, end_date) {
  if (!is.numeric(latitude) || length(latitude) != 1 ||
      !is.numeric(longitude) || length(longitude) != 1) {
    stop("`latitude` and `longitude` must each be a single number.", call. = FALSE)
  }
  
  if (as.Date(start_date) > as.Date(end_date)) {
  stop("`start_date` must not be after `end_date`.", call. = FALSE)
  }

  body <- httr2::request("https://archive-api.open-meteo.com/v1/archive") |>
    httr2::req_url_query(
      latitude = latitude, longitude = longitude,
      start_date = start_date, end_date = end_date,
      daily = c("temperature_2m_max", "temperature_2m_min", "temperature_2m_mean"),
      .multi = "comma",
      timezone = "auto"
    ) |>
    httr2::req_error(body = function(resp) httr2::resp_body_json(resp)$reason) |>
    httr2::req_perform() |>
    httr2::resp_body_json(simplifyVector = TRUE)

  d <- body$daily
  data.frame(
    date  = as.Date(d$time),
    tmax  = as.numeric(d$temperature_2m_max),
    tmin  = as.numeric(d$temperature_2m_min),
    tmean = as.numeric(d$temperature_2m_mean)
  )
}