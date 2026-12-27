ATTACH IF NOT EXISTS ':memory:' AS memory;

-- First we will import all tables
create or replace table fact_orders as from 'C:\Users\Admin\Desktop\Projects\Skill Development\Data Analytics & Engineering\Projects\End to End Projects\Data Analytics Projects\05 Olist - E-comm Fulfillment & Delivery Reliablility\data\cleaned_data\fact_orders.parquet';
create or replace table bridge_order_category as from 'C:\Users\Admin\Desktop\Projects\Skill Development\Data Analytics & Engineering\Projects\End to End Projects\Data Analytics Projects\05 Olist - E-comm Fulfillment & Delivery Reliablility\data\cleaned_data\bridge_order_category.parquet';
create or replace table bridge_order_seller as from 'C:\Users\Admin\Desktop\Projects\Skill Development\Data Analytics & Engineering\Projects\End to End Projects\Data Analytics Projects\05 Olist - E-comm Fulfillment & Delivery Reliablility\data\cleaned_data\bridge_order_seller.parquet';
create or replace table dim_categories as from 'C:\Users\Admin\Desktop\Projects\Skill Development\Data Analytics & Engineering\Projects\End to End Projects\Data Analytics Projects\05 Olist - E-comm Fulfillment & Delivery Reliablility\data\cleaned_data\dim_categories.parquet';
create or replace table dim_sellers as from 'C:\Users\Admin\Desktop\Projects\Skill Development\Data Analytics & Engineering\Projects\End to End Projects\Data Analytics Projects\05 Olist - E-comm Fulfillment & Delivery Reliablility\data\cleaned_data\dim_sellers.parquet';

-- All delivery performance KPIs
select
    count(*) as eligible_delivered_orders,
    count_if(is_late_delivered = FALSE) as on_time_orders,
    count_if(is_late_delivered = TRUE) as late_orders,
    -- KPI 1: On-Time Delivery Rate
    round(100.0 * count_if(is_late_delivered = FALSE)/ count(*), 2) as otd_rate_pct,
    -- KPI 2: Late Delivery Rate
    round(100.0 * count_if(is_late_delivered = TRUE)/ count(*), 2) as late_delivery_rate_pct,
    -- KPI 3: Average Delay (Late Orders Only)
    round(avg(delay_days) filter (where is_late_delivered = TRUE), 2) as avg_delay_days
from fact_orders
where is_delivered = TRUE and is_late_delivered is not null;

-- Estimated vs actual delivery lead time
select 
    count(*) as eligible_orders,
    round(avg(promised_lead_days), 2) as avg_promised_lead_days,
    round(avg(date_diff('day',cast(order_purchase_timestamp as date), cast(order_delivered_customer_date as date))), 2) as avg_actual_lead_days
from fact_orders
where is_delivered = TRUE and promised_lead_days is not null and actual_lead_days is not null;

select
    count(*) as approved_orders,
    count_if(is_delivered = TRUE) as delivered_orders,
    count_if(is_delivered = FALSE) as undelivered_orders,
    round(100.0 * count_if(is_delivered = FALSE)/ count(*), 2) as non_delivery_rate_pct
from fact_orders
where order_approved_at is not null;

select
    order_status,
    count(*) as total_orders
from fact_orders
where order_approved_at is not null and is_delivered = FALSE
group by order_status
order by total_orders desc;

select
    delay_bucket,
    count(*) as late_orders,
    round(100.0 * count(*) / sum(count(*)) over(), 2) as percentage_of_late_orders
from fact_orders
where is_late_delivered = TRUE
group by delay_bucket
order by min(delay_days);

-- Overall seller dispatch performance
select
    count(*) as eligible_orders,
    count_if(is_late_dispatch = FALSE) as on_time_dispatches,
    count_if(is_late_dispatch = TRUE) as late_dispatches,
    round(100.0 * count_if(is_late_dispatch = FALSE) / count(*), 2) as on_time_dispatch_rate_pct
from fact_orders
where is_dispatch_eligible = TRUE;

-- Individual seller dispatch performance
create or replace view seller_performance as
select
    b.seller_id,
    s.seller_city,
    s.seller_state,
    count(*) as eligible_orders,
    count_if(f.is_late_dispatch = false) as on_time_dispatches,
    count_if(f.is_late_dispatch = true) as late_dispatches,
    100.0 * count_if(f.is_late_dispatch = false) / count(*) as on_time_dispatch_rate_pct
from fact_orders as f
inner join bridge_order_seller as b
    on f.order_id = b.order_id
inner join dim_sellers as s
    on b.seller_id = s.seller_id
where f.is_dispatch_eligible = true
group by
    b.seller_id,
    s.seller_city,
    s.seller_state
having count(*) >= 30;

-- Seller SLA compliance at 85% threshold
select
    count(*) as eligible_sellers,
    count_if(on_time_dispatch_rate_pct >= 85) as compliant_sellers,
    count_if(on_time_dispatch_rate_pct < 85) as non_compliant_sellers,
    round(100.0 * count_if(on_time_dispatch_rate_pct >= 85) / count(*), 2) as seller_sla_compliance_rate_pct
from seller_performance;

-- Sellers failing the dispatch SLA
select
    seller_id,
    seller_city,
    seller_state,
    eligible_orders,
    late_dispatches,
    round(on_time_dispatch_rate_pct, 2) as on_time_dispatch_rate_pct
from seller_performance
where on_time_dispatch_rate_pct < 85
order by late_dispatches desc
limit 10;

-- Average seller handling time
select
    count(handling_days) as eligible_orders,
    round(avg(handling_days), 2) as avg_seller_handling_days
