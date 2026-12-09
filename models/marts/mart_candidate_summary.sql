with totals as (
    select
        candidate_id,
        sum(amount)                                                    as total_raised,
        count(*)                                                       as contribution_count,
        count(distinct contributor_key)                                as approx_donors,
        avg(amount)                                                    as avg_contribution,
        sum(case when size_band = 'small (<= $200)' then amount else 0 end) as small_donor_amount
    from {{ ref('fct_contributions') }}
    where candidate_id is not null
      and amount > 0
    group by 1
)

select
    d.candidate_id,
    d.candidate_name,
    d.party_group,
    d.office,
    d.office_state,
    t.total_raised,
    t.contribution_count,
    t.approx_donors,
    t.avg_contribution,
    t.small_donor_amount / nullif(t.total_raised, 0)               as small_donor_share,
    rank() over (partition by d.office order by t.total_raised desc) as rank_in_office
from totals as t
inner join {{ ref('dim_candidates') }} as d
    on t.candidate_id = d.candidate_id