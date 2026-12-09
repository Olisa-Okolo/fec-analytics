select
    contribution_id,
    committee_id,
    candidate_id,
    contribution_date,
    md5(coalesce(contributor_name, '') || '|' || coalesce(contributor_zip, '')) as contributor_key,
    contributor_city,
    contributor_state,
    contributor_zip,
    occupation,
    employer,
    amount,
    size_band
from {{ ref('int_contributions_enriched') }}