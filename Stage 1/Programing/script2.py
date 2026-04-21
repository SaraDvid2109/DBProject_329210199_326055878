# import os
# import psycopg2
# import json
# import random
# from datetime import datetime, timedelta
# from dotenv import load_dotenv
# from faker import Faker

# load_dotenv()
# fake = Faker()

# try:
#     conn = psycopg2.connect(
#         dbname=os.getenv("DB_NAME"),
#         user=os.getenv("DB_USER"),
#         password=os.getenv("DB_PASSWORD"),
#         host=os.getenv("DB_HOST"),
#         port=os.getenv("DB_PORT")
#     )
#     cur = conn.cursor()
#     print("Connected to database successfully!")

#     cur.execute("TRUNCATE TABLE order_items CASCADE;")
#     cur.execute("TRUNCATE TABLE stock_orders CASCADE;")

#     # שליפת נתונים קיימים
#     cur.execute("SELECT s_id FROM suppliers")
#     all_supplier_ids = [row[0] for row in cur.fetchall()]
#     brands = ['Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap']
#     supplier_to_brand = {s_id: brands[i % len(brands)] for i, s_id in enumerate(all_supplier_ids)}

#     today = datetime.now().date()
#     item_counter = 1

#     print("Generating 100 orders with logical discounts and size curves...")

#     for o_id in range(1, 101):
#         s_id = random.choice(all_supplier_ids)
#         brand = supplier_to_brand[s_id]
        
#         # תאריכים וסטטוס (כפי שעשינו קודם)
#         order_date = fake.date_between(start_date='-180d', end_date='today')
#         lead_time = random.randint(2, 12)
#         expected_delivery = order_date + timedelta(days=lead_time)
#         status = random.choices(['Delivered', 'Shipped', 'Pending'], weights=[70, 15, 15])[0] if expected_delivery < today else random.choice(['Shipped', 'Pending'])

#         cur.execute(
#             "INSERT INTO stock_orders (order_id, order_date, order_status, expected_delivery, s_id, total_amount, total_items_count) VALUES (%s, %s, %s, %s, %s, 0, 0)",
#             (o_id, order_date, status, expected_delivery, s_id)
#         )

#         # בחירת מוצרים להזמנה
#         cur.execute("SELECT p_id, p_price FROM products WHERE p_brand = %s LIMIT 5", (brand,))
#         brand_products = cur.fetchall()

#         order_total_price = 0
#         order_total_items = 0

#         for p_id, p_price in brand_products:
#             # --- לוגיקת הנחה ברמת המוצר (Product Level Discount) ---
#             rand_val = random.random()
#             if rand_val < 0.70:
#                 discount = 0  # 70% ללא הנחה
#             elif rand_val < 0.90:
#                 discount = random.randint(5, 15)  # 20% הנחת כמות/סטנדרט
#             else:
#                 discount = random.randint(20, 40) # 10% הנחת חיסול/מבצע

#             # שליפת כל המידות והצבעים של הדגם
#             cur.execute("SELECT v_id, v_size FROM product_variants WHERE p_id = %s", (p_id,))
#             variants = cur.fetchall()
            
#             num_series = random.randint(2, 8)
#             for v_id, v_size in variants:
#                 qty = num_series * (3 if v_size in ['M', 'L'] else 1)
#                 unit_cost = float(p_price) * 0.55
                
#                 # חישוב שורה עם הנחה
#                 line_total = (qty * unit_cost) * (1 - (discount / 100))
#                 order_total_price += line_total
#                 order_total_items += qty

#                 cur.execute(
#                     """INSERT INTO order_items (item_id, unit_cost, quantity, discount_percent, item_remarks, order_id, v_id) 
#                        VALUES (%s, %s, %s, %s, %s, %s, %s)""",
#                     (item_counter, round(unit_cost, 2), qty, discount, json.dumps({"brand": brand}), o_id, v_id)
#                 )
#                 item_counter += 1

#         # עדכון הסכומים ב-Stock Orders
#         cur.execute(
#             "UPDATE stock_orders SET total_amount = %s, total_items_count = %s WHERE order_id = %s",
#             (round(order_total_price, 2), order_total_items, o_id)
#         )

#     conn.commit()
#     print(f"✅ Finished! Populated orders with consistent product-level discounts.")

# except Exception as e:
#     print(f"❌ Error: {e}")
# finally:
#     if conn:
#         cur.close(); conn.close()



import os
import psycopg2
import random
from datetime import datetime, timedelta
from dotenv import load_dotenv

load_dotenv()

try:
    conn = psycopg2.connect(
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT")
    )
    cur = conn.cursor()
    print("Populating Orders and Items (Target: 20,000+ items)...")

    cur.execute("TRUNCATE TABLE order_items CASCADE; TRUNCATE TABLE stock_orders CASCADE;")

    cur.execute("SELECT s_id FROM suppliers")
    all_suppliers = [row[0] for row in cur.fetchall()]
    # מותגים שתואמים בדיוק ל-Constraint בטבלת PRODUCTS
    ALLOWED_BRANDS = ['Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap']
    supplier_to_brand = {s_id: ALLOWED_BRANDS[i % len(ALLOWED_BRANDS)] for i, s_id in enumerate(all_suppliers)}

    item_id_counter = 1
    
    for o_id in range(1, 601): # הגדלתי מעט את כמות ההזמנות כדי להבטיח נפח
        s_id = random.choice(all_suppliers)
        brand = supplier_to_brand[s_id]
        
        order_date = datetime.now().date() - timedelta(days=random.randint(1, 180))
        # אילוץ check_dates: תאריך אספקה חייב להיות אחרי או שווה לתאריך הזמנה
        expected = order_date + timedelta(days=random.randint(0, 14))
        
        # סטטוס מתוך הרשימה המותרת
        status = random.choice(['Pending', 'Shipped', 'Delivered'])

        cur.execute(
            """INSERT INTO stock_orders (order_id, order_date, order_status, expected_delivery, s_id, total_amount, total_items_count) 
               VALUES (%s, %s, %s, %s, %s, 0, 0)""",
            (o_id, order_date, status, expected, s_id)
        )

        cur.execute("SELECT p_id, p_price FROM products WHERE p_brand = %s LIMIT 8", (brand,))
        brand_products = cur.fetchall()

        for p_id, p_price in brand_products:
            # אילוץ discount_percent: עד 40%
            discount = random.choices([0, 5, 10, 20, 40], weights=[60, 15, 10, 10, 5])[0]
            
            cur.execute("SELECT v_id FROM product_variants WHERE p_id = %s", (p_id,))
            variants = [v[0] for v in cur.fetchall()]

            for v_id in variants:
                cur.execute(
                    """INSERT INTO order_items (item_id, unit_cost, quantity, discount_percent, order_id, v_id) 
                       VALUES (%s, %s, %s, %s, %s, %s)""",
                    (item_id_counter, float(p_price) * 0.6, random.randint(5, 50), discount, o_id, v_id)
                )
                item_id_counter += 1

    conn.commit()
    print(f"✅ Generated {item_id_counter - 1} order items successfully.")

except Exception as e:
    print(f"❌ Error: {e}")
finally:
    if conn:
        cur.close(); conn.close()