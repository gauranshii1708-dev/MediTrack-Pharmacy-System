import streamlit as st
import mysql.connector
import pandas as pd
from datetime import date, timedelta

# ---------------- PAGE CONFIGURATION ----------------
st.set_page_config(page_title="MediTrack", page_icon="💊", layout="wide")
st.title("💊 MediTrack")
st.subheader("Pharmacy Management System")

# ---------------- SIDEBAR ----------------
st.sidebar.title("Navigation")
menu = st.sidebar.selectbox(
    "Select an Option",
    ["Home", "View Medicines", "View Customers", "View Suppliers", "View Stock", "View Sales"]
)
st.sidebar.title("Database Connection")
password = st.sidebar.text_input("Enter MySQL Password", type="password")

# ---------------- DATABASE HELPERS ----------------
def fetch_dataframe(cursor, query):
    cursor.execute(query)
    rows = cursor.fetchall()
    columns = [item[0] for item in cursor.description] if cursor.description else []
    return pd.DataFrame(rows, columns=columns)


def get_count(cursor, table_name):
    cursor.execute(f"SELECT COUNT(*) FROM `{table_name}`")
    result = cursor.fetchone()
    return result[0] if result else 0
def create_sale(mydb, customer_id, batch_id, quantity, payment_method):
    if quantity <= 0:
        raise ValueError("Quantity must be greater than zero.")

    cursor = mydb.cursor()

    try:
        mydb.start_transaction()

        cursor.execute("""
            SELECT quantity, expiry_date
            FROM Stock_Batches
            WHERE batch_id = %s
            FOR UPDATE
        """, (batch_id,))

        batch = cursor.fetchone()

        if batch is None:
            raise ValueError("Selected stock batch does not exist.")

        available_stock, expiry_date = batch

        if available_stock < quantity:
            raise ValueError("Insufficient stock available.")

        if expiry_date is not None and expiry_date < date.today():
            raise ValueError("Medicine batch has expired.")

        cursor.execute("""
            SELECT m.price
            FROM Stock_Batches sb
            JOIN Medicines m ON sb.medicine_id = m.medicine_id
            WHERE sb.batch_id = %s
        """, (batch_id,))

        price = cursor.fetchone()[0]

        cursor.execute("""
            INSERT INTO Sales
            (customer_id, sale_date, payment_method)
            VALUES (%s, %s, %s)
        """, (customer_id, date.today(), payment_method))

        sale_id = cursor.lastrowid

        cursor.execute("""
            INSERT INTO Sale_Items
            (sale_id, batch_id, quantity, unit_price)
            VALUES (%s, %s, %s, %s)
        """, (sale_id, batch_id, quantity, price))

        cursor.execute("""
            UPDATE Stock_Batches
            SET quantity = quantity - %s
            WHERE batch_id = %s AND quantity >= %s
        """, (quantity, batch_id, quantity))

        if cursor.rowcount != 1:
            raise ValueError("Stock update failed. Please try again.")

        mydb.commit()
        return sale_id, float(price) * quantity

    except Exception:
        mydb.rollback()
        raise

    finally:
        cursor.close()


def find_column(dataframe, possible_names):
    """Find a column without depending on uppercase/lowercase spelling."""
    lookup = {str(column).strip().lower(): column for column in dataframe.columns}
    for name in possible_names:
        if name in lookup:
            return lookup[name]
    return None


