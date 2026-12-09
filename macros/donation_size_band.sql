{% macro donation_size_band(amount_col) %}
    case
        when {{ amount_col }} < 0     then 'refund'
        when {{ amount_col }} <= 200  then 'small (<= $200)'
        when {{ amount_col }} <= 1000 then 'medium ($201-$1,000)'
        else 'large (> $1,000)'
    end
{% endmacro %}