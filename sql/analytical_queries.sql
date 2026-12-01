-- Q1. Top three categories each month by item value, with freight and share.
-- Exclude canceled and unavailable orders.
with monthly_category as (
    select
        d.year,
        d.month,
        p.product_category,
        count(distinct f.order_id) as orders,
        sum(f.price) as merchandise_value,
        sum(f.freight_value) as freight_value
    from analytics_marts.fct_order_items as f
    inner join analytics_marts.dim_date as d on f.purchase_date_key = d.date_key
    inner join analytics_marts.dim_products as p on f.product_id = p.product_id
    where f.order_status not in ('canceled', 'unavailable')
    group by d.year, d.month, p.product_category
),

ranked as (
    select
        *,
        round(
            100
            * merchandise_value
            / nullif(sum(merchandise_value) over (partition by year, month), 0),
            1
        )
            as pct_of_month,
        row_number() over (
            partition by year, month
            order by merchandise_value desc, product_category asc
        ) as category_rank
    from monthly_category
)

select
    year,
    month,
    category_rank,
    product_category,
    orders,
    merchandise_value,
    freight_value,
    pct_of_month
from ranked
where category_rank <= 3
order by year, month, category_rank;

-- Q2. Top three sellers per state by item value.
-- Break ties by order count, then seller ID.
with seller_totals as (
    select
        s.seller_state,
        s.seller_id,
        count(distinct f.order_id) as orders,
        sum(f.price) as merchandise_value
    from analytics_marts.fct_order_items as f
    inner join analytics_marts.dim_sellers as s on f.seller_id = s.seller_id
    where f.order_status not in ('canceled', 'unavailable')
    group by s.seller_state, s.seller_id
),

ranked as (
    select
        *,
        row_number() over (
            partition by seller_state
            order by merchandise_value desc, orders desc, seller_id asc
        ) as state_rank,
        round(
            100
            * merchandise_value
            / nullif(
                sum(merchandise_value) over (partition by seller_state), 0
            ),
            1
        )
            as pct_of_state
    from seller_totals
)

select
    seller_state,
    state_rank,
    seller_id,
    orders,
    merchandise_value,
    pct_of_state
from ranked
where state_rank <= 3
order by seller_state, state_rank;

-- Q3. On-time delivery by customer state, counting each order once.
-- Delivery on the estimated day counts as on time.
with delivered_orders as (
    select
        f.order_id,
        c.customer_state,
        bool_or(f.delivered_at::date > f.estimated_delivery_at::date)
            as is_late,
        max(f.delivery_days) as delivery_days
    from analytics_marts.fct_order_items as f
    inner join
        analytics_marts.dim_customers as c
        on f.customer_id = c.customer_id
    where
        f.delivered_at is not null
        and f.estimated_delivery_at is not null
    group by f.order_id, c.customer_state
)

select
    customer_state,
    count(*) as delivered_orders,
    count(*) filter (where is_late) as late_orders,
    round(100.0 * count(*) filter (where not is_late) / count(*), 1)
        as on_time_pct,
    round(avg(delivery_days), 1) as avg_delivery_days
from delivered_orders
group by customer_state
order by delivered_orders desc, customer_state asc;
