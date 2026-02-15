DROP TABLE IF EXISTS cars_raw;
DROP TABLE IF EXISTS cars;


-- downloading data from kaggle
CREATE TABLE cars_raw AS
    SELECT UNNEST(usedCars) AS carsdata
    FROM read_json("C:\Users\Bohdan\Desktop\usedCars.json", maximum_object_size = 200000000);
-- example of
SELECT * FROM cars_raw LIMIT 5;



CREATE OR REPLACE TABLE cars AS
SELECT
    CAST(carsdata->>'$.extraFeatures.AdRef#' AS INT) AS car_id,
    carsdata->>'$.brand.name' AS brand_name,
    carsdata->>'$.model' AS model,
    carsdata->>'$.itemCondition' AS condition,
    CAST(carsdata->>'$.modelDate' AS INT) AS year_of_production,
    CAST(REGEXP_REPLACE(carsdata->>'$.mileageFromOdometer', '[^0-9]','','g') AS INT) AS mileage_km,
    carsdata->>'$.fuelType' AS fuel_type,
    carsdata->>'$.image' AS image_link,
    carsdata->>'$.vehicleTransmission' AS transmission_type,
    carsdata->>'$.features[*]' AS features
FROM cars_raw;

SELECT COUNT(*) FROM cars;

-- lil filtering
DELETE FROM cars
WHERE brand_name IS NULL
    OR model IS NULL
    OR year_of_production IS NULL
    OR image_link IS NULL;

SELECT COUNT(*) FROM cars;


-- example of data
SELECT * FROM cars LIMIT 5;





-- comparing number of cars with certain features
WITH ftrs AS (
    SELECT
        UNNEST(features) AS feature
    FROM cars)
SELECT
    feature,
    COUNT(*) AS n_of_cars_per_feature
FROM ftrs
GROUP BY feature;

-- selecting top 3 cars by mileage per year
WITH ranks AS (
    SELECT
        year_of_production,
        mileage_km,
        DENSE_RANK() OVER(PARTITION BY year_of_production ORDER BY mileage_km DESC) AS mileage_rank_per_year
    FROM cars)
SELECT DISTINCT
    year_of_production,
    mileage_km,
    mileage_rank_per_year AS top_three_mialeges_p_y
FROM ranks
WHERE mileage_rank_per_year <= 3
ORDER BY year_of_production, mileage_rank_per_year;

-- comparing different car specs by transmission type
SELECT
    cars.transmission_type,
    MEAN(year_of_production),
    MEAN(mileage_km),
    AVG(CAST((fuel_type == 'Petrol') AS INT)) AS petrol_fuel,
    AVG(CAST((fuel_type == 'Diesel') AS INT)) AS diesel_fuel,
    AVG(CAST((fuel_type != 'Petrol' AND fuel_type != 'Diesel')  AS INT)) AS other_fuel
FROM cars
GROUP BY transmission_type;