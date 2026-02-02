# Predictive Analytics Dashboard using R Shiny

## Overview
This project implements a modular R Shiny dashboard for predictive analytics and text-based sentiment analysis. The application extends an existing R-based analytical workflow into an interactive and deployable dashboard without altering the underlying statistical methodology.

The dashboard focuses on:
- Economic time-series forecasting
- Model comparison and diagnostics
- Forecast uncertainty analysis
- Text mining and sentiment analysis

This app is published on [ShinyApps.io](https://vishalsingh262k.shinyapps.io/advance_analytics/) for easy access.

---

## Economic Forecasting Methodology
Monthly Personal Consumption Expenditure (PCE) data is processed and converted into a time-series object. Missing values are handled using interpolation. Multiple forecasting approaches are evaluated, with ARIMA selected for final forecasting based on performance metrics.

Residual diagnostics including residual plots, distribution analysis, ACF, and PACF are provided to validate model assumptions. Forecasts include confidence intervals to capture uncertainty.

---

## Text and Sentiment Analysis Methodology
Textual review data is cleaned using a standard preprocessing pipeline including lowercasing, punctuation removal, stop-word removal, and whitespace stripping. A document-term matrix is constructed for frequency analysis and word cloud generation.

Sentiment analysis is conducted using the Bing sentiment lexicon to identify dominant positive and negative terms.

---

## Project Structure
├── app.R
├── modules/
├── data/
├── README.md
└── rsconnect/

---

## Running the Application
```r
shiny::runApp()
```

Notes
The application is designed for analytical transparency rather than visual embellishment.

All statistical logic is preserved from the original R scripts.

The modular structure improves maintainability and extensibility.
---
