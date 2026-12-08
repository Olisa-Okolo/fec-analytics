{% macro clean_name(column) %}
    {% if target.type == 'snowflake' %}
        initcap(trim({{ column }}))
    {% else %}
        trim({{ column }})
    {% endif %}
{% endmacro %}