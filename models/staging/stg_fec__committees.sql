with source as (
    select * from {{ source('fec', 'committees') }}
),

renamed as (
    select
        cmte_id                                   as committee_id,
        {{ clean_name('cmte_nm') }}               as committee_name,
        cmte_tp                                   as committee_type_code,
        case
            when cmte_tp in ('H', 'S', 'P') then 'Candidate committee'
            when cmte_tp in ('N', 'Q')      then 'PAC'
            when cmte_tp in ('X', 'Y')      then 'Party committee'
            when cmte_tp = 'O'              then 'Super PAC'
            else 'Other'
        end                                       as committee_type,
        cmte_dsgn                                 as designation_code,
        cmte_pty_affiliation                      as party_code,
        cmte_st                                   as committee_state,
        nullif(trim(connected_org_nm), '')        as connected_org,
        nullif(trim(cand_id), '')                 as candidate_id,
        loaded_at
    from source
    qualify row_number() over (partition by cmte_id order by cmte_nm) = 1
)

select * from renamed