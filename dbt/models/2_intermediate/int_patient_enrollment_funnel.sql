with patient_matches as (
  select
    ptm.patient_id
    , ptm.trial_id
    -- Normalize site_id: remove 'SITE-' prefix if present
    , case 
        when ptm.site_id like 'SITE-%' then substring(ptm.site_id, 6)
        else ptm.site_id 
      end as site_id
    , ptm.processedAt
    , ptm.reviewedAt
    , ptm.enrolledAt
    from {{ ref('fct_patient_trial_matches') }} as ptm
    -- Keep only chronologically consistent journeys:
    -- processedAt <= reviewedAt <= enrolledAt.
    -- A NULL timestamp means the stage was not reached → no constraint on that stage.
    where coalesce(ptm.reviewedAt  >= ptm.processedAt, true)
      and coalesce(ptm.enrolledAt  >= ptm.reviewedAt,  true)
      and coalesce(ptm.enrolledAt  >= ptm.processedAt, true)

),

trials as (
  select
    trial_id
    , sponsor_id
    , trialName
    , phase
    , status
  from {{ ref('fct_trials') }} as t
  -- Only valid trials
  where trial_id is not null
    and sponsor_id is not null
),

sites as (
  select
    site_id
    , siteName
    , countryCode
    , country_name
  from {{ ref('dim_sites') }} as s
  -- Only valid sites
  where site_id is not null
    and site_id like 'si_%'
),

sponsors as (
  select
    sponsor_id
    , sponsor_name
  from {{ ref('dim_sponsors') }} as sp
  where sponsor_id is not null
),

enriched_matches as (
  select
    pm.patient_id
    , sp.sponsor_id
    , sp.sponsor_name
    , t.trial_id
    , t.trialName
    , s.site_id
    , s.siteName
    , s.country_name
    , s.countryCode
    , pm.processedAt
    , pm.reviewedAt
    , pm.enrolledAt
    , case when pm.reviewedAt is not null then 1 else 0 end as reviewed_flag
    , case when pm.enrolledAt is not null then 1 else 0 end as enrolled_flag
    , case
        when pm.enrolledAt is not null then 'enrolled'
        when pm.reviewedAt is not null then 'reviewed'
        else 'processed'
      end as funnel_stage
  from patient_matches as pm
  inner join trials as t on pm.trial_id = t.trial_id
  inner join sites as s on pm.site_id = s.site_id
  inner join sponsors as sp on t.sponsor_id = sp.sponsor_id
  -- Only include records where all foreign keys matched successfully
  where pm.patient_id is not null
    and sp.sponsor_id is not null
    and t.trial_id is not null
    and s.site_id is not null
)

select * from enriched_matches
