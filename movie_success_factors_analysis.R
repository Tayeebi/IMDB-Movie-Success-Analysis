library(dplyr)
library(ggplot2)
library(reshape2)

url <- "https://drive.google.com/uc?export=download&id=1hsLJzytAw-AlLioJckwFUPGzy13xkZGh"
tmp <- tempfile(fileext = ".csv")
download.file(url, tmp, mode = "wb")
df <- read.csv(tmp, stringsAsFactors = FALSE)

cat("Row:", nrow(df), "\nColumn:", ncol(df))
head(df, 2)
str(df)
names(df)

df <- dplyr::distinct(df)

na_blank_per_col <- sapply(df, function(x) sum(is.na(x) | x == "" | x == " "))
na_blank_per_col

char_cols <- names(df)[sapply(df, is.character)]
df[char_cols] <- lapply(df[char_cols], trimws)
df[char_cols] <- lapply(df[char_cols], function(x) ifelse(x %in% c("", " ", "?"), NA, x))

na_per_col <- sapply(df, function(x) sum(is.na(x)))
na_per_col

num_cols <- names(df)[sapply(df, is.numeric)]
for (nm in num_cols) {
  df[[nm]] <- suppressWarnings(as.numeric(df[[nm]]))
}

num_cols <- names(df)[sapply(df, is.numeric)]
for (nm in num_cols) {
  med <- median(df[[nm]], na.rm = TRUE)
  if (!is.na(med)) {
    df[[nm]][is.na(df[[nm]])] <- med
  }
}
cat("NAs in numeric columns replaced with column median.\n")

if ("genres" %in% names(df)) {
  df$main_genre <- sub("\\|.*$", "", df$genres)
}

if (all(c("budget","gross") %in% names(df))) {
  df$profit <- ifelse(!is.na(df$gross) & !is.na(df$budget), df$gross - df$budget, NA)
}
if (all(c("profit","budget") %in% names(df))) {
  df$ROI <- ifelse(!is.na(df$budget) & df$budget > 0, df$profit / df$budget, NA)
}

if ("title_year" %in% names(df)) {
  current_year <- as.numeric(format(Sys.Date(), "%Y"))
  df$movie_age <- ifelse(!is.na(df$title_year), current_year - df$title_year, NA)
}

if ("duration" %in% names(df)) {
  df$is_long_movie <- ifelse(!is.na(df$duration) & df$duration > 120, TRUE, FALSE)
}

if (all(c("imdb_score","aspect_ratio") %in% names(df))) {
  df$rating_per_aspect <- ifelse(!is.na(df$imdb_score) &
                                   !is.na(df$aspect_ratio) &
                                   df$aspect_ratio > 0,
                                 df$imdb_score / df$aspect_ratio, NA)
}

if (all(c("num_user_for_reviews","num_critic_for_reviews") %in% names(df))) {
  df$user_critic_review_ratio <- ifelse(!is.na(df$num_user_for_reviews) &
                                          !is.na(df$num_critic_for_reviews) &
                                          df$num_critic_for_reviews > 0,
                                        df$num_user_for_reviews / df$num_critic_for_reviews,
                                        NA)
}

num_cols <- names(df)[sapply(df, is.numeric)]
summary(df[num_cols])

if ("main_genre" %in% names(df)) {
  df %>%
    group_by(main_genre) %>%
    summarise(
      n = n(),
      mean_score    = mean(imdb_score, na.rm = TRUE),
      mean_duration = mean(duration,   na.rm = TRUE),
      mean_budget   = mean(budget,     na.rm = TRUE),
      mean_gross    = mean(gross,      na.rm = TRUE)
    ) %>%
    arrange(desc(n)) %>%
    head(10)
}

p1 <- ggplot(df, aes(x = imdb_score)) +
  geom_histogram(binwidth = 0.5, fill = "steelblue", color = "black") +
  labs(title = "Distribution of IMDB Scores",
       x = "IMDB Score (1 = Worst, 10 = Best)",
       y = "Number of Movies")

print(p1)

p2 <- ggplot(df, aes(x = duration)) +
  geom_density(fill = "orange", alpha = 0.6) +
  labs(title = "Density of Movie Duration",
       x = "Duration (Minutes)",
       y = "Density")

print(p2)

top_genres <- df %>%
  count(main_genre, sort = TRUE) %>%
  head(10) %>%
  pull(main_genre)

p3 <- ggplot(df %>% dplyr::filter(main_genre %in% top_genres),
             aes(x = reorder(main_genre, main_genre, function(x) -length(x)))) +
  geom_bar(fill = "seagreen", color = "black") +
  coord_flip() +
  labs(title = "Top 10 Genres by Movie Count",
       x = "Main Genre",
       y = "Number of Movies")

print(p3)

p4 <- ggplot(df, aes(x = budget, y = gross)) +
  geom_point(color = "dodgerblue", alpha = 0.5) +
  labs(title = "Budget vs Gross Revenue",
       x = "Budget (US Dollars)",
       y = "Gross Revenue (US Dollars)")

print(p4)

p5 <- ggplot(df, aes(x = ROI, y = imdb_score, size = num_voted_users)) +
  geom_point(color = "purple", alpha = 0.5) +
  labs(title = "ROI vs IMDB Score (Bubble Size = Votes)",
       x = "Return on Investment (ROI = Profit / Budget)",
       y = "IMDB Score",
       size = "Number of Voted Users")

print(p5)

p6 <- ggplot(df %>% dplyr::filter(main_genre %in% top_genres),
             aes(x = reorder(main_genre, imdb_score, FUN = median, na.rm = TRUE), y = imdb_score)) +
  geom_boxplot(fill = "lightblue") +
  coord_flip() +
  labs(title = "IMDB Score by Main Genre (Top 10)",
       x = "Main Genre",
       y = "IMDB Score")

print(p6)

num_df  <- df[sapply(df, is.numeric)]
cor_mat <- round(cor(num_df, use = "pairwise.complete.obs"), 2)
cor_melt <- melt(cor_mat)

p7 <- ggplot(cor_melt, aes(Var1, Var2, fill = value)) +
  geom_tile(color = "white") +
  scale_fill_gradient2(low = "darkred", high = "darkgreen", mid = "white",
                       midpoint = 0, limit = c(-1, 1), name = "Correlation") +
  labs(title = "Correlation Heatmap of Numeric Variables", x = "", y = "") +
  theme(axis.text.x = element_text(angle = 45, vjust = 1, hjust = 1))

print(p7)

cat("Final rows:", nrow(df), "  Final cols:", ncol(df), "\n")
sapply(df, function(x) sum(is.na(x)))
