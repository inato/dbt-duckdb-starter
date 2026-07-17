with filtered_sponsors as (
  select *
  from {{ ref('dim_sponsors') }}
  where lower(sponsor_name) like '%sanofi%'
),
sponsor_trials as (
  select
    sp.sponsor_id as sponsor_id,
    sp.sponsor_name as sponsor_name,
    t.trial_id as trial_id,
    t.start_date as start_date,
    t.end_date as end_date
  from filtered_sponsors sp
  left join {{ ref('dim_trials') }} t -- get which trials are sponsored by Sanofi
    on t.sponsor_id = sp.sponsor_id
),
joined as (
  select
    s.country_name as country_name,
    m.patient_id,
    st.trial_id,
    m.site_id,
    m.enrolled_at as enrolled_at,
    st.start_date,
    st.end_date
  from sponsor_trials st
  left join {{ ref('fct_patient_trial_matches') }} m -- get which patients are matched to Sanofi trials
    on m.trial_id = st.trial_id
  left join {{ ref('dim_sites') }} s -- get which sites are in which countries
    on m.site_id = s.site_id
),
filtered_enrollments as (
  select
    country_name,
    patient_id,
    trial_id,
    site_id,
    enrolled_at
  from joined
  where enrolled_at is null
    or (enrolled_at between start_date and end_date)
),

final as (
  select
    country_name,
    count(*) as total_matches,
    sum(case when enrolled_at is not null then 1 else 0 end) as enrolled_count
  from joined
  group by country_name
)

select
  country_name,
  total_matches,
  enrolled_count,
  case when total_matches = 0 then null
       else (enrolled_count * 1.0) / total_matches
  end as enrollment_rate
from final
order by enrollment_rate desc


