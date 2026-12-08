-- 2. Продажи по годам и кварталам.
select
    p."year" as "Год",
    p."quarter" as "Квартал",
    coalesce(round((sum(f.amount) filter (where pt.external_id = 211))::numeric, 2), 0) as "Сумма наличными",
    coalesce(round((sum(f.amount) filter (where pt.external_id = 216))::numeric, 2), 0) as "Сумма безналичными",
    coalesce(round((sum(f.amount) filter (where pt.external_id not in (211, 216)))::numeric, 2), 0) as "Прочие суммы",
    coalesce(sum(f.ticket_count), 0) as "Количество чеков"
from fact_sales as f
inner join dim_periods as p on p.id = f.period_id
inner join dim_payment_types as pt on pt.id = f.payment_type_id
group by p."year", p."quarter"
order by p."year", p."quarter";



-- 3. Cравнительный помесячный анализ 2021 и 2022 годов.
with monthly_sales as
(
    select
        p."year",
        p."month",
        coalesce(round((sum(f.amount) filter (where pt.external_id = 211))::numeric, 2), 0) as cash_amount,
        coalesce(round((sum(f.amount) filter (where pt.external_id = 216))::numeric, 2), 0) as cashless_amount
    from fact_sales as f
    inner join dim_periods as p on p.id = f.period_id
    inner join dim_payment_types as pt on pt.id = f.payment_type_id
    where p."year" in (2021, 2022)
    group by p."year", p."month"
)
select
    previous."year" as "Год прошлый",
    previous."month" as "Месяц прошлый",
    current."year" as "Год текущий",
    current."month" as "Месяц текущий",
    previous.cash_amount as "Сумма прошлая наличными",
    previous.cashless_amount as "Сумма прошлая безналичными",
    current.cash_amount as "Сумма текущая наличными",
    current.cashless_amount as "Сумма текущая безналичными"
from monthly_sales as previous
inner join monthly_sales as current
    on current."month" = previous."month"
   and current."year" = 2022
where previous."year" = 2021
order by previous."month";



-- 4. Итоговая выручка за вычетом банковской комиссии.
with yearly_revenue as
(
    select
        p."year",
        round(sum(f.amount - f.bank_commission)::numeric, 2) as revenue
    from fact_sales as f
    inner join dim_periods as p on p.id = f.period_id
    where p."year" in (2021, 2022)
    group by p."year"
)
select
    previous."year" as "Год прошлый",
    previous.revenue as "Итоговая сумма выручки прошлая",
    current."year" as "Год текущий",
    current.revenue as "Итоговая сумма выручки текущая"
from yearly_revenue as previous
inner join yearly_revenue as current
    on current."year" = 2022
where previous."year" = 2021;
