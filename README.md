# 🎬 IMDB Movie Success Analysis

## 📄 Executive Summary
This project performs a comprehensive Exploratory Data Analysis (EDA) on the IMDB Movie Dataset. The objective is to identify the statistical correlations between production budgets, genre selection, and box office success (ROI). By analyzing over 5,000 films, we determine which factors—such as critic reviews, duration, and budget—most strongly predict a movie's financial and critical performance.

## 👥 Research Team
This analysis was conducted by a collaborative team of engineers:
* **Md. Fardin Tayeebi Sami** – *Researcher / Developer*
* **Upanta Chowdhury** – *Researcher / Developer*
* **Tawhid Hasan** – *Researcher / Developer*
* **Safkat Kalam** – *Researcher / Developer*

## 📂 Repository Contents
| File | Description |
| :--- | :--- |
| `movie_success_factors_analysis.R` | The R script containing data cleaning, pre-processing, and visualization logic. |
| `movie_metadata.csv` | The raw dataset containing metadata for over 5,000 movies. |
| `IMDB_Success_Factor_Analysis.pdf` | The full documentation of our methodology, statistical findings, and conclusions. |

## 📊 Key Insights
Based on our analysis of the dataset:
* **Genre Economics:** While *Action* movies receive the highest budgets, *Drama* and *Comedy* are the most frequently produced genres due to lower financial risk.
* **The "Budget Trap":** A high production budget has a positive correlation with Gross Revenue ($r > 0$) but does **not** guarantee a high Return on Investment (ROI).
* **Audience Power:** There is a significant correlation between user engagement (number of votes) and the final IMDB score.

## 🛠️ Technical Stack
* **Language:** R (v4.0+)
* **Libraries:**
  * `dplyr` (Data Manipulation)
  * `ggplot2` (Advanced Visualization)
  * `reshape2` (Correlation Matrices)

## 🎓 Acknowledgments
Special thanks to our Project Supervisor, **Dr. Ashraf Uddin** (Department of Computer Science, AIUB), for his guidance and mentorship during the research phase of this project.
