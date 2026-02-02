# Defining UI module for economic forecasting
economicForecastUI <- function(id) {
  ns <- NS(id)

  sidebarLayout(
    sidebarPanel(

      # Creating slider for forecast horizon
      sliderInput(
        ns("forecast_horizon"),
        "Forecast Horizon (Months)",
        min = 6,
        max = 24,
        value = 12
      )
    ),

    mainPanel(
      tableOutput(ns("model_performance")),
      plotOutput(ns("forecast_plot")),
      plotOutput(ns("residual_diagnostics")),
      tableOutput(ns("future_forecast"))
    )
  )
}
