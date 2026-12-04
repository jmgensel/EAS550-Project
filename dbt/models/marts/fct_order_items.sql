-- grain: one row per order item line (order_id + order_item_id)
-- every join below is many-to-one onto a unique key, so no fanout
select
    i.order_id || '-' || i.order_item_id as order_item_key,
    i.order_id,
    i.order_item_id,
    o.customer_id,
    i.product_id,
    i.seller_id,
    o.purchased_at::date as purchase_date_key,
    o.order_status,
    o.purchased_at,
    o.delivered_at,
    o.estimated_delivery_at,
    i.price,
    i.freight_value,
    i.price + i.freight_value as line_total,
    case
        when o.delivered_at is not null
            then (o.delivered_at::date - o.purchased_at::date)
    end as delivery_days,
    case
        when o.delivered_at is not null
            then o.delivered_at > o.estimated_delivery_at
    end as is_late
from {{ ref('stg_order_items') }} as i
inner join {{ ref('stg_orders') }} as o on i.order_id = o.order_id
where i.order_id <> 'e481f51cbdc54678b7cc49136f2d6af7'
