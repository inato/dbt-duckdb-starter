with source as (

  select * from {{ ref('raw_sites') }}
  where not ( {{ is_test_record(['siteName']) }} )

)

, final as (

  select
    site_id
    , siteName as site_name
    , countryCode as country_code
    , country_name
  from source

)

select * from final
