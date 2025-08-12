# Load libraries
library(quantmod)
library(ggplot2)
library(dplyr)
library(rugarch)
library(tidyr)
library(zoo)

# Set date range and download ETF data
start_date <- as.Date("2015-01-01")
end_date <- Sys.Date()

getSymbols(c("XLK", "XLY", "XLI"), from = start_date, to = end_date)

# Extract Adjusted Close prices and name them
xlk_prices <- Ad(XLK)
colnames(xlk_prices) <- "XLK"

xly_prices <- Ad(XLY)
colnames(xly_prices) <- "XLY"

xli_prices <- Ad(XLI)
colnames(xli_prices) <- "XLI"

# Merge into one time series
all_prices <- merge(xlk_prices, xly_prices, xli_prices)

# Calculate daily log returns
returns <- dailyReturn(all_prices, type = "log")

# Preview the result
head(returns)

# Convert xts to data frame for ggplot
prices_df <- fortify.zoo(all_prices)
colnames(prices_df)[1] <- "Date"

# Plot ETF Prices
ggplot(prices_df, aes(x = Date)) +
  geom_line(aes(y = XLK, color = "XLK")) +
  geom_line(aes(y = XLY, color = "XLY")) +
  geom_line(aes(y = XLI, color = "XLI")) +
  labs(title = "Sector ETF Prices",
       x = "Date", y = "Price (USD)", color = "Sector") +
  theme_minimal()

# Calculate daily log returns
xlk_ret <- dailyReturn(xlk_prices, type = "log")
colnames(xlk_ret) <- "XLK"

xly_ret <- dailyReturn(xly_prices, type = "log")
colnames(xly_ret) <- "XLY"

xli_ret <- dailyReturn(xli_prices, type = "log")
colnames(xli_ret) <- "XLI"

# Merge returns
all_returns <- merge(xlk_ret, xly_ret, xli_ret)

# Convert to data frame
returns_df <- data.frame(
  Date = index(all_returns),
  XLK = as.numeric(all_returns$XLK),
  XLY = as.numeric(all_returns$XLY),
  XLI = as.numeric(all_returns$XLI)
)

# Convert from wide to long
returns_long <- pivot_longer(returns_df, cols = c("XLK", "XLY", "XLI"),
                             names_to = "Sector", values_to = "LogReturn")

# Rename so its easier to understand
returns_long$Sector <- recode(returns_long$Sector,
                              "XLK" = "XLK (Technology)",
                              "XLY" = "XLY (Consumer Discretionary)",
                              "XLI" = "XLI (Industrials)"
)

#Plot
ggplot(returns_long, aes(x = Date, y = LogReturn, color = Sector)) +
  geom_line(show.legend = FALSE) +
  facet_wrap(~ Sector, ncol = 1, scales = "free_y") +
  labs(title = "Daily Log Returns of Sector ETFs",
       x = "Date", y = "Log Return") +
  theme_minimal()

# 30-day rolling standard deviation (volatility)
returns_df$XLK_vol <- rollapply(returns_df$XLK, width = 30, FUN = sd, fill = NA, align = "right")
returns_df$XLY_vol <- rollapply(returns_df$XLY, width = 30, FUN = sd, fill = NA, align = "right")
returns_df$XLI_vol <- rollapply(returns_df$XLI, width = 30, FUN = sd, fill = NA, align = "right")

#Plot
ggplot(returns_df, aes(x = Date)) +
  geom_line(aes(y = XLK_vol, color = "XLK Technology"), na.rm = TRUE) +
  geom_line(aes(y = XLY_vol, color = "XLY Consumer Discretionary"), na.rm = TRUE) +
  geom_line(aes(y = XLI_vol, color = "XLI Insdustrials"), na.rm = TRUE) +
  labs(title = "30-Day Rolling Volatility of Sector ETFs",
       x = "Date", y = "Volatility (Std Dev)", color = "Sector") +
  theme_minimal() +
  theme(legend.position = "bottom")

colnames(returns_df) <- c(
  "Date",
  "XLK (Technology)",
  "XLY (Consumer Discretionary)",
  "XLI (Industrials)",
  "XLK (Technology) Volatility",
  "XLY (Consumer Discretionary) Volatility",
  "XLI (Industrials) Volatility"
)

event_dates <- as.Date(c(
  "2016-11-08",
  "2020-11-03",
  "2024-11-05",
  "2020-03-11",
  "2022-02-24"
))

event_labels <- c(
  "US Election 2016",
  "US Election 2020",
  "US Election 2024",
  "COVID-19 Declared",
  "Ukraine Invasion"
)

