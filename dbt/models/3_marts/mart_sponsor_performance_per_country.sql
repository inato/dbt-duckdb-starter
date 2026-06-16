{{
  config(
    materialized='table'
  )
}}

with sponsor_performance as (
  select
    sponsor_id
    , sponsor_name
    , country_name
    , countryCode as country_code
    , trial_id
    , trialName as trial_name
    , site_id
    , siteName as site_name
    , patient_id
    , reviewed_flag
    , enrolled_flag
    , processedAt as processed_at
    , reviewedAt as reviewed_at
    , enrolledAt as enrolled_at
  from {{ ref('mart_sponsor_performance') }}
),

aggregated_by_sponsor_country as (
  select
    sponsor_id
    , sponsor_name
    , country_name
    , count(distinct patient_id) as total_patients_processed
    , sum(enrolled_flag) as total_patients_enrolled
    , sum(reviewed_flag) as total_patients_reviewed
    , round(
        100.0 * sum(enrolled_flag) / count(distinct patient_id),
        2
      ) as enrollment_rate_pct
    , round(
        100.0 * sum(reviewed_flag) / count(distinct patient_id),
        2
      ) as review_rate_pct
    , count(distinct trial_id) as num_trials
    , count(distinct site_id) as num_sites
    , round(
        avg(
          case
            when reviewed_at is not null
            then extract(epoch from (reviewed_at - processed_at)) / 86400
            else null
          end
        ),
        2
      ) as avg_days_to_review
    , round(
        avg(
          case
            when enrolled_at is not null
            then extract(epoch from (enrolled_at - processed_at)) / 86400
            else null
          end
        ),
        2
      ) as avg_days_to_enrollment
  from sponsor_performance
  group by sponsor_id, sponsor_name, country_name
)

select
  sponsor_id
  , sponsor_name
  , country_name
  , total_patients_processed
  , total_patients_enrolled
  , total_patients_reviewed
  , enrollment_rate_pct
  , review_rate_pct
  , num_trials
  , num_sites
  , avg_days_to_review
  , avg_days_to_enrollment
  , current_timestamp as last_updated_at
from aggregated_by_sponsor_country
order by sponsor_name, enrollment_rate_pct desc, country_name
