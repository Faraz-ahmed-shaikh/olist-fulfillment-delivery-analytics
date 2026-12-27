# 🚚 E-commerce Fulfillment & Delivery Reliability Analytics 🛒

## 🔎 Project Overview

An end-to-end data analytics project focused on evaluating the fulfillment and delivery performance of Olist, a Brazilian e-commerce marketplace.

The project analyzes **99,441 orders** to identify delivery bottlenecks, evaluate seller and logistics performance, and understand how delivery delays affect customer satisfaction.

## 🚨 Business Problem

Olist receives repeated customer complaints regarding delayed deliveries. However, the business lacks proper visibility into how frequently deliveries are delayed, which operational factors contribute to these delays and how delivery failures affect customer satisfaction.

The operations team needs to understand whether delays originated during seller processing or after carrier handover, and identify the sellers, product categories and geographical regions that require greater attention.

## 🎯 Project Objectives

- Measure overall delivery and fulfillment performance.
- Evaluate seller dispatch performance and SLA compliance.
- Identify geographical, product and logistics-related delivery risks.
- Analyze the relationship between delivery delays and customer reviews.
- Provide actionable business recommendations.

## 💻 Tech Stack

| Tool | Purpose |
|---|---|
| Python & Pandas | Data cleaning and feature engineering |
| DuckDB SQL | Business analysis and KPI calculation |
| Power BI & DAX | Interactive dashboards and reporting |

## 📊 Dataset

- **Source:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
- **Total Orders:** 99,441
- **Period:** September 2016 – October 2018
- **Data:** Orders, customers, sellers, products, order items and customer reviews.

## 🔀 Project Workflow

1. Business understanding and KPI definition
2. Data exploration and quality assessment
3. Data cleaning and validation
4. Feature engineering
5. Analytical data modelling
6. SQL-based business analysis in DuckDB
7. Power BI dashboard development
8. Business insights and recommendations

## ⚡ Key Performance Indicators

| KPI | Result |
|---|---:|
| On-Time Delivery Rate | 93.23% |
| Late Delivery Rate | 6.77% |
| Average Delay | 10.62 days |
| Non-Delivery Rate | 2.84% |
| On-Time Dispatch Rate | 90.76% |
| Seller Dispatch SLA Compliance | 78.76% |
| Average Carrier Transit Time | 9.33 days |

## 💼 Key Business Insights

- **71.24%** of late deliveries occurred despite sellers dispatching orders on time, highlighting potential downstream logistics issues.
- **43.80%** of late orders were delayed by eight days or more.
- Interstate deliveries had a **1.78x higher late delivery rate** than intrastate deliveries.
- **130 out of 612** evaluated sellers failed to meet the defined dispatch SLA.
- The late delivery rate peaked at **18.96%** in March 2018 among months with substantial order volumes.
- Average customer review scores dropped from **4.29 to 2.27** for late deliveries, with poor reviews approximately **6.7 times as common**.

## 📈 Power BI Dashboard

The interactive dashboard consists of four pages with 16 KPI cards and 15 analytical visuals.

### 1. Executive Overview

Overall delivery performance, delay severity, delivery trends and delay classification.
![Executive Overview](dashboard/images/executive_overview.PNG)

### 2. Order & Seller Performance

Seller dispatch performance, SLA compliance, underperforming sellers and undelivered orders.
![Order and Seller Performance](dashboard/images/order_and_seller_performance.PNG)

### 3. Logistics & Delay Analysis

Geographical delivery risks, order size, delay trends and major delay contributors.
![Logistics & Delay Analysis](dashboard/images/logistics_and_delay_analysis.PNG)

### 4. Customer Experience & Reviews

Customer review scores, poor review rates and their relationship with delivery delays.
![Customer Experience & Reviews](dashboard/images/customer_experience_and_reviews.png)

## 📝 Business Recommendations

- Investigate logistics bottlenecks and monitor carrier transit performance.
- Prioritize high-risk interstate deliveries and geographical regions.
- Improve seller accountability through regular SLA monitoring.
- Strengthen operational capacity planning during high-risk periods.
- Refine estimated delivery dates using historical performance.
- Proactively communicate delivery delays to customers.

## ❗ Limitations 
The dataset does not contain carrier identifiers, actual transportation distances, warehouse capacity or detailed shipment tracking events. Therefore, the findings represent a partial root cause
analysis rather than confirmed underlying causes.

## 📍 Conclusion

The analysis reveals that Olist maintains relatively strong overall delivery performance, but delayed orders represent a significant customer experience concern.
Delays occurring after on-time dispatch, inconsistent seller performance and interstate delivery challenges are the primary areas requiring operational attention.
By strengthening logistics monitoring, improving seller accountability, refining delivery estimates and proactively managing delayed orders, Olist could improve fulfillment reliability and customer satisfaction.

This project was developed independently using publicly available historical data for analytical and portfolio purposes
