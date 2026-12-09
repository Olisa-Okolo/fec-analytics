select
    candidate_id,
    candidate_name,
    party_code,
    party_group,
    office,
    office_state,
    office_district,
    election_year,
    incumbent_challenger_code
from {{ ref('stg_fec__candidates') }}