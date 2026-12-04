# AI-Assisted Database Fragmentation: PHF and DHF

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
