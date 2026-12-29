USE world_layoffs;

-- Date range of the dataset
SELECT MIN(`date`) AS start_date, MAX(`date`) AS end_date
FROM layoffs_staging2;

-- Largest single layoff event and total layoffs recorded
SELECT 
    MAX(total_laid_off) AS max_single_layoff,
    SUM(total_laid_off) AS total_global_layoffs
FROM layoffs_staging2;

SELECT company, location, industry, total_laid_off, funds_raised_millions, `date`
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC
LIMIT 10;

-- Top 10 companies by total layoffs
SELECT company, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY total_laid_off DESC
LIMIT 10;

-- Top 10 industries hit hardest
SELECT industry, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY total_laid_off DESC
LIMIT 10;

-- Top 10 countries by total layoffs (Check where India ranks!)
SELECT country, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY country
ORDER BY total_laid_off DESC
LIMIT 10;

-- Layoffs by company funding stage
SELECT stage, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY stage
ORDER BY total_laid_off DESC;

-- Layoffs by year
SELECT YEAR(`date`) AS layoff_year, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
WHERE `date` IS NOT NULL
GROUP BY YEAR(`date`)
ORDER BY layoff_year ASC;

-- Monthly layoffs with cumulative rolling total
WITH monthly_totals AS (
    SELECT DATE_FORMAT(`date`, '%Y-%m') AS `month`,
           SUM(total_laid_off) AS monthly_laid_off
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY `month`
)
SELECT `month`,
       monthly_laid_off,
       SUM(monthly_laid_off) OVER (ORDER BY `month` ASC) AS rolling_total
FROM monthly_totals
ORDER BY `month` ASC;

WITH company_year AS (
    SELECT company,
           YEAR(`date`) AS layoff_year,
           SUM(total_laid_off) AS total_laid_off
    FROM layoffs_staging2
    WHERE `date` IS NOT NULL
    GROUP BY company, YEAR(`date`)
),
company_year_rank AS (
    SELECT *,
           DENSE_RANK() OVER (
               PARTITION BY layoff_year 
               ORDER BY total_laid_off DESC
           ) AS ranking
    FROM company_year
)
SELECT layoff_year, ranking, company, total_laid_off
FROM company_year_rank
WHERE ranking <= 5
ORDER BY layoff_year ASC, ranking ASC;