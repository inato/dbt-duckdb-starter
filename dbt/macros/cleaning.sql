{% macro is_test_record(cols) -%}
(
  {%- for c in cols -%}
    lower({{ c }}) LIKE '%test%'
    {%- if not loop.last %} OR {% endif %}
  {%- endfor -%}
)
{%- endmacro %}