def get_stock_alerts(stock_df):
    """Build expiry and low-stock alerts from Stock_Batches columns."""
    expiry_col = find_column(stock_df, ["expiry_date", "expiry", "exp_date", "expiration_date"])
    quantity_col = find_column(stock_df, [
        "quantity", "stock_quantity", "available_quantity", "quantity_available",
        "current_stock", "stock", "qty", "batch_quantity"
    ])
    medicine_col = find_column(stock_df, ["medicine_name", "medicine_id", "med_id"])

    today = pd.Timestamp(date.today())
    expiry_alerts = pd.DataFrame()
    low_stock_alerts = pd.DataFrame()
    out_of_stock_alerts = pd.DataFrame()

    if expiry_col:
        dates = pd.to_datetime(stock_df[expiry_col], errors="coerce").dt.normalize()
        expired_mask = dates < today
        soon_mask = (dates >= today) & (dates <= today + pd.Timedelta(days=30))
        expiry_alerts = stock_df.loc[expired_mask | soon_mask].copy()
        if not expiry_alerts.empty:
            expiry_alerts["Alert"] = [
                "EXPIRED" if pd.notna(value) and value < today else "Expires within 30 days"
                for value in dates.loc[expiry_alerts.index]
            ]

    if quantity_col:
        quantities = pd.to_numeric(stock_df[quantity_col], errors="coerce").fillna(0)
        # If batches belong to the same medicine, check the combined quantity.
        if medicine_col:
            totals = quantities.groupby(stock_df[medicine_col]).transform("sum")
            out_mask = totals <= 0
            low_mask = (totals > 0) & (totals <= 10)
            low_stock_alerts = stock_df.loc[low_mask].copy()
            out_of_stock_alerts = stock_df.loc[out_mask].copy()
            if not low_stock_alerts.empty:
                low_stock_alerts["Total Medicine Stock"] = totals.loc[low_stock_alerts.index]
            if not out_of_stock_alerts.empty:
                out_of_stock_alerts["Total Medicine Stock"] = totals.loc[out_of_stock_alerts.index]
            # Show one row per medicine in alert lists.
            if not low_stock_alerts.empty:
                low_stock_alerts = low_stock_alerts.drop_duplicates(subset=[medicine_col])
            if not out_of_stock_alerts.empty:
                out_of_stock_alerts = out_of_stock_alerts.drop_duplicates(subset=[medicine_col])
        else:
            out_of_stock_alerts = stock_df.loc[quantities <= 0].copy()
            low_stock_alerts = stock_df.loc[(quantities > 0) & (quantities <= 10)].copy()

    return expiry_alerts, low_stock_alerts, out_of_stock_alerts, expiry_col, quantity_col


def show_alerts(cursor, show_tables=True):
    """Show alerts on the dashboard and explain missing schema fields."""
    try:
        stock_df = fetch_dataframe(cursor, "SELECT * FROM Stock_Batches")
        if stock_df.empty:
            st.info("No stock batches available, so expiry and stock alerts cannot be generated yet.")
            return

        expired_or_soon, low_stock, out_of_stock, expiry_col, quantity_col = get_stock_alerts(stock_df)
        st.subheader("🔔 Inventory Alerts")

        if not expiry_col:
            st.warning("Expiry alert is not available: Stock_Batches table mein expiry_date (ya expiry) column nahi mila.")
        elif not expired_or_soon.empty:
            st.error(f"{sum(expired_or_soon['Alert'] == 'EXPIRED')} expired batch(es) found.")
            st.warning(f"{sum(expired_or_soon['Alert'] == 'Expires within 30 days')} batch(es) expire within 30 days.")
            if show_tables:
                st.dataframe(expired_or_soon, use_container_width=True)
        else:
            st.success("No expired medicines or medicines expiring within 30 days.")

        if not quantity_col:
            st.warning("Low-stock alert is not available: Stock_Batches table mein quantity/stock column nahi mila.")
        else:
            if not out_of_stock.empty:
                st.error(f"{len(out_of_stock)} medicine(s) are OUT OF STOCK.")
                if show_tables:
                    st.dataframe(out_of_stock, use_container_width=True)
            if not low_stock.empty:
                st.warning(f"{len(low_stock)} medicine(s) have LOW STOCK (10 or less). Please reorder.")
                if show_tables:
                    st.dataframe(low_stock, use_container_width=True)
            if out_of_stock.empty and low_stock.empty:
                st.success("Stock levels are healthy. No low-stock alerts.")
    except mysql.connector.Error as e:
        st.warning("Inventory alerts could not be loaded. Please check the Stock_Batches table.")
        st.code(str(e))


