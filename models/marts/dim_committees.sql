select
    committee_id,
    committee_name,
    committee_type,
    designation_code,
    party_code,
    committee_state,
    connected_org,
    candidate_id
from {{ ref('stg_fec__committees') }}