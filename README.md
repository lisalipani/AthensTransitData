# Analysis of Athens Transit Access

## Executive Summary
This project evaluates how accessible Athens-Clarke County's public transit system is by calculating the walking distance from every residential address to its nearest bus stop. Using Python for geospatial processing, SQL for analysis, and R for plotting, I identified areas with limited transit access and developed recommendations for improving service.

## Business Problem
Does Athens Transit provide access to public transportation across all residential areas, and which areas would benefit most from additional bus stops?

## Methodology
1. Collected residential addresses and bus stop data (addresses.csv - not available due to file size, stops.csv)
2. Calculate closest bus stop to each Athens address using Python (GeospatialAthensTransit.ipynb)
3. Imported processed data into SQL
4. Used SQL code to analyze transit accessibility and transit data in general (AthensTransit.sql)
5. Exported SQL results to R for plotting and additional geospatial analysis (AthTransit.Rmd)

## Skills
Python: numpy, pandas, geospatial analysis\
SQL: filtering, sorting, aggregation, window functions, CTEs, case statements\
R: tidyverse, ggplot2, kmeans clustering, geospatial analysis, joins

## Results and Business Recommendation
Based on my findings:
1. On average, an Athenian lives 0.4 miles from their closest bus stop
2. The maximum distance from a bus stop is 4.8 miles
3. 60.9% of addresses are within a quarter of a mile
4. 28.5% of addresses are within one mile
5. Athenians living in public housing have the best access to public transit; the average distance is 0.08 miles from a bus stop
6. Athenians living in duplexes, residential areas, and in mobile homes are, on average, approximately 0.5 miles away from public transit.
7. If we add 8 bus stops, 1429 addresses would be closer to a bus stop, and the distance would decrease by 1.4 miles on average.

## Next Steps
1. Add walking distance rather than "as the crow flies" distance (unobtainable in this dataset due to API constraints).
2. Public survey and demographic data (e.g., vehicle ownership) on where public transit is most needed
3. Determination of feasibility of bus stop locations; where our k means clusters' centers fell may not be a feasible bus stop area.
