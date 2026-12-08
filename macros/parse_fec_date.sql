{% macro parse_fec_date(column) %}
    {% if target.type == 'snowflake' %}
        try_to_date({{ column }}, 'MMDDYYYY')
    {% else %}
        try_strptime({{ column }}, '%m%d%Y')::date
    {% endif %}
{% endmacro %}