
# Installing and loading packages
if (!require("pacman")) install.packages("pacman")
library(pacman)
p_load(forecast, tidyverse, dplyr, tm, wordcloud, tidytext)

# Inspecting dataset quickly
quick_check <- function(df, name = "Dataset") {
  cat("Checking:", name, "\n")
  str(df)
  cat("\nPreviewing head:\n")
  print(head(df))
  cat("\nPreviewing tail:\n")
  print(tail(df))
  cat("\nListing columns:\n")
  print(colnames(df))
  cat("\nCounting missing values:\n")
  print(colSums(is.na(df)))
}

# Calculating MAE and MAPE for forecasts
calc_accuracy_metrics <- function(actual, predicted) {
  mae_val <- mean(abs(predicted - actual))
  mape_val <- mean(abs(predicted - actual) / actual) * 100
  return(list(MAE = mae_val, MAPE = mape_val))
}

# Cleaning review text
clean_text_pipeline <- function(txt) {
  txt <- tolower(txt)
  txt <- removePunctuation(txt)
  txt <- removeNumbers(txt)
  txt <- removeWords(txt, stopwords("en"))
  txt <- stripWhitespace(txt)
  return(txt)
}


# Loading dataset1
pce_df <- read.csv("data1.csv")

# Checking dataset
quick_check(pce_df, "PCE Data (data1.csv)")

# Filling missing PCE values using interpolation
pce_df$PCE <- na.interp(pce_df$PCE)

# Confirming missing values after interpolation
cat("\nVerifying missing values after interpolation:\n")
print(colSums(is.na(pce_df)))

# Formatting date column
pce_df$observation_date <- as.Date(pce_df$observation_date, format = "%Y-%m-%d")

# Creating monthly time series object
start_year <- year(min(pce_df$observation_date))
start_month <- month(min(pce_df$observation_date))

pce_series <- ts(
  pce_df$PCE,
  start = c(start_year, start_month),
  frequency = 12
)

# Creating train/test split based on last year
end_year <- year(max(pce_df$observation_date))

train_ts <- window(pce_series, end = c(end_year - 1, 12))
test_ts <- window(pce_series, start = c(end_year, 1))

# Running Naive forecast
naive_fc <- forecast(naive(train_ts, h = length(test_ts)))
naive_scores <- calc_accuracy_metrics(test_ts, naive_fc$mean)

# Running Holt-Winters forecast (additive)
hw_model <- HoltWinters(train_ts, seasonal = "additive")
hw_fc <- forecast(hw_model, h = length(test_ts))
hw_scores <- calc_accuracy_metrics(test_ts, hw_fc$mean)

# Running ARIMA forecast
arima_model <- auto.arima(train_ts)
arima_fc <- forecast(arima_model, h = length(test_ts))
arima_scores <- calc_accuracy_metrics(test_ts, arima_fc$mean)

# Comparing model performance
performance_table <- tibble(
  Model = c("Naive", "Holt-Winters", "ARIMA"),
  MAE = c(naive_scores$MAE, hw_scores$MAE, arima_scores$MAE),
  MAPE = c(naive_scores$MAPE, hw_scores$MAPE, arima_scores$MAPE)
)

cat("\nModel Performance Summary:\n")
print(performance_table)

# Visualising forecasts together
autoplot(pce_series) +
  autolayer(naive_fc$mean, series = "Naive") +
  autolayer(hw_fc$mean, series = "Holt-Winters") +
  autolayer(arima_fc$mean, series = "ARIMA") +
  ggtitle("PCE Forecasting (Model Comparison)") +
  xlab("Year") + ylab("PCE")

# Forecasting next 12 months using ARIMA
future_12 <- forecast(arima_model, h = 12)
cat("\nForecasting next 12 months using ARIMA:\n")
print(future_12$mean)

# Loading dataset2
reviews_df <- read.csv("data2.csv")

# Fixing seed for reproducibility
set.seed(609)

# Sampling 2000 reviews
reviews_sample <- sample_n(reviews_df, 2000)

# Cleaning reviews
reviews_sample$CleanReviews <- unlist(sapply(reviews_sample$Text.1, clean_text_pipeline))

# Building a text corpus
corpus_obj <- Corpus(VectorSource(reviews_sample$CleanReviews))

# Creating document-term matrix
dtm_obj <- DocumentTermMatrix(corpus_obj)

# Converting DTM to tidy format
dtm_tidy <- tidy(dtm_obj)

# Computing word frequency
dtm_matrix <- as.matrix(dtm_obj)
word_freq <- sort(colSums(dtm_matrix), decreasing = TRUE)

# Plotting word cloud
set.seed(609)
wordcloud(
  words = names(word_freq),
  freq = word_freq,
  max.words = 100,
  random.order = FALSE,
  colors = brewer.pal(8, "Dark2")
)

# Loading Bing sentiment lexicon
bing_words <- get_sentiments("bing")

# Scoring tokens by sentiment
sentiment_counts <- dtm_tidy %>%
  inner_join(bing_words, by = c(term = "word")) %>%
  count(sentiment, term, sort = TRUE) %>%
  ungroup()

# Extracting positive and negative term sets
pos_terms <- sentiment_counts %>%
  filter(sentiment == "positive") %>%
  arrange(desc(n))

neg_terms <- sentiment_counts %>%
  filter(sentiment == "negative") %>%
  arrange(desc(n))

cat("\nImportant Positive Terms:\n")
print(pos_terms)

cat("\nImportant Negative Terms:\n")
print(neg_terms)

# Selecting top 10 for charts
pos_top10 <- head(pos_terms, 10)
neg_top10 <- head(neg_terms, 10)

# Plotting positive terms
ggplot(pos_top10, aes(x = reorder(term, n), y = n)) +
  geom_bar(stat = "i_
