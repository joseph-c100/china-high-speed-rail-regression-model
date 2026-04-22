install.packages("sf")
install.packages("spdep")
install.packages("tidyverse")
install.packages("car")


library(sf)
library(spdep)
library(tidyverse)
library(spatialreg)
library(car)

#TO DO
#model with just log pop
#model with log pop + log distance to rrw
#model reports and spatial auto of residuals
#model shows residuals have spatial dependence
#create spatial weights matrix


china_railway <- st_read("source-data/combined_annual_avg_clean.geojson")
china_railway_log <- china_railway %>%
  mutate(
    log_pop = log(`X_mean` + 1),
    log_hsr_distance = log(distance_to_hsr_km + 1),
    log_rrw_distance = log(distance_to_rrw_km + 1)
  )
#create unique id column
china_railway_log <- china_railway_log %>%
  distinct(ogc_fid, year, .keep_all = TRUE) %>%
  mutate(unique_id = paste(ogc_fid, year, sep = "_"))

china_railway_2019 <- china_railway_log %>%
  filter(year == 2019)

st_write(china_railway_log, "source-data/china_railway_log.geojson", delete_dsn = TRUE)
st_write(china_railway_2019, "source-data/china_railway_log_2019.geojson", delete_dsn = TRUE)



pop_hsr_cor <- cor(china_railway_2019$log_pop, china_railway_2019$log_hsr_distance)
pop_hsr_cor_test <- cor.test(china_railway_2019$log_pop, china_railway_2019$log_hsr_distance)

china_railway_pop_only_mod <- lm(log_hsr_distance ~ log_pop, data=china_railway_2019)
china_railway_pop_and_rrw_mod <- lm(log_hsr_distance ~ log_pop + log_rrw_distance, data=china_railway_2019)


#PLOT Spatial auto for residual in pop and rrw distance model
china_poprrw_mod_residuals <- china_railway_2019 %>%
  mutate(residuals = residuals(china_railway_pop_and_rrw_mod))

breaks <- quantile(china_poprrw_mod_residuals$residuals, 
                   probs = c(0, 0.25, 0.5, 0.75, 1), 
                   na.rm = TRUE)

ggplot() +
  geom_sf(data = china_poprrw_mod_residuals, 
          aes(fill = residuals), 
          color = NA) +
  scale_fill_gradientn(
    colors = c("darkred", "red", "white", "lightblue", "darkblue"),
    values = scales::rescale(breaks),
    limits = range(china_poprrw_mod_residuals$residuals, na.rm = TRUE),
    name = "Residuals"
  ) +
  theme_void() +
  labs(title = "Spatial Distribution of OLS Residuals 2019")


# K-nearest neighbour weights matrix
coords <- st_coordinates(st_centroid(china_railway_2019))
nb <- knn2nb(knearneigh(coords, k = 8))
w <- nb2listw(nb, style = "W")

#spatial lag model using weights matrix
model_spatial_lag <- lagsarlm(log_hsr_distance ~ log_pop + log_rrw_distance,
                              data = china_railway_2019 %>% st_drop_geometry(),
                              listw = w)

model_spatial_error <- errorsarlm(log_hsr_distance ~ log_pop + log_rrw_distance,
                                  data = china_railway_2019 %>% st_drop_geometry(),
                                  listw = w)

#moran's i for model
ols_model_residual_moran <- moran.test(residuals(china_railway_pop_and_rrw_mod), w, zero.policy = TRUE)
splag_residual_moran <- moran.test(residuals(model_spatial_lag), w, zero.policy = TRUE)
sperr_residual_moran <- moran.test(residuals(model_spatial_error), w, zero.policy = TRUE)




# Second order contiguity
nb2 <- knn2nb(knearneigh(coords, k = 16))  # 16 neighbours approximates second order queen
w2 <- nb2listw(nb2, style = "W")

# Rerun spatial models with second order weights
model_lag_2nd <- lagsarlm(log_hsr_distance ~ log_pop + log_rrw_distance,
                          data = china_railway_2019 %>% st_drop_geometry(),
                          listw = w2)

summary(model_lag_2nd)

#lower AIC the better - spatial error the best
AIC(china_railway_pop_only_mod)
AIC(china_railway_pop_and_rrw_mod)
AIC(model_spatial_lag)
AIC(model_spatial_error)
AIC(model_lag_2nd)

#PLOT Spatial auto for residual in pop and rrw distance model
china_spatial_error_residuals <- china_railway_2019 %>%
  mutate(residuals = residuals(model_spatial_error))

breaks <- quantile(china_spatial_error_residuals$residuals, 
                   probs = c(0, 0.25, 0.5, 0.75, 1), 
                   na.rm = TRUE)

ggplot() +
  geom_sf(data = china_spatial_error_residuals, 
          aes(fill = residuals), 
          color = NA) +
  scale_fill_gradientn(
    colors = c("darkred", "red", "white", "lightblue", "darkblue"),
    values = scales::rescale(breaks),
    limits = range(china_spatial_error_residuals$residuals, na.rm = TRUE),
    name = "Residuals"
  ) +
  theme_void() +
  labs(title = "Spatial Distribution of Spatial Error Model Residuals 2019")


#Cross validation
predicted_values <- predict(model_spatial_error, china_railway_2019)

actual_values <- china_railway_2019$log_hsr_distance

rmse_spatial_error <- sqrt(mean((actual_values - predicted_values)^2))
rmse_spatial_error
plot(actual_values, predicted_values, 
     xlab = "Actual", 
     ylab = "Predicted",
     main = "Actual vs Predicted Values - Spatial Error Model",
     pch = 16,
     col = rgb(0, 0, 0, alpha = 0.2))
abline(0, 1, col = "red", lwd = 2)






