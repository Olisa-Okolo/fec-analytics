with source as (
    select * from {{ source('fec', 'candidates') }}
),

renamed as (
    select
        cand_id                                   as candidate_id,
        {{ clean_name('cand_name') }}             as candidate_name,
        cand_pty_affiliation                      as party_code,
        case cand_pty_affiliation
            when 'DEM' then 'Democratic'
            when 'REP' then 'Republican'
            when 'LIB' then 'Libertarian'
            when 'GRE' then 'Green'
            else 'Other'
        end                                       as party_group,
        try_cast(cand_election_yr as integer)     as election_year,
        cand_office_st                            as office_state,
        cand_office                               as office_code,
        case cand_office
            when 'H' then 'House'
            when 'S' then 'Senate'
            when 'P' then 'President'
        end                                       as office,
        cand_office_district                      as office_district,
        cand_ici                                  as incumbent_challenger_code,
        cand_pcc                                  as principal_committee_id,
        loaded_at
    from source
    qualify row_number() over (partition by cand_id order by cand_election_yr desc) = 1
)

select * from renamed