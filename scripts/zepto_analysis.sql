-- ==============================================================================
-- Project: Zepto E-Commerce SQL Data Analysis & Business Intelligence
-- Author: Ahad Ahmed Choudhary (Data Analyst / Data Scientist)
-- Dataset: 3,700+ Quick-Commerce SKUs across 14 Categories
-- Database: PostgreSQL / MySQL / SQLite compatible
-- ==============================================================================

-- ------------------------------------------------------------------------------
-- 1. DATABASE SCHEMA & DDL SETUP
-- ------------------------------------------------------------------------------

DROP TABLE IF EXISTS zepto;

CREATE TABLE zepto (
    sku_id SERIAL PRIMARY KEY,
    category VARCHAR(120),
    name VARCHAR(150) NOT NULL,
    mrp NUMERIC(8,2),
    discountPercent NUMERIC(5,2),
    availableQuantity INTEGER,
    discountedSellingPrice NUMERIC(8,2),
    weightInGms INTEGER,
    outOfStock BOOLEAN,
    quantity INTEGER
);

-- ------------------------------------------------------------------------------
-- 2. DATA EXPLORATION & SANITY CHECKS
-- ------------------------------------------------------------------------------

-- Total Record Count
SELECT COUNT(*) AS total_skus FROM zepto;

-- Sample 10 Rows
SELECT * FROM zepto
LIMIT 10;

-- Comprehensive Null Check Across All Critical Columns
SELECT * 
FROM zepto 
WHERE name IS NULL
   OR category IS NULL
   OR mrp IS NULL
   OR discountPercent IS NULL
   OR availableQuantity IS NULL
   OR discountedSellingPrice IS NULL
   OR weightInGms IS NULL
   OR outOfStock IS NULL
   OR quantity IS NULL;

-- Category Breakdown & Distribution
SELECT 
    category,
    COUNT(*) AS total_products
FROM zepto
GROUP BY category
ORDER BY total_products DESC;

-- Overall Stock Availability Status
SELECT 
    outOfStock,
    COUNT(*) AS product_count,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zepto), 2) AS percentage
FROM zepto
GROUP BY outOfStock;

-- Category-Level In-Stock vs Out-of-Stock Distribution
SELECT 
    category,
    SUM(CASE WHEN outOfStock = FALSE THEN 1 ELSE 0 END) AS in_stock_count,
    SUM(CASE WHEN outOfStock = TRUE THEN 1 ELSE 0 END) AS out_of_stock_count,
    COUNT(*) AS total_skus,
    ROUND(SUM(CASE WHEN outOfStock = TRUE THEN 1 ELSE 0 END) * 100.0 / COUNT(*), 2) AS stockout_rate_pct
FROM zepto
GROUP BY category
ORDER BY out_of_stock_count DESC;

-- ------------------------------------------------------------------------------
-- 3. DATA CLEANING & STANDARDIZATION
-- ------------------------------------------------------------------------------

-- Inspect anomaly records where prices are zero
SELECT *
FROM zepto
WHERE mrp = 0 OR discountedSellingPrice = 0;

-- Remove erroneous zero-price entries
DELETE FROM zepto 
WHERE mrp = 0;

-- Standardize Currency: Convert raw values from Paise into INR (Rupees)
UPDATE zepto
SET mrp = mrp / 100.0,
    discountedSellingPrice = discountedSellingPrice / 100.0;

-- Verify Cleaned Sample
SELECT 
    sku_id, name, category, mrp, discountedSellingPrice, discountPercent, availableQuantity 
FROM zepto 
LIMIT 10;

-- ------------------------------------------------------------------------------
-- 4. BUSINESS QUESTIONS & STRATEGIC ANALYTICS
-- ------------------------------------------------------------------------------

-- BUSINESS QUESTION 1:
-- Which are the top 10 best-value products based on customer discount percentage?
-- Business Impact: Identifies loss-leaders and key promotional hero products that drive acquisition.
SELECT 
    name,
    category,
    mrp,
    discountedSellingPrice,
    discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;


