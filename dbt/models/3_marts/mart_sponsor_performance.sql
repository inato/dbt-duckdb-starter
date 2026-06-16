{{
  config(
    materialized='table',
    indexes=[
      {'columns': ['sponsor_id']},
      {'columns': ['country_name']},
      {'columns': ['sponsor_id', 'country_name']}
    ]
  )
}}

with enrollment_funnel as (
  select
    sponsor_id
    , sponsor_name
    , trial_id
    , trialName
    , site_id
    , siteName
    , country_name
    , countryCode
    , patient_id
    , funnel_stage
    , reviewed_flag
    , enrolled_flag
    , processedAt
    , reviewedAt
    , enrolledAt
  from {{ ref('int_patient_enrollment_funnel') }}
),

final as (
  select
    sponsor_id
    , sponsor_name
    , trial_id
    , trialName
    , site_id
    , siteName
    , country_name
    , countryCode
    , patient_id
    , funnel_stage
    , reviewed_flag
    , enrolled_flag
    , processedAt
    , reviewedAt
    , enrolledAt
  from enrollment_funnel
)

select * from final
