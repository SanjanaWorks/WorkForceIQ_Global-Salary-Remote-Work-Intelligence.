--Workforce Income Analysis using SQL Server.
--Title : WorkForceIQ: Global Salary & Remote Work Intelligence.
/* The goal is to analyze salaries, job roles, 
experience levels, company sizes, countries, and remote work trends.*/

--STEP 1: Create Database
Create Database Workforce_Analysis_db;
Use Workforce_Analysis_db;

--Step 2: Import CSV
/*
SQL Server:
	Right Click Database
	Tasks
	Import Flat File
	Select salaries.csv
	Finish
*/
Select * from Salaries;
Select Top 10 * from Salaries;

--Experience Level 
Select distinct Experience_Level from Salaries;
--Employment Types
Select distinct Employment_Type from Salaries;

--TASK 1: Investigating Job Market Based on Company Size in 2021
/* 
Problem Statement:
Analyze the number of employees working in Small, Medium, and Large companies in 2021.
This helps understand workforce distribution across company sizes.
*/
--Query:
Select 
Company_Size,
Count(*) as Employee_Count
from Salaries
where Work_Year = 2021
Group by Company_Size;
--Verification: 
Select Count(*) from Salaries;
--Business Insight: Medium and Large companies hired more employees in 2021.


--TASK 2: Top 3 Highest Paying Part-Time Jobs in 2023
/*
Problem Statement:
Identify the top 3 highest-paying part-time job titles in 2023.
This helps determine the most rewarding part-time roles.
*/
--Query:
Select Top 3
Job_Title,
Avg(Salary_In_Usd) as Avg_Salary
from Salaries
where Employment_Type = 'PT'
and Work_Year = 2023
Group by Job_Title
Order by Avg_Salary desc;
--Verification:
Select * from Salaries where Salary_In_Usd is null;
--Business Insight: These are the most rewarding part-time roles.


--TASK 3: Countries Where Mid-Level Salary Is Above Global Mid-Level Average
/* 
Problem Statement:
Find countries where mid-level employees earn above the global average salary in 2023.
This highlights regions offering better compensation for mid-level professionals.
*/
--Query:
Select 
Employee_Residence,
Avg(Salary_In_Usd) as Avg_Salary
from Salaries
where Experience_Level = 'MI'
and Work_Year = 2023
Group by Employee_Residence
Having Avg(Salary_In_Usd) >
(
Select Avg(Salary_In_Usd)
from Salaries
where Experience_Level = 'MI'
and Work_Year = 2023
);
--Verification:
Select distinct Work_Year from Salaries;
--Business Insight: These countries pay mid-level professionals better than average.


--TASK 4: Highest & Lowest Paying Countries for Senior Employees
/*
Problem Statement:
Identify the countries with the highest and lowest average salaries for senior-level employees in 2023.
This helps compare salary competitiveness across locations.
*/
--Query: Highest
Select Top 1
Company_Location,
Avg(Salary_In_Usd) Avg_Salary
from Salaries
where Experience_Level = 'SE'
and Work_Year = 2023
Group by Company_Location
Order by Avg_Salary desc;

--Query: Lowest
Select Top 1
Company_Location,
Avg(Salary_In_Usd) Avg_Salary
from Salaries
where Experience_Level = 'SE'
and Work_Year = 2023
Group by Company_Location
Order by Avg_Salary asc;
--Verification:
Select distinct Experience_Level from Salaries;
-- Business Insight: Shows most expensive and cheapest locations for hiring senior talent.


--TASK 5: Salary Growth By Job Title
/*
Problem Statement:
Calculate salary growth rates for different job titles between 2023 and 2024.
This helps identify roles with the fastest salary growth and market demand.
*/
--Query:
Select 
a.Job_Title,
Avg(a.Salary_In_Usd) as Salary_2023,
Avg(b.Salary_In_Usd) as Salary_2024,
(
Avg(b.Salary_In_Usd)-Avg(a.Salary_In_Usd)
)*100.0/
Avg(a.Salary_In_Usd)
as Growth_Percentage
from Salaries a
join Salaries b
on a.Job_Title = b.Job_Title
where a.Work_Year = 2023
and b.Work_Year = 2024
Group by a.Job_Title
Order by Growth_Percentage desc;
--Business Insight: Shows fastest-growing careers.


--TASK 6: Top 3 Countries with Highest Salary Growth for Entry-Level Roles (2020–2023)
/*
Problem Statement:
Find the countries where entry-level (EN) salaries grew the most between 2020 and 2023. 
Only include countries with more than 50 employees.
*/
--Query:
With SalaryGrowth as
(
	Select 
		Employee_Residence,
		Avg(Case when Work_Year = 2020 then Salary_In_Usd End) as Salary_2020,
		Avg(Case when Work_Year = 2023 then Salary_In_Usd End) as Salary_2023,
		Count(*) Employee_Count
from Salaries
where Experience_Level ='EN'
Group by Employee_Residence
)
Select Top 3
	Employee_Residence,
	Salary_2020,
	Salary_2023,
	((Salary_2023 - Salary_2020) * 100.0 / Salary_2020) as Growth_Percentage
from SalaryGrowth
where Employee_Count > 50
and Salary_2020 is not null
and Salary_2023 is not null
Order by Growth_Percentage desc;
--Business Insight: These countries experienced the strongest salary growth for freshers. 


