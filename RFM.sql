


# q_table
with t1 as (
    select CustomerID,
    datediff('2022/9/01', max(Purchase_Date)) as day_recency,
    count(distinct Purchase_Date)/(datediff('2022/9/01', cr.created_date)/365.25) as year_frequency,
    sum(GMV)/(datediff('2022/9/01', cr.created_date)/365.25)  as moneytary
    from customer_transaction
    join customer_registered cr on CustomerID = cr.ID
    where Purchase_Date is not null
    group by CustomerID
    order by CustomerID
    )
,
t2 as (
select t1.day_recency as day_recency,
     row_number() over (order by t1.day_recency desc)  as row1, /* recency càng thấp càng tốt */
     t1.year_frequency as year_frequency,
     row_number() over (order by t1.year_frequency) as row2,
     t1.moneytary as moneytary,
     row_number() over (order by t1.moneytary) as row3
from t1
)
select 'recency' as title,
        max(t2.day_recency) as q1,
        round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2) as q2,
        round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2) as q3,
        round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.75)),2) as q4,
        round((select t2.day_recency from t2 where row1 = (select max(t2.row1) from t2)),2) as q5
from t2
union
select 'frequency' as title,
        min(t2.year_frequency) as q1,
        round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2)as q2,
        round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2) as q3,
        round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.75)),2) as q4,
        round((select t2.year_frequency from t2 where row2 = (select max(t2.row2) from t2)),2) as q5
from t2
union
select 'moneytary' as title,
        min(t2.moneytary) as q1,
        round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.25)),2) as q2,
        round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2) as q3,
        round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.75)),2) as q4,
        round((select t2.moneytary from t2 where row3 = (select max(t2.row3) from t2)),2) as q5
from t2;






# customer vs each rfm index
with t1 as (
    select CustomerID,
    datediff('2022/9/01', max(Purchase_Date)) as day_recency,
    count(distinct Purchase_Date)/(datediff('2022/9/01', cr.created_date)/365.25) as year_frequency,
    sum(GMV)/(datediff('2022/9/01', cr.created_date)/365.25)  as moneytary
    from customer_transaction
    join customer_registered cr on CustomerID = cr.ID
    where Purchase_Date is not null
    group by CustomerID
    order by CustomerID
    )
,
t2 as (
select t1.day_recency as day_recency,
     row_number() over (order by t1.day_recency desc)  as row1, /* recency càng thấp càng tốt */
     t1.year_frequency as year_frequency,
     row_number() over (order by t1.year_frequency) as row2,
     t1.moneytary as moneytary,
     row_number() over (order by t1.moneytary) as row3
from t1
)
select t1.customerID,
       (case
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2)
                and t1.day_recency < (select max(t2.day_recency) from t2) then 1
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2) then 2
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.75)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2) then 3
            else 4 end  )as level_recency,
      (case
            when t1.year_frequency >= (select  min(t2.year_frequency) from t2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2) then 1
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2) then 2
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2)
                     and t1.year_frequency <round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.75)),2) then 3
            else 4 end )as level_frequency,
     (case
            when moneytary >= (select min(t2.moneytary) from t2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.25)),2)then 1
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)then 2
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary <round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.75)),2) then 3
            else 4 end )as level_moneytary
from t1
;



# create rfm_index and count by num_customer
with t1 as (
    select CustomerID,
    datediff('2022/9/01', max(Purchase_Date)) as day_recency,
    count(distinct Purchase_Date)/(datediff('2022/9/01', cr.created_date)/365.25) as year_frequency,
    sum(GMV)/(datediff('2022/9/01', cr.created_date)/365.25)  as moneytary
    from customer_transaction
    join customer_registered cr on CustomerID = cr.ID
    where Purchase_Date is not null
    group by CustomerID
    order by CustomerID
    )
,
t2 as (
select t1.day_recency as day_recency,
     row_number() over (order by t1.day_recency desc)  as row1, /* recency càng thấp càng tốt */
     t1.year_frequency as year_frequency,
     row_number() over (order by t1.year_frequency) as row2,
     t1.moneytary as moneytary,
     row_number() over (order by t1.moneytary) as row3
from t1
),
t3 as (
select t1.customerID,
       (case
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2)
                and t1.day_recency < (select max(t2.day_recency) from t2) then 1
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2) then 2
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.75)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2) then 3
            else 4 end  )as level_recency,
      (case
            when t1.year_frequency >= (select  min(t2.year_frequency) from t2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2) then 1
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2) then 2
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2)
                     and t1.year_frequency <round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.75)),2) then 3
            else 4 end )as level_frequency,
     (case
            when moneytary >= (select min(t2.moneytary) from t2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.25)),2)then 1
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)then 2
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary <round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.75)),2) then 3
            else 4 end )as level_moneytary
from t1),
t4 as (
select t1.customerID,
       t3.level_recency,
       t3.level_frequency,
       t3.level_moneytary,
       CONCAT(t3.level_recency, t3.level_frequency, t3.level_moneytary) AS rfm_index
FROM t1
join t3 on t1.CustomerID = t3.CustomerID
)
select t4.rfm_index,
        count(t4.CustomerID) as num_customer
from t4
group by t4.rfm_index
order by rfm_index desc;


# R, F and M by time series
with t1 as (
    select CustomerID,
    datediff('2022/9/01', max(Purchase_Date)) as day_recency,
    count(distinct Purchase_Date)/(datediff('2022/9/01', cr.created_date)/365.25) as year_frequency,
    sum(GMV)/(datediff('2022/9/01', cr.created_date)/365.25)  as moneytary
    from customer_transaction
    join customer_registered cr on CustomerID = cr.ID
    where Purchase_Date is not null
    group by CustomerID
    order by CustomerID
    )
,
t2 as (
select t1.day_recency as day_recency,
     row_number() over (order by t1.day_recency desc)  as row1, /* recency càng thấp càng tốt */
     t1.year_frequency as year_frequency,
     row_number() over (order by t1.year_frequency) as row2,
     t1.moneytary as moneytary,
     row_number() over (order by t1.moneytary) as row3
from t1),
t3 as (
    select CustomerID,
    max(Purchase_Date)
    count(distinct Purchase_Date)/(datediff('2022/9/01', cr.created_date)/365.25) as year_frequency,
    sum(GMV)/(datediff('2022/9/01', cr.created_date)/365.25)  as moneytary
    from customer_transaction
    join customer_registered cr on CustomerID = cr.ID
    where Purchase_Date is not null
    group by CustomerID
    order by CustomerID
    )
select t1.customerID,
       (case
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2)
                and t1.day_recency < (select max(t2.day_recency) from t2) then 1
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.25 )),2) then 2
            when t1.day_recency >= round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.75)),2)
                and t1.day_recency <round((select t2.day_recency from t2 where row1 = round((select max(t2.row1) from t2) *0.5)),2) then 3
            else 4 end  )as level_recency,
      (case
            when t1.year_frequency >= (select  min(t2.year_frequency) from t2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2) then 1
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.25 )),2)
                     and t1.year_frequency < round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2) then 2
            when t1.year_frequency >= round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.5)),2)
                     and t1.year_frequency <round((select t2.year_frequency from t2 where row2 = round((select max(t2.row2) from t2) *0.75)),2) then 3
            else 4 end )as level_frequency,
     (case
            when moneytary >= (select min(t2.moneytary) from t2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.25)),2)then 1
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary < round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)then 2
            when moneytary >= round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.5)),2)
                     and moneytary <round((select t2.moneytary from t2 where row3 = round((select max(t2.row3) from t2) *0.75)),2) then 3
            else 4 end )as level_moneytary
from t1
;