from fact_orders
where handling_days is not null;

-- Seller-driven late delivery rate
select
    count(*) as total_late_deliveries,
    count_if(delay_source = 'Seller missed dispatch deadline') as seller_driven_late_orders,
    round(100.0 * count_if(delay_source = 'Seller missed dispatch deadline') / count(*), 2) as seller_driven_late_delivery_rate_pct
from fact_orders
where is_late_delivered = true;

-- Average carrier transit time
select
    count(transit_days) as eligible_orders,
    round(avg(transit_days), 2) as avg_carrier_transit_days
from fact_orders
where transit_days is not null;

-- Carrier-driven late delivery rate
select
    count(*) as total_late_deliveries,
    count_if(delay_source = 'Seller on time, carrier late') as carrier_driven_late_orders,
    round(100.0 * count_if(delay_source = 'Seller on time, carrier late') / count(*), 2) as carrier_driven_late_delivery_rate_pct
from fact_orders
where is_late_delivered = true;

select
    delay_source,
    count(*) as late_orders,
    round(100.0 * count(*) / sum(count(*)) over(), 2) as percentage_of_late_orders
from fact_orders
where is_late_delivered = true
group by delay_source
order by late_orders desc;

-- Delivery reliability by geographical classification
select
    order_geography,
    count(*) as eligible_delivered_orders,
    count_if(is_late_delivered = true) as late_orders,
    round(100.0 * count_if(is_late_delivered = true) / count(*), 2) as late_delivery_rate_pct
from fact_orders
where is_late_delivered is not null
    and order_geography is not null
group by order_geography
order by late_delivery_rate_pct desc;

-- Monthly delivery performance and annual delay contribution
with monthly_performance as (
    select
        purchase_year,
        purchase_month,
        count(*) as eligible_delivered_orders,
        count_if(is_late_delivered = true) as late_orders
    from fact_orders
    where is_late_delivered is not null
    group by
        purchase_year,
        purchase_month
)
select
    purchase_year,
    purchase_month,
    eligible_delivered_orders,
    late_orders,
    round(100.0 * late_orders / eligible_delivered_orders, 2) as monthly_late_rate_pct,
    round(
        100.0 * late_orders /
        nullif(sum(late_orders) over (partition by purchase_year), 0), 2
    ) as share_of_annual_late_orders_pct
from monthly_performance
order by
    purchase_year,
    purchase_month;

-- Top 5 customer states by late delivery volume
select
    customer_state,
    count(*) as eligible_delivered_orders,
    count_if(is_late_delivered = true) as late_orders,
    round(100.0 * count_if(is_late_delivered = true) / count(*), 2) as late_delivery_rate_pct,
    round(100.0 * count_if(is_late_delivered = true) / sum(count_if(is_late_delivered = true)) over(), 2) as share_of_total_late_orders_pct
from fact_orders
where is_late_delivered is not null
group by customer_state
order by late_orders desc, customer_state
limit 5;

-- Top 5 product categories by late delivery volume
select
    b.product_category_name_english as category,
    count(*) as eligible_delivered_orders,
    count_if(f.is_late_delivered = true) as late_orders,
    round(100.0 * count_if(f.is_late_delivered = true) / count(*), 2) as late_delivery_rate_pct,
    round(
        100.0 * count_if(f.is_late_delivered = true) /
        (select count(*) from fact_orders where is_late_delivered = true), 2
    ) as share_of_total_late_orders_pct
from fact_orders as f
inner join bridge_order_category as b
    on f.order_id = b.order_id
where f.is_late_delivered is not null
group by b.product_category_name_english
order by late_orders desc, category
limit 5;

-- Big order distribution among late deliveries
select
    count(*) as total_late_orders,
    count_if(is_big_order = true) as big_late_orders,
    count_if(is_big_order = false) as regular_late_orders,
    count_if(is_big_order is null) as unknown_size_late_orders,
    round(100.0 * count_if(is_big_order = true) / count(*), 2) as big_order_share_of_late_orders_pct
from fact_orders
where is_late_delivered = true;

-- Compare delivery reliability by order size
select
    is_big_order,
    count(*) as eligible_delivered_orders,
    count_if(is_late_delivered = true) as late_orders,
    round(100.0 * count_if(is_late_delivered = true) / count(*), 2) as late_delivery_rate_pct
from fact_orders
where is_late_delivered is not null
    and is_big_order is not null
group by is_big_order
order by is_big_order desc;

-- Average review score by delivery performance
select
    case
        when is_late_delivered = true then 'Late'
        else 'On-Time'
    end as delivery_performance,
    count(*) as reviewed_orders,
    round(avg(review_score), 2) as avg_review_score
from fact_orders
where is_late_delivered is not null
    and review_score is not null
group by delivery_performance
order by avg_review_score desc;

-- Poor review rate by delivery performance
select
    case
        when is_late_delivered = true then 'Late'
        else 'On-Time'
    end as delivery_performance,
    count(*) as reviewed_orders,
    count_if(is_poor_review = true) as poor_reviews,
    round(100.0 * count_if(is_poor_review = true) / count(*), 2) as poor_review_rate_pct
from fact_orders
where is_late_delivered is not null
    and review_score is not null
group by delivery_performance
order by poor_review_rate_pct desc;

-- Average review score by delay severity
select
    delay_bucket,
    count(*) as reviewed_orders,
    round(avg(review_score), 2) as avg_review_score
from fact_orders
where delay_bucket is not null
    and review_score is not null
group by delay_bucket
order by
    case delay_bucket
        when 'On-Time' then 1
        when '1-3 days late' then 2
        when '4-7 days late' then 3
        when '8+ days late' then 4
    end;

