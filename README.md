# Distributed-Database-Systems

## 1. Project Overview

This practical implementation demonstrates how an AI tool (ChatGPT) can assist in designing, generating, and evaluating database fragmentation in a relational database.

The implementation uses the Store Database dataset and demonstrates two fragmentation techniques:

- **Primary Horizontal Fragmentation (PHF)** applied to the `orders` table.
- **Derived Horizontal Fragmentation (DHF)** applied to the `order_items` table.

ChatGPT was used to assist with fragmentation design, SQL generation, explanation, and validation query generation. The SQL statements were executed and evaluated using DB Browser for SQLite.

---

## 2. Dataset

The implementation uses the Store Database dataset from DataBrighten.

**Dataset source:** https://databrighten.com/datasets/store-database/

The database contains the following relational tables:

| Table | Description |
|---|---|
| `customers` | Customer information |
| `products` | Product information |
| `orders` | Customer order records |
| `order_items` | Individual items associated with orders |

### Database Relationships

- `customers.customer_id` → `orders.customer_id`
- `orders.order_id` → `order_items.order_id`
- `products.product_id` → `order_items.product_id`

---

## 3. Requirements

To run this implementation, you need:

- **DB Browser for SQLite:** https://sqlitebrowser.org/
- The Store Database SQLite database file downloaded from DataBrighten.
- The SQL scripts provided for the PHF and DHF implementation.

No Python installation or additional database server is required.

---

## 4. Sample Inputs and Fragmentation Predicates

The implementation uses the `status` attribute of the `orders` table as the fragmentation criterion.

### Primary Horizontal Fragmentation

The orders table is divided into three logical fragments.

| Fragment | Fragmentation condition |
|---|---|
| `orders_1` | `status = 'Delivered'` |
| `orders_2` | `status IN ('Shipped', 'Processing')` |
| `orders_3` | `status IN ('Cancelled', 'Returned')` |

These predicates are the sample inputs used for the PHF implementation.

> **Note:** Verify that these status values exist in the downloaded dataset before executing the SQL scripts.

### Derived Horizontal Fragmentation

The `order_items` table is fragmented based on the existing fragmentation of the `orders` table.

| Fragment | Derived from |
|---|---|
| `order_items_1` | `orders_1` |
| `order_items_2` | `orders_2` |
| `order_items_3` | `orders_3` |

The `order_id` relationship is used to determine which order-item records belong to each fragment.

---

## 5. How to Run the Implementation

### Step 1: Open the Database

1. Launch DB Browser for SQLite.
2. Click **Open Database**.
3. Select the downloaded Store Database SQLite file.
4. Confirm that the original tables are available.

### Step 2: Examine the Original Database

1. Select the **Browse Data** tab.
2. Select the `orders` table.
3. Review the order records and the `status` attribute.
4. Select the `order_items` table.
5. Review the `order_id` values and their relationship to the orders table.

### Step 3: Run Primary Horizontal Fragmentation

1. Open the **Execute SQL** tab.
2. Copy the PHF SQL script into the SQL editor.
3. Execute the SQL statements.
4. Confirm that the following fragment tables have been created:

   - `orders_1`
   - `orders_2`
   - `orders_3`

5. Use the Browse Data tab to inspect the created fragments.

### Step 4: Run Derived Horizontal Fragmentation

1. Ensure the PHF fragment tables exist.
2. Open the Execute SQL tab.
3. Copy the DHF SQL script into the SQL editor.
4. Execute the SQL statements.
5. Confirm that the following fragment tables have been created:

   - `order_items_1`
   - `order_items_2`
   - `order_items_3`

6. Use the Browse Data tab to inspect the derived fragments.

### Step 5: Run the Validation Queries

Execute the validation queries included in the SQL scripts.

The validation process checks:

- **Completeness:** Whether all original records are assigned to the fragments.
- **Disjointness:** Whether records are duplicated across fragments.
- **Reconstruction:** Whether the original relation can be recovered by combining the fragments.
- **Referential consistency:** Whether order-item records reference valid orders.

---

## 6. Expected Results

After successful execution, the database should contain the original tables and the newly created fragment tables.

### PHF Output

- `orders_1`
- `orders_2`
- `orders_3`

### DHF Output

- `order_items_1`
- `order_items_2`
- `order_items_3`

The records in the fragment tables should be organized according to the selected fragmentation predicates and their parent-child relationships.

The validation queries should confirm that the fragmentation satisfies the applicable correctness conditions, provided the predicates cover all original records and the source data has valid relationships.

Actual fragment record counts depend on the contents of the downloaded database.

