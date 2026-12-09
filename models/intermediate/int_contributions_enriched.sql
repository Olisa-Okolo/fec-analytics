with contributions as (
    select *
    from {{ ref('stg_fec__contributions') }}
    where not is_memo
      and contribution_date is not null
      and amount is not null
),

committees as (
    select * from {{ ref('stg_fec__committees') }}
)

select
    c.contribution_id,
    c.committee_id,
    cm.candidate_id,
    cm.committee_name,
    cm.committee_type,
    c.contributor_name,
    c.contributor_city,
    c.contributor_state,
    c.contributor_zip,
    c.employer,
    c.occupation,
    c.contribution_date,
    c.amount,
    {{ donation_size_band('c.amount') }} as size_band
from contributions as c
left join committees as cm
    on c.committee_id = cm.committee_id