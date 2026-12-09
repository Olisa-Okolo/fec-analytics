with monthly as (
    select
        cast(date_trunc('month', contribution_date) as date) as month_start,
        sum(amount)                                          as amount,
        count(*)                                             as contribution_count
    from {{ ref('fct_contributions') }}
    group by 1
)

select
    month_start,
    amount,
    contribution_count,
    sum(amount) over (
        order by month_start
        rows between unbounded preceding and current row
    )                                                  as cumulative_amount,
    amount - lag(amount) over (order by month_start)   as change_vs_prior_month
from monthly