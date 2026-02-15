import matplotlib.pyplot as plt
import pandas as pd

cars = pd.read_csv("/content/features.csv").sort_values("n_of_cars_per_feature", ascending = False)


plt.bar(cars["feature"],cars["n_of_cars_per_feature"])
plt.xticks(rotation=90, ha='center')
plt.tight_layout
plt.show