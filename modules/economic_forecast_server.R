# Defining server module for economic forecasting
economicForecastServer <- function(id) {
  moduleServer(id, function(input, output, session) {

    # Loading PCE dataset
    pce_df <- read.csv("data/data1.csv")

    # Interpolating missing values
    pce_df$PCE <- forecast::na.interp(pce_df$PCE)

    # Formatting date column
    pce_df$observation_date <- as.Date(pce_df$observation_date)

    # Creating time series object
    pce_ts <- ts(
      pce_df$PCE,
      start = c(lubridate::year(min(pce_df$observation_date)),
                lubridate::month(min(pce_df$observation_date))),
      frequency = 12
    )

    # Creating train-test split
    end_year <- lubridate::year(max(pce_df$observation_date))
    train_ts <- window(pce_ts, end = c(end_year - 1, 12))
    test_ts <- window(pce_ts, start = c(end_year, 1))

    # Running ARIMA model
    arima_model <- forecast::auto.arima(train_ts)
    arima_fc <- forecast::forecast(arima_model, h = length(test_ts))

    # Computing residuals
    residuals_ts <- residuals(arima_model)

    # Rendering model diagnostics
    output$residual_diagnostics <- renderPlot({

      par(mfrow = c(2, 2))

      plot(residuals_ts, main = "Residuals Over Time")
      hist(residuals_ts, main = "Residual Distribution")
      acf(residuals_ts, main = "ACF of Residuals")
      pacf(residuals_ts, main = "PACF of Residuals")

      par(mfrow = c(1, 1))
    })

    # Rendering future forecast with confidence intervals
    output$future_forecast <- renderTable({

      future_fc <- forecast::forecast(
        arima_model,
        h = input$forecast_horizon,
        level = c(80, 95)
      )

      data.frame(
        Period = time(future_fc$mean),
        Forecast = as.numeric(future_fc$mean),
        Lower_80 = future_fc$lower[, 1],
        Upper_80 = future_fc$upper[, 1],
        Lower_95 = future_fc$lower[, 2],
        Upper_95 = future_fc$upper[, 2]
      )
    })

    # Rendering forecast plot
    output$forecast_plot <- renderPlot({
      autoplot(forecast::forecast(arima_model,
                                  h = input$forecast_horizon))
    })
  })
}
