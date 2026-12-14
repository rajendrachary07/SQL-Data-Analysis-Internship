# Task 3: SQL for Data Analysis — E-commerce

## Objective
Use SQL to extract and analyze structured e-commerce data. This project demonstrates filtering, sorting, grouping, joins, subqueries, aggregate functions, views, indexes, and query-plan inspection.

## Tools
- SQLite 3.39+ (free) and DB Browser for SQLite (optional GUI)
- Python is not required to run the supplied database; it was used to prepare the sample data.

## Project structure
```text
Task_3_SQL_for_Data_Analysis/
├── data/                 # Source CSV files and selected query result CSVs
├── screenshots/          # Output screenshots for submission
├── sql/
│   └── task3_analysis.sql
├── ecommerce.db          # Ready-to-open SQLite database
└── README.md
```

## Dataset
A small, self-contained sample e-commerce dataset is included:
- `customers.csv` — customer details
- `products.csv` — product catalogue and stock
- `orders.csv` — order date, status and payment method
- `order_items.csv` — products, quantities and order prices

The sample data is synthetic and created for learning/demo purposes.

## How to run
### Option A — DB Browser for SQLite (beginner-friendly)
1. Install **DB Browser for SQLite** from https://sqlitebrowser.org/ (free).
2. Open the supplied `ecommerce.db` file.
3. Select the **Execute SQL** tab.
4. Open `sql/task3_analysis.sql` in a text editor and copy the full script into the SQL editor.
5. Click **Execute all**. The script recreates the tables, inserts the sample data, runs the analysis, creates a view and adds indexes.
6. Review each result grid. Use **Write Changes** if prompted.

**Important:** The script starts by dropping and recreating the project tables. Run it only against this practice project database, not a database containing your own data.

### Option B — SQLite command line
If SQLite is installed, open a terminal in this project folder and run:
```bash
sqlite3 task3_output.db < sql/task3_analysis.sql
```
This creates a fresh database named `task3_output.db` and executes the complete project. To inspect it:
```bash
sqlite3 task3_output.db
.tables
SELECT * FROM customers;
```

## Analysis performed
1. `SELECT` — view records.
2. `WHERE` — filter Hyderabad customers.
3. `ORDER BY` — sort products by price.
4. `GROUP BY`, `SUM`, `AVG` — compare category revenue and average selling price.
5. `INNER JOIN` — connect orders with customer names.
6. `LEFT JOIN` — count orders per customer, retaining customers with zero orders.
7. `RIGHT JOIN` — demonstrate right-side preservation (SQLite 3.39+).
8. Subquery — find products priced above the average product price.
9. Nested aggregation — calculate average revenue per customer.
10. View — create a reusable customer revenue summary.
11. Indexes — support common join/filter columns.
12. `EXPLAIN QUERY PLAN` — inspect query execution strategy.
13. `COALESCE` — demonstrate NULL handling.

## Sample findings
- Revenue analysis excludes cancelled orders.
- Category revenue is calculated as `quantity × unit_price`.
- Customers with no orders remain visible in the LEFT JOIN analysis.
- The customer revenue view returns one row per customer.

## Deliverables
- SQL script: `sql/task3_analysis.sql`
- Ready-to-open database: `ecommerce.db`
- Source data and selected result CSVs: `data/`
- Output screenshots: `screenshots/`

## Notes
This is a demonstration dataset, not a real company's customer or sales data. For production use, validate data types, business rules, privacy, and indexes against the actual workload.
