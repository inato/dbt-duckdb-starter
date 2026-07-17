with source as (

  select * from {{ ref('raw_trials') }}
  where not ( {{ is_test_record(['trialName']) }} )

)

, final as (

  select
    trial_id
    , sponsor_id
    , trialName as trial_name
    , indication
    , phase
    , status
    , start_date
    , end_date
  from source

)

select * from final
