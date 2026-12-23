select *
from {{ ref('fct_contributions') }}
where contribution_date > current_date