with cal_dates as (
select gs::date as dt
from generate_series(date '2021-01-01', date '2021-01-31', interval '1 day') as gs
),
daily_amt as (
select
cast(transaction_time as date) as dt,
sum(transaction_amount) as daily_txn_amount
from transactions
group by cast(transaction_time as date)
),
filled as (
select
c.dt,
coalesce(d.daily_txn_amount, 0) as daily_txn_amount
from cal_dates c
left join daily_amt d 
on c.dt = d.dt
),
rolling as (
select
dt,
daily_txn_amount,
avg(daily_txn_amount) over (
order by dt
rows between 2 preceding and current row
) as rolling_3d_avg
from filled
)
select dt, daily_txn_amount, rolling_3d_avg
from rolling
where dt = date '2021-01-31';
