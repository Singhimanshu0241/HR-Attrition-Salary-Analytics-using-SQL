create database HR_Project;
use HR_Project;
---------------------------------------------------------------------------------------
-- fetch entire table
select * from HR;
----------------------------------------------------------------------------------------
-- What is the average Monthly_Salary for each Department?
-- Include the total number of employees in each department.

select Department, avg(Monthly_Salary) as average_salary, count(*) as no_of_employees
from HR
group by Department
order by average_salary desc;
---------------------------------------------------------------------------------------------
-- List all employees in the IT department who have a Performance_Rating of 4 or 5,
-- have at least 10 years of experience, and have not left the company (Attrition = 'No').

select * from HR;
select Employee_ID, Gender, Performance_Rating, Attrition from HR
where Department = 'IT'
and
Performance_Rating in (4, 5)
and
Experience_Years >= 10
and
Attrition = 0;
-------------------------------------------------------------------------------------------------
-- For each Job_Role, find the average Monthly_Salary, but only include roles
-- where the average salary is above 100,000. Sort the results from highest to lowest average salary.

select * from HR;
select Job_Role, avg(Monthly_Salary) as average_salary
from HR
where Monthly_Salary > 100000
group by Job_Role 
order by avg(Monthly_Salary) desc;
--------------------------------------------------------------------------------------------------
-- Find the year with the highest average Monthly_Salary for employees who joined in that year.
-- Include the average salary and the count of employees for that year

select * from HR;
select Joining_Year, count(*) as total_employees, avg(Monthly_Salary)as highest_avg_monthly_salary
from HR
group by Joining_Year
order by highest_avg_monthly_salary desc;
------------------------------------------------------------------------------------------
-- Find the top 3 departments with the highest average Performance_Rating,
-- but only include departments with more than 50 employees.

select * from HR;
select top 3 Department, avg(Performance_Rating) as average_rating, count(*) as total_employees
from HR
group by Department
Having count(*) > 50
order by average_rating desc;
------------------------------------------------------------------------------------------
-- Categorize employees into salary brackets:
-- Low (< 50,000), Medium (50,000 - 100,000), High (100,000 - 150,000), Very High (> 150,000).
-- Show the count of employees in each bracket per department.

alter table HR
add Salary_bracket varchar(50);
select * from HR;

update HR
set Salary_bracket = case
when Monthly_Salary < 50000 then 'Low'
when Monthly_Salary >50000 and Monthly_Salary <100000 then 'Medium'
when Monthly_Salary >100000 and Monthly_Salary <150000 then 'High'
else 'Very high'
end;

select Department, Salary_bracket, count(*) over(partition by Salary_bracket, Department) as emp_count
from HR;
--------------------------------------------------------------------------------------------------------------------------
-- List all employees whose Monthly_Salary is above the average salary
-- of their own department.

select * from HR;
select Employee_ID, Department ,Monthly_Salary from Hr as h
where Monthly_Salary >
(
select avg(Monthly_Salary) from HR
where Department = h.Department
);
-- 2nd Solution
select * from (
select Employee_ID, Department, Monthly_Salary, 
avg(Monthly_Salary) over(partition by Department) as dept_avg from HR) as t
where Monthly_Salary > dept_avg;
-------------------------------------------------------------------------------------------------------------
-- Rank employees within each department based on Monthly_Salary (highest salary gets rank 1).
-- Show Employee_ID, Department, Monthly_Salary, and their rank within the department.

select * from(
select Employee_ID, Department, Monthly_Salary, 
dense_rank() over(partition by Department order by Monthly_Salary desc
) as salary_rank
from HR) t
where salary_rank <= 5;
------------------------------------------------------------------------------------------------
-- Calculate the attrition rate (percentage of employees who left) for each year
-- based on Joining_Year, but only for years where more than 10 employees joined.
select Department, sum(Attrition) as attrition
from HR
group by Department;

alter table HR
alter column Attrition int;

select * from HR;

with dept_attrition as (
select Department, count(*) as total_employees, sum(Attrition) as emp_left
from HR
group by Department)
select Department, total_employees, emp_left,
round((emp_left*100.0)/
total_employees,2) as attrition_rate_percent
from dept_attrition
where total_employees > 10
order by attrition_rate_percent desc;
----------------------------------------------------------------------------------------------------------
-- Using a Common Table Expression (CTE), find the average salary difference
-- between employees who do Overtime and those who don’t, grouped by Department and Gender.
-- Only include departments where the difference is greater than 10,000.
select * from HR;

with cte as(
select Department, Overtime,
avg(Monthly_Salary) as avg_salary
from HR
group by Department, Overtime)
select o.Department
from cte as o
join cte as n
on o.Department = n.Department
where o.Overtime = 1
and n.Overtime = 0
and(o.avg_salary - n.avg_salary)*100.0/
n.avg_salary > 10;

select Department from
HR
group by Department
having
(avg(case when Overtime = 1 then
Monthly_Salary end) - 
avg(case when Overtime = 0 then Monthly_Salary end))*100.0/
avg(case when Overtime = 0 then
Monthly_Salary end) > 10;
---------------------------End-----------Thank you---------------------------------