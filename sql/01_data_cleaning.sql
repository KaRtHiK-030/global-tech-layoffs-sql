-- Project 1: Global Tech Layoffs - Data Cleaning
-- Database: world_layoffs

CREATE DATABASE IF NOT EXISTS world_layoffs;
USE world_layoffs;

SELECT COUNT(*) AS total_rows FROM layoffs;
SELECT * FROM layoffs LIMIT 10;

SET SQL_SAFE_UPDATES = 0;

USE world_layoffs;

CREATE TABLE layoffs_staging LIKE layoffs;

INSERT INTO layoffs_staging
SELECT * FROM layoffs;

-- Check which rows are duplicates
WITH duplicate_cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY company, location, industry, total_laid_off,
                            percentage_laid_off, `date`, stage, country, funds_raised_millions
           ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

CREATE TABLE layoffs_staging2 (
    company TEXT,
    location TEXT,
    industry TEXT,
    total_laid_off INT DEFAULT NULL,
    percentage_laid_off TEXT,
    `date` TEXT,
    stage TEXT,
    country TEXT,
    funds_raised_millions INT DEFAULT NULL,
    row_num INT
);

INSERT INTO layoffs_staging2
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company, location, industry, total_laid_off,
                        percentage_laid_off, `date`, stage, country, funds_raised_millions
       ) AS row_num
FROM layoffs_staging;

-- Delete duplicate rows
DELETE FROM layoffs_staging2
WHERE row_num > 1;

-- 1. Remove leading/trailing spaces from company names
UPDATE layoffs_staging2
SET company = TRIM(company);

-- 2. Standardize Crypto industry variants
UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- 3. Remove trailing period from 'United States.'
UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';

-- 4. Convert text date ('MM/DD/YYYY') to proper MySQL DATE format
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Convert empty strings to NULL so they are handled consistently
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- Backfill missing industry using a Self-Join on company & location
UPDATE layoffs_staging2 t1
JOIN layoffs_staging2 t2
    ON t1.company = t2.company
   AND t1.location = t2.location
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;
  
-- Remove rows with no usable layoff figures
DELETE FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;
  
-- Drop the helper column
ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

SELECT COUNT(*) AS clean_row_count FROM layoffs_staging2;
SELECT * FROM layoffs_staging2 LIMIT 10;