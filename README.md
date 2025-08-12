# Sector ETF Volatility and Political Events Analysis

This project analyzes the historical price trends, returns, and volatility of three U.S. sector ETFs:  
- XLK — Technology Select Sector SPDR Fund  
- XLY — Consumer Discretionary Select Sector SPDR Fund  
- XLI — Industrial Select Sector SPDR Fund  

The analysis focuses on how these sectors behaved around major political and global events, using rolling volatility and event study techniques in R.

## Key Steps:
- Downloaded daily adjusted close prices of XLK, XLY, and XLI from Yahoo Finance.
- Calculated daily log returns for each ETF to measure price changes.
- Plotted long-term price trends for visual comparison between sectors.
- Computed 30-day rolling volatility to track changes in risk over time.
- Added markers for significant events such as U.S. elections, the COVID-19 declaration, and the Ukraine invasion.
- Compared average volatility 30 days before and after each event to measure impact.
- Summarized results in tables showing the most and least volatile sectors for each event.
- Created multiple plots to visualize sector performance and volatility patterns.

## Findings Summary:
- **Volatility Spikes**: All three sectors experienced noticeable volatility increases after major global events, with the COVID-19 declaration causing the largest spikes.
- **Most Affected Sector**: Technology (XLK) consistently had the highest post-event volatility, especially during the COVID-19 pandemic and Ukraine invasion.
- **Least Affected Sector**: Consumer Discretionary (XLY) generally showed smaller changes in volatility compared to Technology.
- **Global vs. Political Events**: Global crises (COVID-19, Ukraine invasion) had a larger volatility impact than U.S. political elections.
- **Sector Sensitivity**: While all sectors reacted to events, Technology demonstrated the greatest sensitivity to global shocks.

## Repository Contents:
- `sector-volatility.R` — Raw R script with the full analysis code.  
- `sector-volatility.Rmd` — R Markdown file combining code, explanations, and plots.  
- `sector-volatility.html` — Full rendered report with explanations, tables, and visuals.  
- `README.md` — Project documentation.

## How to View the Results:
To see the full report with all plots, tables, and explanations:
1. Download or clone the repository.
2. Open the `sector-volatility.html` file in your web browser.

## To Run the Code Yourself:
1. Open the `.Rmd` file in RStudio.
2. Click **Knit** to generate the report.

## Skills Demonstrated:
This project demonstrates skills in financial data analysis, event study methodology, and volatility measurement, including:
- Time series return calculation and transformation.
- Rolling volatility computation.
- Visualization of sector performance and risk.
- Statistical comparison of pre- and post-event market conditions.
