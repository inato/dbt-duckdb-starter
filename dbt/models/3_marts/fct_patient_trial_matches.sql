with matches as (

  select * from {{ ref('raw_patient_trial_matches') }}

)

, final as (

  select
    patient_id
    , trial_id
    , case
        when site_id is null then null
        when upper(site_id) like 'SITE-%' then substr(site_id,6)
        else site_id
      end as site_id
    , processedAt
    , reviewedAt
    , enrolledAt
  from matches

)

select * from final
