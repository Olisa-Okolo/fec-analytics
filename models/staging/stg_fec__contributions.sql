with source as (
    select * from {{ source('fec', 'contributions') }}
),

renamed as (
    select
        sub_id                                         as contribution_id,
        cmte_id                                        as committee_id,
        transaction_tp                                 as transaction_type,
        entity_tp                                      as entity_type,
        {{ clean_name('name') }}                       as contributor_name,
        {{ clean_name('city') }}                       as contributor_city,
        state                                          as contributor_state,
        left(zip_code, 5)                              as contributor_zip,
        nullif(trim(employer), '')                     as employer,
        nullif(trim(occupation), '')                   as occupation,
        {{ parse_fec_date('transaction_dt') }}         as contribution_date,
        try_cast(transaction_amt as decimal(12, 2))    as amount,
        coalesce(memo_cd, '') = 'X'                    as is_memo,
        amndt_ind                                      as amendment_indicator,
        loaded_at
    from source
)

select * from renamed