use Emission_db;
select * from Emissions;
select * from Emissions where Emission is null;
delete from Emissions
where Country_Name='Mali' and Year=1996;
-- pivot table for regional emissions
select * from
(select
	region,
	Year,
	emission
from 
   Emissions) as Es
pivot(
  sum(emission)
  for year in ([1990],[1991],[1992],
[1993],[1994],[1995],[1996],[1997],[1998],
[1999],[2000],[2001],[2002],[2003],[2004]
,[2005],[2006],[2007],[2008],[2009],[2010],
[2011],[2012],[2013],[2014],[2015],[2016]
,[2017],[2018],[2019])) as pv;
--region with more than average emission
select
  region,
  avg(emission) avg_emission
from
  Emissions
group by
  region
having
  avg(emission)>(select AVG(emission) from Emissions);
--country with more than average emission
select
  Country_Name,
  avg(emission) avg_emission
from
  Emissions
group by
  Country_Name
having
  avg(emission)>(select AVG(emission) from Emissions)
order by 
	avg(emission) desc;
--seperate countries with more than average emission
create view Effect as
select
  Country_Name,
  case
    when avg(emission)>(select AVG(emission) from Emissions) then 'Adverse'
	else 'OK'
  end as Type
from
  Emissions
group by
  Country_Name;
--Count no of countries with more than average emission
select
  Type,
  count(*) as country_count
from
  Effect
group by
  Type;
--pivot table for emission table with 'adverse' or 'OK' type for each year
create view pivot_table as
select * from
(select
	Country_Name,
	Year,
	coalesce((case when avg(emission)>(select AVG(emission) from Emissions a where a.year=Year) then 1 else 0 end),0.5) as Status
from 
   Emissions
 group by
   Country_Name,
	Year) as Es
pivot(
  max(status)
  for year in ([1990],[1991],[1992],
[1993],[1994],[1995],[1996],[1997],[1998],
[1999],[2000],[2001],[2002],[2003],[2004]
,[2005],[2006],[2007],[2008],[2009],[2010],
[2011],[2012],[2013],[2014],[2015],[2016]
,[2017],[2018],[2019])) as pv;
-- % share of total emission of each country
select
  country_name,
  round(sum(emission)*100.0/(select sum(emission) from Emissions),2) as share
from
  Emissions
group by
  country_name
order by
  share desc;
-- top 10 country with most emission
with cte as(select
  country_name,
  round(sum(emission)*100.0/(select sum(emission) from Emissions),2) as share
from
  Emissions
group by
  country_name
)
select top 10 country_name from cte order by
  share desc;
-- top 10 country with least emission
with cte as(select
  country_name,
  round(sum(emission)*100.0/(select sum(emission) from Emissions),2) as share
from
  Emissions
group by
  country_name
)
select top 10 country_name from cte order by
  share ;
--differentiate whether a country is developed or developing order by total emissions in descending order
create view eco_development as
select
  b.country_name,
  case 
    when sum(emission)<(select avg(emission) from emissions ) then 'UnderDeveloped'
    when (coalesce((select a.emission from Emissions a where a.year=2018 and a.country_name=b.Country_Name),0)-coalesce((select avg(a.emission) from Emissions a where a.year<2018 and a.country_name=b.Country_Name),0))*100.0/(select AVG(a.emission) from Emissions a where a.year<2018 and a.country_name=b.Country_Name)>0 then 'Developing'
	when (coalesce((select a.emission from Emissions a where a.year=2018 and a.country_name=b.Country_Name),0)-coalesce((select AVG(a.emission) from Emissions a where a.year<2018 and a.country_name=b.Country_Name),0))*100.0/(select AVG(a.emission) from Emissions a where a.year<2018 and a.country_name=b.Country_Name)<0 then 'Developed'
  end as type
from 
  Emissions as b
group by
  b.Country_Name;
-- number of developed developing and under developd countries 
select type,count(*) from eco_development group by type;
