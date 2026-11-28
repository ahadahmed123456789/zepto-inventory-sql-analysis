# 🛒 Zepto Quick-Commerce SQL Data Analysis & Business Intelligence

[![SQL](https://img.shields.io/badge/Language-SQL-blue.svg)](https://en.wikipedia.org/wiki/SQL)
[![PostgreSQL](https://img.shields.io/badge/Database-PostgreSQL%20%7C%20MySQL%20%7C%20SQLite-336791.svg)](https://www.postgresql.org/)
[![License](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)
[![Portfolio](https://img.shields.io/badge/Author-Ahad%20Ahmed-orange.svg)](https://github.com/ahadahmed123456789)

A comprehensive data analytics and business intelligence project evaluating **3,700+ quick-commerce SKUs across 14 product categories** on the **Zepto** platform. This project uncovers pricing inefficiencies, stockout vulnerabilities, gross margin drivers, dark-store warehouse payload distribution, and customer unit economics.

---

## 📌 Executive Summary

Quick-commerce platforms like Zepto operate on micro-fulfillment centers (dark stores) targeting sub-10-minute delivery. Maintaining the optimal balance between high order frequency, minimal stockouts, inventory holding costs, and delivery ergonomics is mission-critical.

This project analyzes Zepto's catalog to address key operational and strategic questions:
* **Catalog Size:** 3,731 clean SKUs across 14 major categories.
* **Total Estimated Revenue Potential:** **₹2,243,080.60 (~₹22.43 Lakhs)** across dark-store inventory.
* **Stockout Exposure:** **12.14% (453 SKUs)** are currently out of stock, with severe revenue risk on high-ticket household staples.
* **Delivery Ergonomics:** **90.9%** of SKUs are light items (< 1kg), representing **81.3%** of inventory revenue.

---

## 📊 Dataset Schema & Architecture

The raw dataset contains **3,732 records** with the following relational schema:

| Column Name | Data Type | Description |
| :--- | :--- | :--- |
| `sku_id` | `INTEGER / SERIAL` | Primary Key, unique identifier for each SKU |
| `category` | `VARCHAR(120)` | E-commerce product category (14 distinct segments) |
| `name` | `VARCHAR(150)` | Product title / brand description |
| `mrp` | `NUMERIC(8,2)` | Maximum Retail Price (standardized to INR) |
| `discountPercent` | `NUMERIC(5,2)` | Promotional discount percentage |
| `availableQuantity` | `INTEGER` | Available units in dark store inventory |
| `discountedSellingPrice` | `NUMERIC(8,2)` | Final customer checkout price (standardized to INR) |
| `weightInGms` | `INTEGER` | Unit net weight in grams |
| `outOfStock` | `BOOLEAN` | Real-time availability status (`TRUE` / `FALSE`) |
| `quantity` | `INTEGER` | Pack quantity / multiplier |

---

## 🧹 Data Cleaning & Preprocessing

Before exploratory and strategic analysis, data standardization was executed:
1. **Null Value Auditing:** Inspected all attributes for missing or corrupt records.
2. **Zero-Price Elimination:** Removed anomaly records where `mrp = 0` or `discountedSellingPrice = 0` (1 invalid entry eliminated).
3. **Currency Normalization:** Raw prices recorded in *Paise* were converted into standard *Rupees (INR)*:
   ```sql
   UPDATE zepto
   SET mrp = mrp / 100.0,
       discountedSellingPrice = discountedSellingPrice / 100.0;
   ```

---

## 🔍 Business Questions, SQL Queries & Strategic Insights

### 1. Top 10 Best-Value Products by Customer Discount %
> **Business Question:** Which products offer the highest promotional discounts to consumers?

```sql
SELECT 
    name,
    category,
    mrp,
    discountedSellingPrice,
    discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;
```

**Key Findings:**
* Deepest discounts peak at **50% - 51%**, dominated by impulse buys (`Dukes Waffy Wafers` at 51%) and pre-packaged meal essentials (`Chef's Basket Durum Pasta`, `Ceres Foods Instant Masala Pastes` at 50%).
* **Strategic Takeaway:** These act as effective "hero products" or acquisition hooks in top-of-funnel customer ads.

---

### 2. High-Ticket Stockout Analysis (Immediate Revenue Leakage)
> **Business Question:** Which expensive items are currently out of stock, leading to lost sales and basket abandonment?

```sql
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
```

**Key Findings:**
* Top stocked-out items include high-frequency kitchen essentials: `Patanjali Cow's Ghee (₹565)`, `MamyPoko Diapers (₹399)`, `Aashirvaad Multigrain Atta (₹315)`, and `Everest Kashmiri Chilli Powder (₹310)`.
* **Strategic Takeaway:** High-ticket staples with recurring purchase cycles cause immediate cart abandonment if unavailable. Auto-replenishment triggers must be configured at higher safety-stock thresholds for these SKUs.

---

### 3. Inventory Revenue Potential by Category
> **Business Question:** What is the total realizable inventory value across product categories?

```sql
SELECT 
    category,
    COUNT(*) AS sku_count,
    ROUND(SUM(discountedSellingPrice * availableQuantity), 2) AS total_revenue_potential,
    ROUND(AVG(discountedSellingPrice), 2) AS avg_selling_price
FROM zepto
GROUP BY category
ORDER BY total_revenue_potential DESC;
```

**Key Findings:**
| Category | SKU Count | Total Potential Revenue (₹) | Avg Selling Price (₹) |
| :--- | :--- | :--- | :--- |
| **Munchies & Cooking Essentials** | 514 | ₹337,369.00 | ₹102.50 |
| **Personal Care & Paan Corner** | 344 | ₹270,849.00 | ₹148.20 |
| **Packaged Food & Confectionery** | 388 | ₹224,385.00 | ₹84.10 |
| **Home & Cleaning** | 193 | ₹122,661.00 | ₹118.70 |
| **Dairy, Bread & Beverages** | 129 | ₹55,051.00 | ₹79.40 |
| **Total Catalog** | **3,731** | **₹2,243,080.60** | - |

* **Strategic Takeaway:** Cooking Essentials and Munchies drive **over 30% of total catalog revenue potential**, representing the financial backbone of dark store inventory.

---

### 4. Premium Inelastic Products (MRP > ₹500 with Discount < 10%)
> **Business Question:** Which high-value items sell with negligible discounting, highlighting strong pricing power?

```sql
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
```

**Key Findings:**
* Bulk edible oils (`Dhara Kachi Ghani Mustard Oil 5L Jar @ ₹1,250 with 8% discount`, `Saffola Gold 5L Jar @ ₹1,240 with 0% discount`, `Fortune Rice Bran Oil @ ₹1,050 with 1% discount`) exhibit zero-to-minimal price elasticity.
* **Strategic Takeaway:** Consumers prioritize brand trust and reliability over discounts for cooking oils. Zepto can preserve healthy gross margins here without discounting pressure.

---

### 5. Category-Wise Discount Patterns
> **Business Question:** Which categories command the steepest discounts versus organic customer demand?

```sql
SELECT 
    category,
    ROUND(AVG(discountPercent), 2) AS avg_discount_pct,
    ROUND(MAX(discountPercent), 2) AS max_discount_pct
FROM zepto
GROUP BY category
ORDER BY avg_discount_pct DESC
LIMIT 5;
```

**Key Findings:**
1. **Fruits & Vegetables:** **15.46%** average discount (highest across platform)
2. **Meats, Fish & Eggs:** **11.03%**
3. **Packaged Food & Snacks:** **8.32%**
* **Strategic Takeaway:** Perishables require dynamic markdown pricing to accelerate inventory velocity and minimize shrinkage/spoilage write-offs before shelf-life expiration.

---

### 6. Price-Per-Gram Unit Economics & Bulk Value
> **Business Question:** Which products offer the highest physical volume value to consumers?

```sql
SELECT 
    DISTINCT name,
    category,
    weightInGms,
    discountedSellingPrice,
    ROUND(discountedSellingPrice / weightInGms, 4) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram ASC
LIMIT 10;
```

**Key Findings:**
* High-volume essentials (`Onion 3kg @ ₹0.019/g`, `Aashirvaad Iodised Salt 1kg @ ₹0.019/g`, `Tata Salt 1kg @ ₹0.024/g`, `Potato 3kg @ ₹0.028/g`) provide extreme per-unit economy.
* **Strategic Takeaway:** Featuring "Price per 100g" on the Zepto app UI for staple categories drives customer trust and encourages upsells to multi-kilo packs.

---

### 7. Weight Classification & Delivery Ergonomics
> **Business Question:** How is inventory split across weight tiers, and what does this mean for last-mile delivery?

```sql
SELECT 
    CASE 
        WHEN weightInGms < 1000 THEN 'Low (< 1kg)'
        WHEN weightInGms < 5000 THEN 'Medium (1kg - 5kg)'
        ELSE 'Bulk (>= 5kg)'
    END AS weight_segment,
    COUNT(*) AS total_skus,
    ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM zepto), 2) AS sku_share_pct,
    ROUND(SUM(discountedSellingPrice * availableQuantity), 2) AS total_segment_revenue
FROM zepto
GROUP BY 
    CASE 
        WHEN weightInGms < 1000 THEN 'Low (< 1kg)'
        WHEN weightInGms < 5000 THEN 'Medium (1kg - 5kg)'
        ELSE 'Bulk (>= 5kg)'
    END
ORDER BY total_segment_revenue DESC;
```

**Key Findings:**
* **Low (< 1kg):** **3,392 SKUs (90.9%)** generating **₹18.24 Lakhs (81.3%)**.
* **Medium (1kg - 5kg):** **293 SKUs (7.9%)** generating **₹2.75 Lakhs (12.3%)**.
* **Bulk (>= 5kg):** **46 SKUs (1.2%)** generating **₹1.44 Lakhs (6.4%)**.
* **Strategic Takeaway:** 91% of items fit effortlessly into standard delivery bags, maintaining fast 10-minute dispatch cycles. For bulk items (>=5kg oils, attas), intelligent dispatch splitting prevents rider fatigue and spillages.

---

### 8. Total Dark Store Weight Payload by Category
> **Business Question:** What is the physical weight burden per category for warehouse storage?

```sql
SELECT 
    category,
    COUNT(*) AS sku_count,
    ROUND(SUM(weightInGms * availableQuantity) / 1000.0, 2) AS total_inventory_weight_kg
FROM zepto
GROUP BY category
ORDER BY total_inventory_weight_kg DESC;
```

**Key Findings:**
* `Munchies & Cooking Essentials` represent over **1,400 kg each**, requiring heavy-duty ground-level racking.
* `Fruits & Vegetables` and `Meats` represent compact footprints (< 100 kg), perfectly suited for temperature-controlled chillers near the packing exit.

---

## 💡 Strategic Business Recommendations

1. **Safety Stock Buffers on Core Staples:** Implement automated reorder alerts for high-ticket essentials (`Atta`, `Ghee`, `Diapers`, `Spices`) when inventory hits `<= 2 units` to prevent revenue loss.
2. **Dynamic Markdown for Fresh Produce:** Scale dynamic algorithmic discounts for `Fruits & Vegetables` as evening cutoff hours approach to clear perishable stock with zero waste.
3. **Smart Cross-Category Bundling:** Pair high-discount customer acquisition items (e.g., pasta/masalas at 50% off) with zero-discount inelastic staples (premium oils, salt, dairy) to lift Average Order Value (AOV) and maintain blended gross margin.
4. **Dark Store Slotting Optimization:** Place the heaviest categories (Cooking Essentials, Flour, 5L Jars) at ergonomic waist-to-floor rack levels to increase picker speed and reduce warehouse injury.

---

## 🛠️ Repository Structure

```
zepto-inventory-sql-analysis/
├── data/
│   └── zepto_v1.csv              # Cleaned dataset (3,731 SKUs)
├── scripts/
│   └── zepto_analysis.sql        # Full SQL script (DDL, Cleaning, Analytics)
├── README.md                     # Comprehensive documentation & findings
└── .gitignore                    # Git ignore file
```

---

## 🚀 How to Run Locally

### 1. Clone the repository
```bash
git clone https://github.com/ahadahmed123456789/zepto-inventory-sql-analysis.git
cd zepto-inventory-sql-analysis
```

### 2. Import into your database (PostgreSQL / MySQL / SQLite)
```bash
# Example for PostgreSQL
psql -U your_username -d your_database -f scripts/zepto_analysis.sql
```

---

## 👤 Author

* **Ahad Ahmed Choudhary**
* **Role:** Data Analyst / Data Scientist
* **LinkedIn:** [ahad-ahmed-choudhary](https://www.linkedin.com/in/ahad-ahmed-choudhary-738b3135a)
* **GitHub:** [@ahadahmed123456789](https://github.com/ahadahmed123456789)
* **Email:** ahadahmedchoudhary786@gmail.com