--TASK 7: Update Remote Ratio for High Earners in US and AU
/*
Problem Statement:
Employees earning above $90,000 in US and AU should be marked as fully remote.
*/
--Queries:
--Verify Before Update:
Select * from Salaries where Salary_In_Usd > 90000 and Employee_Residence in ('US','AU');
--Update Query:
Update Salaries set Remote_Ratio = 100 where Salary_In_Usd > 90000 and Employee_Residence in ('US','AU');
--Verify After Update:
Select * from Salaries where Salary_In_Usd > 90000 and Employee_Residence in ('US','AU');
--Business Insight: Highly paid employees are now classified as fully remote workers.


--TASK 8: Salary Updates Based on Experience Level (2024)
/*
Problem Statement:
Increase salaries for 2024 employees based on experience level.
Assume:
	SE → 22%
	MI → 30%
	EN → 35%
	EX → 20%
*/
--Verify Before Update:
Select Top 20 Experience_Level, Salary_In_Usd from Salaries where Work_Year = 2024;
--Update Query:
Update Salaries set Salary_In_Usd = 
Case 
	When Experience_Level = 'SE' Then Salary_In_Usd * 1.22
	When Experience_Level = 'MI' Then Salary_In_Usd * 1.30
	When Experience_Level = 'EN' Then Salary_In_Usd * 1.35
	When Experience_Level = 'EX' Then Salary_In_Usd * 1.20
End
where Work_Year = 2024;
--Verify After Update:
Select Top 20 Experience_Level, Salary_In_Usd from Salaries where Work_Year = 2024;
--Business Insight: Salary hikes are automatically applied according to experience level.


--TASK 9: Year with Highest Average Salary for Each Job Title
/*
Problem Statement:
Find the year in which each job title received its highest average salary.
*/
--Query:
With SalaryData as
(
	Select 
		Job_Title,
		Work_Year,
		Avg(Salary_In_Usd) as Avg_Salary
   from Salaries 
	Group by Job_Title, Work_Year
)
Select * from SalaryData s1 where Avg_Salary =
(
	Select Max(Avg_Salary) from SalaryData s2 where s1.Job_Title = s2.Job_Title
);
--Business Insight: Shows which year was most rewarding for each role.


--TASK 10: Percentage of Employment Types for Different Job Titles
/*
Problem Statement:
Calculate Full-Time and Part-Time employee percentages for each job title*
*/
--Query:
Select 
	Job_Title,
	Round(
	Sum(Case When Employment_Type = 'FT' then 1 Else 0 End)
	*100.0/Count(*),2) as FT_Percentage,
	Round(
	Sum(Case When Employment_Type = 'PT' then 1 Else 0 End)
	*100.0/Count(*),2) as PT_Percentage
from Salaries Group by Job_Title Order by Job_Title;
--Business Insight: Most technical roles are dominated by full-time employment, while part-time opportunities are limited.


--Task 11: Countries Offering Full Remote Work for Managers with Salaries Over $90,000
/*
Problem Statement
Find countries where managers earn more than $90,000 and work fully remotely.
*/
--Query:
Select 
	Employee_Residence,
	Count(*) as Total_Managers
from Salaries
where Job_Title like '%Manager%'
		and Salary_In_Usd > 90000
		and Remote_Ratio = 100
Group by Employee_Residence
Order by Total_Managers desc;
--Business Insight: Countries listed provide attractive remote opportunities for management professionals.


--Task 12: Top 5 Countries with the Most Large Companies
/*
Problem Statement
Identify the top 5 countries having the highest number of large companies.
*/
--Query:
Select Top 5 
	Company_Location,
	Count(*) as Large_Company_Count
from Salaries
where Company_Size = 'L'
Group by Company_Location
Order by Large_Company_Count desc;
-- Business Insight: These countries have the highest concentration of large organizations.


--Task 13: Percentage of Fully Remote Employees Earning More Than $100,000
/*
Problem Statement
Calculate the percentage of employees who are fully remote and earn more than $100,000.
*/
--Query:
Select 
(
	Count(Case
		when Remote_Ratio = 100
		and Salary_In_USd > 100000
		Then 1 
	End) * 100.0 / Count(*)
) as Remote_High_Earner_Percentage
from Salaries;
--Business Insight: Shows how common high-paying remote jobs are in the workforce.


--Task 14: Locations Where Entry-Level Salaries Exceed Market Average
/*
Problem Statement
Find locations where entry-level salaries are higher than the overall market average for entry-level employees.
*/
--Query:
Select 
	Employee_Residence,
	Avg(Salary_In_Usd) as Avg_Entry_Salary
from Salaries
where Experience_Level = 'EN'
Group by Employee_Residence
Having Avg(Salary_In_Usd) >
(
	Select Avg(Salary_In_Usd)
	from Salaries
	where Experience_Level = 'EN'
);
-- Business Insight: These locations offer better salary opportunities for freshers.


--Task 15: Countries Paying Maximum Average Salary for Each Job Title
/*
Problem Statement
Identify the country that pays the highest average salary for each job title.
*/
--Query:
With SalaryRank as
(
	Select 
		Job_Title,
		Employee_Residence,
		Avg(Salary_In_Usd) as Avg_Salary,
		Rank() Over
		(
			Partition by Job_Title
			Order by Avg(Salary_In_Usd) desc
		) as Salary_Rank
   from Salaries 
	Group by Job_Title, Employee_Residence
)
Select 
	Job_Title,
	Employee_Residence,
	Avg_Salary
from SalaryRank
where Salary_Rank = 1;
--Business Insight: Helps identify the best-paying countries for each profession and supports global career planning.