if not password:
    st.info("Please enter your MySQL password in the sidebar.")
else:
    
    mydb = None
    cursor = None
    try:
        mydb = mysql.connector.connect(
            host=st.secrets["connections"]["mysql"]["host"],
            port=int(st.secrets["connections"]["mysql"]["port"]),
            user=st.secrets["connections"]["mysql"]["username"],
            password=st.secrets["connections"]["mysql"]["password"],
            database=st.secrets["connections"]["mysql"]["database"],
            ssl_verify_cert=False
        )

        if mydb.is_connected():
            st.sidebar.success("Database Connected Successfully!")
            cursor = mydb.cursor()


            # ---------------- HOME DASHBOARD ----------------
            if menu == "Home":
                st.header("🏠 Pharmacy Dashboard")
                try:
                    total_medicines = get_count(cursor, "Medicines")
                    total_customers = get_count(cursor, "Customers")
                    total_batches = get_count(cursor, "Stock_Batches")
                    total_sales = get_count(cursor, "Sales")

                    col1, col2, col3, col4 = st.columns(4)
                    col1.metric("Total Medicines", total_medicines)
                    col2.metric("Total Customers", total_customers)
                    col3.metric("Stock Batches", total_batches)
                    col4.metric("Total Sales", total_sales)
                    st.success("Dashboard loaded successfully.")
                    show_alerts(cursor)
                except mysql.connector.Error as e:
                    st.error("Dashboard data could not be loaded. Please check that all required tables exist.")
                    st.code(str(e))

            # ---------------- MEDICINES ----------------
            elif menu == "View Medicines":
                st.header("💊 All Medicines")
                try:
                    df = fetch_dataframe(
                        cursor,
                        "SELECT medicine_id, medicine_name, category, price FROM Medicines"
                    )
                    if not df.empty:
                        st.dataframe(df, use_container_width=True)
                    else:
                        st.info("No medicines found.")
                    st.info(f"Total Medicines: {len(df)}")
                except mysql.connector.Error as e:
                    st.error("Could not load Medicines. Check the table and column names.")
                    st.code(str(e))

            # ---------------- CUSTOMERS ----------------
            elif menu == "View Customers":
                st.header("👥 Customer Management")
                try:
                    df = fetch_dataframe(cursor, "SELECT * FROM Customers")
                    if not df.empty:
                        st.dataframe(df, use_container_width=True)
                        st.success(f"Total Customers: {len(df)}")
                    else:
                        st.info("No customers found.")
                except mysql.connector.Error as e:
                    st.error("Could not load Customers. Check that the Customers table exists.")
                    st.code(str(e))

            # ---------------- SUPPLIERS ----------------
            elif menu == "View Suppliers":
                st.header("🏢 Supplier Management")
                try:
                    df = fetch_dataframe(cursor, "SELECT * FROM Suppliers")
                    if not df.empty:
                        st.dataframe(df, use_container_width=True)
                        st.success(f"Total Suppliers: {len(df)}")
                    else:
                        st.info("No suppliers found.")
                except mysql.connector.Error as e:
                    st.error("Could not load Suppliers. Check that the Suppliers table exists.")
                    st.code(str(e))

            # ---------------- STOCK ----------------
            elif menu == "View Stock":
                st.header("📦 Stock Management")
                try:
                    df = fetch_dataframe(cursor, "SELECT * FROM Stock_Batches")
                    if not df.empty:
                        st.dataframe(df, use_container_width=True)
                        st.success(f"Total Stock Batches: {len(df)}")
                        st.subheader("🔔 Stock & Expiry Alerts")
                        expired_or_soon, low_stock, out_of_stock, expiry_col, quantity_col = get_stock_alerts(df)
                        if not expiry_col:
                            st.warning("Expiry alert ke liye Stock_Batches table mein expiry_date column zaroori hai.")
                        elif expired_or_soon.empty:
                            st.success("No expired or soon-to-expire medicines.")
                        else:
                            st.dataframe(expired_or_soon, use_container_width=True)
                        if not quantity_col:
                            st.warning("Low-stock alert ke liye Stock_Batches table mein quantity column zaroori hai.")
                        else:
                            if not out_of_stock.empty:
                                st.error("OUT OF STOCK medicines")
                                st.dataframe(out_of_stock, use_container_width=True)
                            if not low_stock.empty:
                                st.warning("LOW STOCK medicines (10 or less)")
                                st.dataframe(low_stock, use_container_width=True)
                            if out_of_stock.empty and low_stock.empty:
                                st.success("No low-stock medicines.")
                    else:
                        st.info("No stock batches found.")
                except mysql.connector.Error as e:
                    st.error("Could not load Stock_Batches. Check that the table exists.")
                    st.code(str(e))

        # ---------------- SALES ----------------
            elif menu == "View Sales":
                st.header("💰 Sales Management")

                try:
                    st.subheader("Create New Sale")

                    cursor.execute("""
                        SELECT customer_id, customer_name
                        FROM Customers
                        ORDER BY customer_name
                    """)
                    customers = cursor.fetchall()

                    cursor.execute("""
                        SELECT
                            sb.batch_id,
                            m.medicine_name,
                            sb.batch_no,
                            sb.quantity,
                            sb.expiry_date,
                            m.price
                        FROM Stock_Batches sb
                        JOIN Medicines m
                            ON sb.medicine_id = m.medicine_id
                        WHERE sb.quantity > 0
                        ORDER BY m.medicine_name
                    """)
                    batches = cursor.fetchall()

                    if not customers:
                        st.warning("Please add a customer first.")

                    elif not batches:
                        st.warning("No available stock batches.")

                    else:
                        customer_options = {
                            f"{name} (ID: {cid})": cid
                            for cid, name in customers
                        }

                        selected_customer = st.selectbox(
                            "Select Customer",
                            list(customer_options.keys())
                        )

                        batch_options = {
                            (
                                f"{medicine} | Batch: {batch_no} | "
                                f"Stock: {stock} | Price: ₹{price}"
                            ): batch_id
                            for batch_id, medicine, batch_no,
                            stock, expiry, price in batches
                        }

                        selected_batch = st.selectbox(
                            "Select Medicine Batch",
                            list(batch_options.keys())
                        )

                        quantity = st.number_input(
                            "Sale Quantity",
                            min_value=1,
                            step=1
                        )

                        payment_method = st.selectbox(
                            "Payment Method",
                            ["Cash", "UPI", "Card"]
                        )

                        if st.button("Complete Sale"):
                            try:
                                sale_id, total = create_sale(
                                    mydb,
                                    customer_options[selected_customer],
                                    batch_options[selected_batch],
                                    int(quantity),
                                    payment_method
                                )

                                st.success(
                                    f"Sale completed! Sale ID: {sale_id}"
                                )
                                st.success(f"Total Amount: ₹{total:.2f}")
                                st.info("Stock has been automatically reduced.")

                            except ValueError as e:
                                st.error(str(e))

                            except mysql.connector.Error as e:
                                st.error("Sale could not be completed.")
                                st.code(str(e))

                    st.divider()
                    st.subheader("Sales Records")

                    df = fetch_dataframe(
                        cursor,
                        "SELECT * FROM Sales ORDER BY sale_id DESC"
                    )

                    if not df.empty:
                        st.dataframe(df, use_container_width=True)
                        st.success(f"Total Sales Records: {len(df)}")
                    else:
                        st.info("No sales records found.")

                except mysql.connector.Error as e:
                    st.error("Sales section could not be loaded.")
                    st.code(str(e))

    except mysql.connector.Error as e:
        st.sidebar.error("Database Connection Failed!")
        st.error("Unable to connect to PharmacyDB. Check MySQL is running, the database exists, and your password is correct.")
        st.code(str(e))
    finally:
        if cursor is not None:
            cursor.close()
        if mydb is not None and mydb.is_connected():
            mydb.close()