-- BUSINESS QUESTION 2:
-- Which high-ticket (high-MRP) products are currently out of stock?
-- Business Impact: Pinpoints immediate revenue leaks and replenishment bottlenecks for high-margin items.
SELECT 
    name,
    category,
    mrp,
    discountedSellingPrice,
    outOfStock
FROM zepto
WHERE outOfStock = TRUE
ORDER BY mrp DESC
LIMIT 10;


-- BUSINESS QUESTION 3:
-- What is the estimated total inventory revenue potential per product category?
-- Business Impact: Helps optimize working capital allocation and identify revenue-driving segments.
SELECT 
    category,
    COUNT(*) AS sku_count,
    ROUND(SUM(discountedSellingPrice * availableQuantity), 2) AS total_revenue_potential,
    ROUND(AVG(discountedSellingPrice), 2) AS avg_selling_price
FROM zepto
GROUP BY category
ORDER BY total_revenue_potential DESC;


-- BUSINESS QUESTION 4:
-- Which expensive products (MRP > ₹500) are sold with minimal discount (< 10%)?
-- Business Impact: Reveals inelastic, high-demand premium staples with strong gross profit margins.
SELECT 
    name,
    category,
    mrp,
    discountedSellingPrice,
    discountPercent
FROM zepto
WHERE mrp > 500 
  AND discountPercent < 10
ORDER BY mrp DESC;


-- BUSINESS QUESTION 5:
-- What are the top 5 categories offering the highest average discounts?
-- Business Impact: Highlights categories reliant on discounting vs organic pull-through.
SELECT 
    category,
    COUNT(*) AS total_items,
    ROUND(AVG(discountPercent), 2) AS avg_discount_pct,
    ROUND(MAX(discountPercent), 2) AS max_discount_pct
FROM zepto
GROUP BY category
ORDER BY avg_discount_pct DESC
LIMIT 5;


-- BUSINESS QUESTION 6:
-- What are the most cost-effective products based on price per gram (weight >= 100g)?
-- Business Impact: Identifies high value-for-money items that can be bundled to boost Average Order Value (AOV).
SELECT 
    DISTINCT name,
    category,
    weightInGms,
    discountedSellingPrice,
    ROUND(discountedSellingPrice / weightInGms, 4) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram ASC
LIMIT 15;


-- BUSINESS QUESTION 7:
-- How are products distributed across weight categories (Low, Medium, Bulk)?
-- Low: < 1000g | Medium: 1000g - 4999g | Bulk: >= 5000g
-- Business Impact: Critical for rider load balancing and quick-commerce delivery bag optimization.
SELECT 
    CASE 
        WHEN weightInGms < 1000 THEN 'Low (< 1kg)'
        WHEN weightInGms < 5000 THEN 'Medium (1kg - 5kg)'
        ELSE 'Bulk (>= 5kg)'
    END AS weight_segment,
    COUNT(*) AS total_skus,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zepto), 2) AS sku_share_pct,
    ROUND(AVG(discountPercent), 2) AS avg_discount_pct,
    ROUND(SUM(discountedSellingPrice * availableQuantity), 2) AS total_segment_revenue
FROM zepto
GROUP BY 
    CASE 
        WHEN weightInGms < 1000 THEN 'Low (< 1kg)'
        WHEN weightInGms < 5000 THEN 'Medium (1kg - 5kg)'
        ELSE 'Bulk (>= 5kg)'
    END
ORDER BY total_segment_revenue DESC;


-- BUSINESS QUESTION 8:
-- What is the total inventory weight payload per product category in dark stores?
-- Business Impact: Guides dark store warehouse racking, bin allocation, and handling equipment planning.
SELECT 
    category,
    COUNT(*) AS sku_count,
    ROUND(SUM(weightInGms * availableQuantity) / 1000.0, 2) AS total_inventory_weight_kg,
    ROUND(AVG(weightInGms), 2) AS avg_item_weight_gms
FROM zepto
GROUP BY category
ORDER BY total_inventory_weight_kg DESC;
