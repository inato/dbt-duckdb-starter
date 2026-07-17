with source as (

  select * from {{ ref('raw_patient_trial_matches') }}

)

, final as (

  select
    concat('ptm_', patient_id, '_', trial_id, '_', site_id) as hybrid_key
    , patient_id
    , trial_id
    , replace(site_id, 'SITE-', '') as site_id
    , processedAt as processed_at
    , reviewedAt as reviewed_at
    , enrolledAt as enrolled_at
  from source

)

select * from final
