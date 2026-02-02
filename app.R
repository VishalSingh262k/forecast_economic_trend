# Loading required packages
library(shiny)
library(pacman)
p_load(forecast, tidyverse, tm, wordcloud, tidytext, lubridate)

# Sourcing utility functions
source("utils.R")

# Sourcing modules
source("modules/economic_forecast_ui.R")
source("modules/economic_forecast_server.R")
source("modules/text_sentiment_ui.R")
source("modules/text_sentiment_server.R")

# Defining UI
ui <- fluidPage(
  titlePanel("Analytics Dashboard"),

  tabsetPanel(
    tabPanel("Economic Forecasting",
             economicForecastUI("econ")),

    tabPanel("Text and Sentiment Analysis",
             textSentimentUI("text"))
  )
)

# Defining server
server <- function(input, output, session) {
  economicForecastServer("econ")
  textSentimentServer("text")
}

# Running application
shinyApp(ui = ui, server = server)
