select *
from {{ ref('fct_contributions') }}
where amount < 0
  and size_band <> 'refund'