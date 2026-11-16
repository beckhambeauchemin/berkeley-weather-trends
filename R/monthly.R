#' Average temperature by year for one month
#'
#' @param data Output of [weather_daily()].
#' @param month Single whole number 1-12. Default 9 (September).
#' @param column Which temperature to average: "tmean", "tmax", or "tmin".
#' @returns A data frame with one row per year: `year`, `avg_temp`, `n_days`.
#' @examples
#' d <- weather_daily(start_date = "2020-09-01", end_date = "2020-09-30")
#' weather_monthly(d, month = 9, column = "tmax")
#' @importFrom rlang .data
#' @export
weather_monthly <- function(data, month = 9, column = "tmean") {
  data |>
    dplyr::filter(lubridate::month(.data$date) == month) |>
    dplyr::group_by(year = lubridate::year(.data$date)) |>
    dplyr::summarize(
      avg_temp = mean(.data[[column]], na.rm = TRUE),
      n_days = dplyr::n(),
      .groups = "drop"
    )
}