Athens Transit Data Visualization
================

This is the final component of the Athens Transit Data project, where I
will plot proposed solutions for residents under-served by the transit
system. First, we’ll load in our packages.

``` r
library(tidyverse)
```

    ## ── Attaching core tidyverse packages ──────────────────────── tidyverse 2.0.0 ──
    ## ✔ dplyr     1.1.4     ✔ readr     2.1.5
    ## ✔ forcats   1.0.0     ✔ stringr   1.5.1
    ## ✔ ggplot2   3.4.4     ✔ tibble    3.2.1
    ## ✔ lubridate 1.9.3     ✔ tidyr     1.3.1
    ## ✔ purrr     1.0.2     
    ## ── Conflicts ────────────────────────────────────────── tidyverse_conflicts() ──
    ## ✖ dplyr::filter() masks stats::filter()
    ## ✖ dplyr::lag()    masks stats::lag()
    ## ℹ Use the conflicted package (<http://conflicted.r-lib.org/>) to force all conflicts to become errors

``` r
library(sf)
```

    ## Linking to GEOS 3.13.0, GDAL 3.8.5, PROJ 9.5.1; sf_use_s2() is TRUE

``` r
library(geosphere)
```

Next, the data is loaded and preprocessed. Because the clustering
algorithm requires Cartesian coordinates, the latitude and longitude
values are projected onto a flat plane before applying k-means
clustering (which relies on Euclidean distance). This approximation is
appropriate because the study area is limited to Athens, where the
Earth’s curvature has a negligible impact on distance calculations.

``` r
# read in data
transit <- read.csv("./coord_data.csv")

# convert to geospatial object
transit_sf <- st_as_sf(transit, coords = c("DegreeX", "DegreeY"), crs = 4326)

# transformed to 2D plane/flat Cartesian coordinate system
points_projected <- st_transform(transit_sf, crs = 32616)

# numeric coordinate matrices
coords_matrix <- st_coordinates(points_projected)

# scale the transformed coordinates
scaled_coords <- scale(coords_matrix)
```

K-means clustering was applied to determine locations for eight new bus
stops, representing a realistic level of network expansion.

``` r
# k means clustering for 5 groups
set.seed(123)
kmeans_proj <- kmeans(scaled_coords, centers = 8, nstart = 25)

# assignment of data into clusters
transit$cluster <- as.factor(kmeans_proj$cluster)

# calculation of group means
coord_means <- transit %>%
  group_by(cluster) %>%
  summarise(
    mean_X = mean(DegreeX, na.rm = TRUE),
    mean_Y = mean(DegreeY, na.rm = TRUE)
  )

# plot clusters and their centers
ggplot(transit, aes(x = DegreeX, y = DegreeY, color = cluster)) +
  geom_point() +
  geom_point(data = coord_means, aes(x = mean_X, y = mean_Y), size = 2, shape = 2, color = "Black") +
  theme_minimal() +
  scale_color_discrete(guide = "none") +
  labs(
    title = "Eight clusters of Athenians underserved by public transit",
    y = "Latitude",
    x = "Longitude"
  ) +
  theme(plot.title = element_text(size = 10))
```

![](AthTransit_files/figure-gfm/unnamed-chunk-3-1.png)<!-- -->

To measure impact of the proposed bus stops, I will calculate the
distance from the addresses to the mean of the cluster (i.e., location
of the proposed bus stop) and a total of how many addresses are now
closer to a bus stop.

``` r
transit_joined <- left_join(transit, coord_means)
```

    ## Joining with `by = join_by(cluster)`

``` r
# calculate distance
dist_func_lisa <- function(x, y, x_mean, y_mean) {
  distance_to_new_stop <- (distHaversine(c(x, y), c(x_mean, y_mean)))/1000
  return(distance_to_new_stop)
}

transit_joined$new_distance <- mapply(dist_func_lisa, transit_joined$DegreeX, transit_joined$DegreeY, transit_joined$mean_X, transit_joined$mean_Y)

transit_joined$positive_result <-  transit_joined$new_distance < transit_joined$distance_to_stop_mi

summary(transit_joined$positive_result)
```

    ##    Mode   FALSE    TRUE 
    ## logical   40466    1432

``` r
avg_distance_reduced <- transit_joined %>%
  filter(positive_result = TRUE) %>%
  summarise(avg_distance_reduced = mean(distance_to_stop_mi - new_distance))

avg_distance_reduced
```

    ##   avg_distance_reduced
    ## 1            -1.424643

By adding just eight strategically placed bus stops, transit access
improved for 1,432 addresses, reducing the average distance to the
nearest bus stop by 1.4 miles.