ymax <- max(
  returns_df$`XLK (Technology) Volatility`,
  returns_df$`XLY (Consumer Discretionary) Volatility`,
  returns_df$`XLI (Industrials) Volatility`,
  na.rm = TRUE
)

ggplot(returns_df, aes(x = Date)) +
  geom_line(aes(y = `XLK (Technology) Volatility`, color = "XLK (Technology)"), na.rm = TRUE) +
  geom_line(aes(y = `XLY (Consumer Discretionary) Volatility`, color = "XLY (Consumer Discretionary)"), na.rm = TRUE) +
  geom_line(aes(y = `XLI (Industrials) Volatility`, color = "XLI (Industrials)"), na.rm = TRUE) +
  labs(title = "30-Day Rolling Volatility of Sector ETFs with Political Events",
       x = "Date", y = "Volatility (Std Dev)", color = "Sector") +
  theme_minimal() +
  theme(legend.position = "bottom") +
  geom_vline(xintercept = as.numeric(event_dates), linetype = "dashed", color = "black") +
  annotate("text", x = event_dates, y = ymax * 0.73,
           label = event_labels, angle = 90, vjust = -0.3, hjust = 0, size = 3)

# Helper to get volatility column by sector name
get_vol_col <- function(sector) {
  if (sector == "XLK") return("XLK (Technology) Volatility")
  if (sector == "XLY") return("XLY (Consumer Discretionary) Volatility")
  if (sector == "XLI") return("XLI (Industrials) Volatility")
}

# Calculate means 30 days before/after for each event and sector
window <- 30
sectors <- c("XLK", "XLY", "XLI")

vol_table <- data.frame()

for (i in seq_along(event_dates)) {
  event <- event_dates[i]
  for (sector in sectors) {
    col <- get_vol_col(sector)
    # 30 days before
    pre_idx <- which(returns_df$Date >= (event - window) & returns_df$Date < event)
    pre_vol <- mean(returns_df[pre_idx, col], na.rm = TRUE)
    # 30 days after
    post_idx <- which(returns_df$Date > event & returns_df$Date <= (event + window))
    post_vol <- mean(returns_df[post_idx, col], na.rm = TRUE)
    vol_table <- rbind(vol_table, data.frame(
      Event = event_labels[i],
      Sector = sector,
      PreVol = pre_vol,
      PostVol = post_vol
    ))
  }
}

print(vol_table)

vol_table_long <- pivot_longer(vol_table, cols = c("PreVol", "PostVol"),
                               names_to = "Period", values_to = "Volatility")

ggplot(vol_table_long, aes(x = Sector, y = Volatility, fill = Period)) +
  geom_bar(stat = "identity", position = "dodge") +
  facet_wrap(~ Event, ncol = 2) +
  labs(title = "30-Day Avg Volatility Before and After Events by Sector",
       y = "Volatility (Std Dev)", x = "Sector") +
  theme_minimal()

# This works because vol_table_long has 'Period' and 'Volatility' columns
summary_table <- vol_table_long %>%
  filter(Period == "PostVol") %>%
  group_by(Event) %>%
  summarize(
    Most_Volatile_Sector = Sector[which.max(Volatility)],
    Max_Volatility = max(Volatility, na.rm = TRUE),
    Least_Volatile_Sector = Sector[which.min(Volatility)],
    Min_Volatility = min(Volatility, na.rm = TRUE)
  )

print(summary_table)

#rename good columns
vol_table_long$SectorShort <- recode(vol_table_long$Sector,
                                     "XLK (Technology)" = "XLK",
                                     "XLY (Consumer Discretionary)" = "XLY",
                                     "XLI (Industrials)" = "XLI",
                                     "XLK" = "XLK",
                                     "XLY" = "XLY",
                                     "XLI" = "XLI"
)

#plot
ggplot(
  filter(vol_table_long, Period == "PostVol"),
  aes(x = SectorShort, y = Volatility, fill = SectorShort)
) +
  geom_bar(stat = "identity") +
  facet_wrap(~ Event, ncol = 2) +
  labs(
    title = "Post-Event Volatility by Sector for Each Event",
    x = "Sector",
    y = "Post-Event Volatility (Std Dev)",
    fill = "Sector"
  ) +
  scale_fill_manual(
    values = c(
      "XLK" = "blue",
      "XLY" = "red",
      "XLI" = "green"
    ),
    labels = c(
      "XLK" = "XLK (Technology)",
      "XLY" = "XLY (Consumer Discretionary)",
      "XLI" = "XLI (Industrials)"
    )
  ) +
  theme_minimal()

