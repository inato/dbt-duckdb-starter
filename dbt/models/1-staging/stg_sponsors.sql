with source as (

  select * from {{ ref('raw_sponsors') }}
  where not ( {{ is_test_record(['sponsor_name']) }} )

)

, final as (

  select
    sponsor_id
    , sponsor_name
    , createdAt as created_at
  from source

)

select * from final
