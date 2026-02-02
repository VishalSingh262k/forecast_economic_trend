
# Defining helper function for calculating accuracy

calc_accuracy_metrics <- function(actual, predicted) {
  mae_val <- mean(abs(predicted - actual))
  mape_val <- mean(abs(predicted - actual) / actual) * 100
  return(list(MAE = mae_val, MAPE = mape_val))
}


# Defining text cleaning pipeline

clean_text_pipeline <- function(txt) {
  txt <- tolower(txt)
  txt <- removePunctuation(txt)
  txt <- removeNumbers(txt)
  txt <- removeWords(txt, stopwords("en"))
  txt <- stripWhitespace(txt)
  return(txt)
}
