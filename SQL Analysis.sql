create table bank_churn(
	RowNumber bigint,
	CustomerId bigint primary key,
	Surname varchar(30),
	CreditScore int,
	Geography varchar(10),
	Gender varchar(10),
	Age int,
	Tenure int,
	Balance float,
	NumOfProducts int,
	HasCrCard int,
	IsActiveMember int,
	EstimatedSalary float,
	Exited int,
	Age_Group varchar(10),
	CreditScore_Group varchar(10),
	IsActiveMember2 varchar(10),
	Balance_Group varchar(20)

)


select * from bank_churn

-- 1. Total customers kitne hain?

select count(distinct CustomerId) from bank_churn




-- 2. Total churned customers kitne hain?

select count(distinct CustomerId) 
from bank_churn
where Exited = 1;



-- 3. Overall churn percentage kya hai?

select cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn


-- 4. Active aur inactive customers kitne hain?

select sum(IsActiveMember) as ActiveMember, count(IsActiveMember)-sum(IsActiveMember) as InActiveMember
from bank_churn


-- 5. Geography-wise customers kitne hain?


select Geography, count(distinct CustomerId) 
from bank_churn
group by Geography


-- 6. Geography-wise churn percentage nikalo.

select Geography, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by Geography




-- 7. Gender-wise churn percentage nikalo.
select Gender, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by Gender



-- 8. Age groups ke according churn rate nikalo.

select Age_Group, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by Age_Group



-- 9. Credit score categories ke according churn rate nikalo.


select CreditScore_Group, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by CreditScore_Group




-- 10. Tenure groups ke according churn percentage nikalo.

select
    case
        when Tenure between 0 and 2 then '0-2 years'
        when Tenure between 3 and 5 then '3-5 years'
        when Tenure between 6 and 8 then '6-8 years'
        else '9-10 years'
    end as tenure_group,
    count(*) as total_customers,
    sum(Exited) as churned_customers,
    cast(sum(Exited) * 100.0 / count(*) as decimal(10,2)) as churn_percentage
from bank_churn
group by
    case
        when Tenure between 0 and 2 then '0-2 years'
        when Tenure between 3 and 5 then '3-5 years'
        when Tenure between 6 and 8 then '6-8 years'
        else '9-10 years'
    end
order by min(Tenure);



-- 11. Inactive members ka churn percentage nikalo.


select IsActiveMember, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by IsActiveMember




-- 12. Product-wise churn percentage nikalo.

select NumOfProducts, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by NumOfProducts




-- 13. Credit card holders vs non-holders ka churn compare karo.



select 
case
	when HasCrCard = 1 then 'Yes'
	when HasCrCard = 0 then 'No'
	end as HasCrCard2,
	
 cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by HasCrCard2



-- 14. Balance categories ke according churn rate nikalo.


select Balance_Group, cast(cast((sum(Exited)*100) as decimal(10,2))/cast(count(Exited) as decimal(10,2)) as decimal(10,2))
from bank_churn
group by Balance_Group



-- 15. Highest churn rate wale top 5 customer segments identify karo.



--  Window functions se geography-wise churn ranking nikalo.

select Geography,
       cast(sum(Exited) * 100.0 / count(*) as decimal(10,2)) as Perset,
       rank() over (order by sum(Exited) * 100.0 / count(*) desc) as Ranks
from bank_churn
group by Geography;





--  Customer segments ki ranking karo based on churn rate.



with segment_churn as (
    select Geography,
           Gender,
           Age_Group,
           IsActiveMember2,
           count(*) as total_customers,
           sum(Exited) as churned_customers,
           cast(sum(Exited) * 100.0 / count(*) as decimal(10,2)) as churn_rate
    from bank_churn
    group by Geography, Gender, Age_Group, IsActiveMember2
    having count(*) >= 30
)
select Geography,
       Gender,
       Age_Group,
       IsActiveMember2,
       total_customers,
       churned_customers,
       churn_rate,
       rank() over (order by churn_rate desc) as churn_rank
from segment_churn
order by churn_rank;


















