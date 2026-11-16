devtools::load_all()
library(dplyr)

berkeley_septembers <- lapply(1990:2026, function(y) {
  Sys.sleep(0.5)  # be polite to the API
  weather_daily(start_date = paste0(y, "-09-01"),
                end_date = paste0(y, "-09-30"))
}) |>
  bind_rows()

usethis::use_data(berkeley_septembers, overwrite = TRUE)