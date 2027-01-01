# Customer Behavior Analysis: Olist Brazilian E-Commerce

An end-to-end data analysis project on customer behavior: data preparation in Python, analysis in SQL Server and visualization in Tableau.

## Dataset
[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) on Kaggle, covering orders from about 2016 to 2018. The raw files are not stored in this repository.

## Tech used
- **Python:** pandas, SQLAlchemy, pyodbc, Jupyter Notebook
- **Database:** Microsoft SQL Server (local) and SSMS

## Business questions
1. How do orders and revenue change over time?
2. On which days and hours do customers order most?
3. Which product categories sell most and earn most?
4. How do customers pay, and does order value differ by payment type?
5. Do larger purchases use more installments?
6. Which states have the most customers and the highest order value?
7. How many customers order again, and how soon?
8. How does late delivery affect review scores?
9. How does freight cost vary by state?
10. Which customer segments (RFM) bring in the most revenue?

## How to run and see the data
1. Clone this repository.
2. Download the dataset from Kaggle and unzip the CSVs into `data/`. (I also uploaded the dataset used here)
3. Install SQL Server (Express or Developer), SSMS and ODBC Driver 18 for SQL Server.
4. In SSMS, connect to your local server and run `CREATE DATABASE olist;`
5. Install the Python packages: `pip install pandas notebook sqlalchemy pyodbc`
6. Run `jupyter notebook`, open `olist_analysis.ipynb` and run all cells. If your server is not `localhost\SQLEXPRESS`, change it in the connection string.
7. In SSMS, refresh **Tables** under `olist`. To preview data: `SELECT TOP 10 * FROM olist.dbo.orders;`
8. Open `queries.sql`, run `USE olist;`, then run each query.

## Method notes
- Only delivered orders with a delivery date are analyzed.
- Revenue is item price and excludes freight.
- Payments and reviews are combined to one row per order. Orders with several payment types count under the largest.
- The first and last months of the data are sparse.
