# Defining UI module for text and sentiment analysis
textSentimentUI <- function(id) {
  ns <- NS(id)

  sidebarLayout(
    sidebarPanel(

      # Creating slider for review sample size
      sliderInput(
        ns("sample_size"),
        "Number of Reviews",
        min = 500,
        max = 2000,
        value = 1000,
        step = 500
      )
    ),

    mainPanel(
      plotOutput(ns("wordcloud_plot")),
      plotOutput(ns("sentiment_plot"))
    )
  )
}
