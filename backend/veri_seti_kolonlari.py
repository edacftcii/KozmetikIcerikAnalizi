import pandas as pd

products = pd.read_csv("data/products.csv")
chemicals = pd.read_csv("data/chemicals.csv")

print("PRODUCTS COLUMNS:")
print(products.columns)

print("\nCHEMICALS COLUMNS:")
print(chemicals.columns)
