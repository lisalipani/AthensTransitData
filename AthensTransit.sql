/*
The following shows some SQL queries and data analysis of Athens transit bus stops and proximity to Athens addresses
*/

-- First, we'll start with some exploration to get an idea of what our dataset looks like:

select *
from addresses
limit 10;

select count(*)
from addresses;
-- there are 77,450 addresses in Athens

select round(avg (distance_to_stop_mi), 1) as distance
from addresses;
-- on average, an Athenian lives 0.4 miles from their closest bus stop

select round(max (distance_to_stop_mi), 1) as distance
from addresses;
-- and maximally, 4.8 miles

select round(count(*) * 100.0 / (select count(*) from addresses), 1) as pct_within_quarter_mile
from addresses
where distance_to_stop_mi <= 0.25;
-- And 60.9% of addresses are within a quarter of a mile, a short walk

select
	case
		when distance_to_stop_mi <= 0.25 then "short walk"
		when distance_to_stop_mi <= 1 then "medium walk"
		else 'long walk'
	end as walk_length,
	round(count(*) * 100.0 / (select count(*) from addresses), 1) as pct_walk_type
from addresses
group by walk_length;
-- We might also want to know percentages of other distances: 28.5% of addresses are a medium walk, and 10.6% of addresses are a long walk

select AddClass, round(avg (distance_to_stop_mi), 2) as distance
from addresses
group by AddClass
order by distance;
-- Those living in public housing have best access to transit, with the average distance being just 0.08 miles from a bus stop. However, those living in residential areas, duplexes, or mobile homes are further from a bus stop.

with distance_avg as (
	select
		FullStreetName,
		round(avg(distance_to_stop_mi), 1) as avg_walk
	from addresses
	group by FullStreetName
)
select
	FullStreetName,
	avg_walk,
	rank() over(order by avg_walk desc) as street_rank
from distance_avg;
-- Bob Godfrey Rd (which is way out in the county) is the worst street for bus access, and Sams Farm Rd, Shannondale Rd, and US 330 are all tied for second place).

select 
	DegreeX, 
	DegreeY,
	AddClass,
	FullAdd,
	closest_stop_name,
	closest_stop_coord,
	distance_to_stop_mi
from addresses
where AddClass = "MOBILE HOME" or AddClass = "DUPLEX" or AddClass = "RESIDENTIAL";
-- export to R for plotting

