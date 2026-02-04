import matplotlib.pyplot as plt
import pandas as pd

cars = pd.read_csv("/content/comparing_number_of_cars_per_year.csv")

plt.plot(cars["year_of_production"],cars["number_of_cars"])
plt.show