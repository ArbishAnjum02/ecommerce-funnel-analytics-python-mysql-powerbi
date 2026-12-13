# HIGH CART ABANDONMENT & CHECKOUT DROP-OFF ANALYSIS

> Analyzed 522K e-commerce events from the Google Merchandise Store to find where shoppers leave the buying journey, estimate the revenue lost, and recommend ways to recover it using Python, SQL, and Power BI.

---

## 📌 Table of Contents

- [Overview](#overview)
- [Problem Statement](#problem-statement)
- [STAR Summary](#star-summary)
- [Dataset](#dataset)
- [Tools & Technologies](#tools-technologies)
- [Project Structure](#project-structure)
- [Methods & Analysis](#methods-analysis)
- [Key Insights](#key-insights)
- [Dashboard & Output](#dashboard-output)
- [How to Run This Project](#how-to-run-this-project)
- [Results & Conclusion](#results-conclusion)
- [Business Recommendations](#business-recommendations)
- [Limitations](#limitations)
- [Future Work](#future-work)
- [Author & Contact](#author-contact)

---
<a id="overview"></a>

## 📌 Overview

**This project analyzes real Google Analytics 4 (GA4) data from the Google Merchandise Store to understand why most shoppers leave without buying. It tracks users through the full purchase funnel (Product View → Add to Cart → Checkout → Purchase) and measures drop-off by device, traffic source, traffic medium, and country. The result is an interactive Power BI dashboard and a set of practical recommendations to reduce abandonment and recover lost revenue.**

---
<a id="problem-statement"></a>

## 🎯 Problem Statement

**Online stores spend money to bring visitors to their website, but most visitors never complete a purchase. Every abandoned cart and unfinished checkout is revenue the business could have earned.**

This project answers the following business questions:

- How many users drop off at each step of the purchase funnel?

- What are the overall cart abandonment and checkout abandonment rates?

- How much revenue is the business likely losing because of checkout abandonment?

- Is the problem different on desktop, mobile, and tablet?

- Which traffic sources and mediums lose the most shoppers?

- Which countries contribute the most abandoned carts?

- How does revenue change over time, and how reliable is the revenue data?

- What actions can reduce abandonment and increase revenue?

---
<a id="star-summary"></a>

## ⭐ STAR Summary

### Situation
The Google Merchandise Store attracts a large number of visitors, but very few of them complete a purchase. In the data, only **5.7%** of product views reached checkout, and the cart abandonment rate was **81.25%**. The business could not see clearly where shoppers were leaving or how much money this was costing.

### Task
Analyze the user journey from product view to purchase, find where and why the biggest losses happen, estimate the revenue lost, and give clear, data-backed recommendations to improve conversion.

### Action
- Extracted GA4 e-commerce event data (Nov 2020 – Jan 2021) from the BigQuery public dataset.
- Cleaned and prepared about **522K events** in Python (pandas), removed duplicates, and created a `revenue_status` column to separate non-purchase events, purchases with revenue, and purchases with missing revenue.
- Loaded the cleaned data into MySQL for business analysis.
- Built a multi-page Power BI dashboard covering the funnel, drop-off by device, traffic source, medium and country, daily revenue trends, and revenue data quality.
- Estimated potential lost revenue from checkout abandonment using the average order value.

### Result
- Total revenue was **343.31K** with an average order value of **70.86**.
- Cart abandonment was **81.25%** and checkout abandonment was **56.37%**.
- Estimated revenue lost at checkout was **442.37K**, about **1.29 times** the revenue actually earned.
- Drop-off was almost the same on desktop, mobile, and tablet, which shows the problem is in the overall buying journey and not in one device.
- Recovering just **10%** of the estimated lost revenue would add about **44K** (roughly a **13%** increase in revenue).

---
<a id="dataset"></a>

## 📊 Dataset

- **Primary Data Source:** Google Merchandise Store GA4 sample e-commerce dataset (BigQuery public data).
- **Dataset Type:** Real-world e-commerce event data.
- **Key Fields:**
  - `Event:` event_date, event_timestamp, event_name
  - `User & Session:` user_pseudo_id, session_id
  - `Device & Location:` device_category, os, country
  - `Traffic:` traffic_source, traffic_medium
  - `Revenue:` revenue, revenue_status (created during cleaning)

- **Data Coverage:** About 522,406 events from **1 November 2020 to 31 January 2021**.

---
<a id="tools-technologies"></a>

## 🛠️ Tools & Technologies

- BigQuery: Extracting the GA4 event data.

- Python (pandas): Data cleaning, duplicate removal, and feature creation.

- MySQL: Storing cleaned data and running business queries.

- Power BI: Interactive dashboard development and data visualization.

- Git & GitHub: Version control and project documentation.

---
<a id="project-structure"></a>

## 📁 Project Structure
```text
CART-ABANDONMENT-CHECKOUT-DROP-OFF-ANALYSIS/
│
├── raw data/                # CSV exported from BigQuery
│
├── processed data/          # Cleaned and deduplicated CSV files
│
├── Notebook folder/         # Python notebooks for data preparation
│   ├── 01_data_understanding.ipynb
│   ├── 02_data_cleaning.ipynb
│   └── 03_upload_to_mysql.ipynb
│
├── SQL QUERIES/             # SQL queries for business analysis
│
├── PBI DASHBOARD/           # Interactive Power BI dashboard (.pbix)
│
├── images/                  # Dashboard screenshots and visuals
│
├── .gitignore               # Specifies files excluded from Git
│
└── README.md                # Project documentation
```

---
<a id="methods-analysis"></a>

## 🔍 Methods & Analysis

The analysis follows the shopper journey from first product view to purchase, across five key areas:

1. **Funnel Analysis:** Users at each stage (Product View, Add to Cart, Checkout Started, Purchase) and the drop-off between stages.

2. **Device Analysis:** Drop-off rates on desktop, mobile, and tablet.

3. **Traffic Analysis:** Drop-off and cart abandonment by traffic source and traffic medium.

4. **Geography & Time Trends:** Abandonment hotspots by country and daily revenue versus purchases.

5. **Data Quality & Revenue Impact:** Share of purchases with missing revenue and estimated revenue lost at checkout.

---
<a id="key-insights"></a>

## 💡 Key Insights

- **Large Funnel Leak:** Out of **77K** product views, only about **13K** users added an item to cart and about **4K** started checkout. Only **5.7%** of product views reached checkout.

- **High Abandonment Rates:** Cart abandonment is **81.25%**, which is higher than the roughly 70% commonly cited as an industry average. Checkout abandonment is **56.37%**, even though these users were already close to buying.

- **Big Revenue at Risk:** The estimated revenue lost at checkout is **442.37K**, compared with **343.31K** actually earned.

- **Device Is Not the Cause:** Drop-off is almost identical on all devices (view-to-cart about 83%, cart-to-checkout about 64–66%, checkout-to-purchase about 47–48%). This points to a store-wide issue such as checkout steps, extra costs, or trust, rather than a mobile or desktop design problem.

| Device | View → Cart | Cart → Checkout | Checkout → Purchase |
|---|---|---|---|
| Desktop | 83.35% | 66.05% | 48.09% |
| Mobile | 83.13% | 65.24% | 47.12% |
| Tablet | 83.82% | 64.36% | 46.94% |

- **Traffic Source Matters:** Users who navigate within the store itself convert best, with the lowest drop-off at every stage. Google traffic has the highest view-to-cart drop-off (**84.34%**), and "Other" sources have the highest checkout drop-off (**51.72%**).

- **Organic Traffic Loses the Most Carts:** Organic brings about **26K** sessions with **83.10%** cart abandonment. Referral is the best real channel at **78.99%**. Paid traffic (cpc) abandons at **83.72%**, so ad spend is bringing in many users who leave without buying.

- **Strong Seasonality:** Daily revenue reaches **10K–12K** during Nov–Dec 2020 and falls close to zero in January 2021. The business depends heavily on a short peak season.

- **Revenue Data Gaps:** About **8.31%** of purchases have missing revenue values, so actual revenue is probably higher than reported and the lost-revenue figure is an estimate.

- **Country Hotspot:** The United States is the largest abandonment hotspot on the map, so improvements there would have the biggest impact.

---
<a id="dashboard-output"></a>

## 🖥️ Dashboard & Output

The Power BI dashboard has interactive filters for date, country, and device.

### 1. Executive Summary
Shows total revenue, average order value, cart and checkout abandonment rates, estimated lost revenue, the checkout funnel, revenue data quality, and daily revenue versus purchases.

![Executive Summary](images/executive_summary.png)

### 2. Drop-off Analysis
Shows where each device loses shoppers, funnel drop-off by traffic source, global cart abandonment hotspots, and abandonment by traffic medium.

![Drop-off Analysis](images/drop_off_analysis.png)

---
<a id="how-to-run-this-project"></a>

## 🚀 How to Run This Project

1. **Clone the Repository**
   ```bash
   git clone https://github.com/ArbishAnjum02/CART-ABANDONMENT-CHECKOUT-DROP-OFF-ANALYSIS.git
   ```

2. **Python – Data Preparation**
   - Install the required Python libraries (pandas, SQLAlchemy, PyMySQL).
   - Run the Jupyter notebooks in sequence for data understanding, cleaning, and duplicate removal.
   - Generate the cleaned dataset for analysis.

3. **MySQL – Business Analysis**
   - Create a database and load the cleaned data using the upload notebook.
   - Execute the SQL queries to analyze the funnel, abandonment, traffic sources, and revenue.

4. **Power BI – Dashboard**
   - Install Power BI Desktop.
   - Connect to the MySQL database.
   - Open the `.pbix` dashboard file and refresh the data to explore the interactive visualizations.

---
<a id="results-conclusion"></a>

## 🏁 Results & Conclusion

Analysis of about 522K events showed a **cart abandonment rate of 81.25%** and a **checkout abandonment rate of 56.37%**. Only **5.7%** of product views reached checkout, and the estimated revenue lost at checkout (**442.37K**) is higher than the revenue earned (**343.31K**). Because drop-off is nearly the same across devices, the biggest opportunity is to improve the checkout journey itself and the quality of traffic coming in, not just to redesign for one device.

---
<a id="business-recommendations"></a>

## ✅ Business Recommendations

| Priority | Recommendation | Why It Matters |
|---|---|---|
| **High** | **Simplify checkout:** offer guest checkout, reduce form fields, and cut unnecessary steps. | Targets the 56% checkout abandonment among users who are ready to buy. |
| **High** | **Show the full cost early:** display shipping, tax, and delivery time before checkout. | Unexpected extra costs are a common reason shoppers leave. |
| **High** | **Send cart-recovery emails and reminders** (for example, after 1 hour and after 24 hours). | Brings back high-intent users who already added items. |
| **High** | **Add more payment options** such as UPI, wallets, cards, and pay-later. | Limited payment choices cause last-step drop-off. |
| **Medium** | **A/B test the checkout page:** button text, trust badges, and layout. | Shows which change actually improves conversion. |
| **Medium** | **Review paid (cpc) and "Other" traffic:** check landing pages, targeting, and budget. | Avoids paying for visitors who rarely buy. |
| **Medium** | **Learn from the best-converting journeys:** improve product discovery and recommendations across the site. | Users navigating within the store convert best. |
| **Medium** | **Plan for seasonality:** prepare stock and offers for Nov–Dec, and run retention campaigns in January. | Reduces dependence on a short peak season. |
| **Low** | **Fix revenue tracking gaps** (8.31% of purchases have missing revenue). | Improves the accuracy of all future reporting. |

**Expected impact:** Recovering even **10%** of the estimated lost revenue would add about **44K**, which is roughly a **13%** increase on current revenue.

---
<a id="limitations"></a>

## ⚠️ Limitations

- **Lost revenue is an estimate.** It is based on abandoned checkouts and the average order value, not on actual lost orders.

- **8.31% of purchases have missing revenue,** so reported revenue is probably lower than the real figure.

- **The data covers only three months,** including the festive season. January's sharp drop may reflect seasonality or incomplete data, and should be verified with a longer period.

- **Some traffic is labeled "(data deleted)" or "(not set)",** which limits how precisely traffic sources can be compared.

- **The dataset does not explain why users leave.** The recommendations are based on common causes and should be tested with A/B experiments.

---
<a id="future-work"></a>

## 🔮 Future Work

- Add user surveys or session recordings to find the exact reasons for abandonment.
- Run A/B tests on the checkout flow and measure the improvement in completion rate.
- Build a predictive model to identify users likely to abandon their cart.
- Extend the analysis to a longer period to confirm seasonal patterns.

---
<a id="author-contact"></a>

## ✍️ Author & Contact

- **Author:** Arbish Anjum

- **LinkedIn:** http://www.linkedin.com/in/arbish-anjum-data-analytics

- **GitHub Profile:** https://github.com/ArbishAnjum02

- **Email:** [arbishanjum3@gmail.com](https://mail.google.com/mail/?view=cm&fs=1&to=arbishanjum3@gmail.com)
