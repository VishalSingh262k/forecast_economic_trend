# Defining server module for text and sentiment analysis
textSentimentServer <- function(id) {
  moduleServer(id, function(input, output, session) {

    # Rendering word cloud
    output$wordcloud_plot <- renderPlot({

      reviews_df <- read.csv("data/data2.csv")

      set.seed(609)
      reviews_sample <- dplyr::sample_n(reviews_df, input$sample_size)

      reviews_sample$CleanReviews <- sapply(
        reviews_sample$Text.1,
        clean_text_pipeline
      )

      corpus <- Corpus(VectorSource(reviews_sample$CleanReviews))
      dtm <- DocumentTermMatrix(corpus)

      freq <- sort(colSums(as.matrix(dtm)), decreasing = TRUE)

      wordcloud(
        names(freq),
        freq,
        max.words = 100,
        random.order = FALSE
      )
    })

    # Rendering sentiment comparison
    output$sentiment_plot <- renderPlot({

      reviews_df <- read.csv("data/data2.csv")
      reviews_sample <- dplyr::sample_n(reviews_df, input$sample_size)

      tidy_reviews <- reviews_sample %>%
        unnest_tokens(word, Text.1)

      bing_words <- get_sentiments("bing")

      sentiment_counts <- tidy_reviews %>%
        inner_join(bing_words, by = "word") %>%
        count(sentiment, word, sort = TRUE) %>%
        group_by(sentiment) %>%
        slice_max(n, n = 10)

      ggplot(sentiment_counts,
             aes(reorder(word, n), n, fill = sentiment)) +
        geom_col(show.legend = FALSE) +
        coord_flip() +
        facet_wrap(~ sentiment, scales = "free")
    })
  })
}
