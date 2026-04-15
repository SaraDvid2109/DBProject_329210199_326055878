# import os
# import psycopg2
# import json
# import random
# from dotenv import load_dotenv
# from faker import Faker

# load_dotenv()
# fake = Faker()

# # הגדרות בסיסיות
# adjectives = ['Vintage', 'Slim-Fit', 'Oversized', 'Classic', 'Organic', 'Urban', 'Premium', 'Summer', 'Boho', 'Sporty']
# brands = ['Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap']
# color_palette = ['Black', 'White', 'Navy Blue', 'Charcoal Grey', 'Forest Green', 'Burgundy', 'Beige', 'Royal Blue']

# # מיפוי קטגוריות ל-IDs (לפי מה שהגדרת ב-SQL)
# category_mapping = {
#     'T-Shirt': [1], 'Jeans': [2], 'Dress': [3], 'Jacket': [4], 'Coat': [4],
#     'Activewear': [5], 'Swimwear': [6], 'Underwear': [7], 'Shoes': [8],
#     'Socks': [9], 'Accessories': [9], 'Suit': [10], 'Skirt': [11],
#     'Sweater': [12], 'Knitwear': [12], 'Sleepwear': [13], 'Bag': [14], 'Jewelry': [15]
# }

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

#     # ניקוי טבלאות (לפי סדר קשרים)
#     cur.execute("TRUNCATE TABLE order_items CASCADE;")
#     cur.execute("TRUNCATE TABLE stock_orders CASCADE;")
#     cur.execute("TRUNCATE TABLE product_variants CASCADE;")
#     cur.execute("TRUNCATE TABLE products CASCADE;")

#     # --- שלב 1: יצירת 500 מוצרים ---
#     print("Populating 500 products...")
#     for i in range(1, 501):
#         item_type = random.choice(list(category_mapping.keys()))
#         p_name = f"{random.choice(adjectives)} {item_type}"
#         c_id = random.choice(category_mapping[item_type])
        
#         # לוגיקת חומרים
#         if any(x in p_name for x in ['Swim', 'Active']):
#             mat = random.choice(['Nylon', 'Spandex'])
#         elif any(x in p_name for x in ['Coat', 'Sweater']):
#             mat = random.choice(['Wool', 'Cashmere'])
#         else:
#             mat = random.choice(['Cotton', 'Linen', 'Silk', 'Denim'])

#         description = {"material": mat, "season": random.choice(["Summer", "Winter", "All-Season"]), "care": "Standard wash"}
        
#         cur.execute(
#             "INSERT INTO products (p_id, p_name, p_brand, p_description, p_price, c_id) VALUES (%s, %s, %s, %s, %s, %s)",
#             (i, p_name, random.choice(brands), json.dumps(description), round(random.uniform(19.90, 850.00), 2), c_id)
#         )

#     # --- שלב 2: יצירת וריאציות עם הצמדה למחסן לפי קטגוריה (1:1) ---
#     print("Generating variants with Warehouse-Category Specialization...")
#     v_id_counter = 10000
    
#     cur.execute("SELECT p_id, p_name, c_id FROM products")
#     all_products = cur.fetchall()

#     for p_id, p_name, c_id in all_products:
#         # בגלל שיש לנו 15 מחסנים ו-15 קטגוריות, המחסן יהיה תואם ל-ID של הקטגוריה
#         # זה מבטיח שכל הנעליים (c_id=8) יהיו תמיד במחסן 8 (באר שבע לדוגמה)
#         target_warehouse = c_id 

#         selected_colors = random.sample(color_palette, 2)
        
#         # לוגיקת מידות וגזרות (נשמרת מהגרסה הקודמת)
#         if any(x in p_name for x in ['Bag', 'Jewelry', 'Accessories']):
#             sizes, body_cat, fit_type = ['OS'], 'One Size', 'One Size'
#         elif 'Shoes' in p_name:
#             rule = random.choice([('Infants', 16, 21), ('Kids', 22, 30), ('Women', 36, 41), ('Men', 40, 46)])
#             body_cat, sizes = rule[0], [str(s) for s in range(rule[1], rule[1] + 5)]
#             fit_type = random.choice(['Wide Fit', 'Standard Fit', 'Narrow Fit'])
#         else:
#             body_cat = random.choice(['Adults', 'Unisex', 'Maternity', 'Plus Size', 'Kids'])
#             if body_cat == 'Plus Size': sizes = ['L', 'XL', 'XXL']
#             elif body_cat == 'Kids': sizes = ['XXS', 'XS', 'S']
#             else: sizes = ['S', 'M', 'L', 'XL']
#             fit_type = random.choice(['Slim', 'Regular', 'Oversized'])

#         # הכנסת המטריצה למסד הנתונים
#         for color in selected_colors:
#             for size in sizes:
#                 cur.execute(
#                     """INSERT INTO product_variants (v_id, v_size, v_color, body_category, fit_type, 
#                        quantity_on_hand, last_date, p_id, w_id) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s)""",
#                     (v_id_counter, size, color, body_cat, fit_type, 
#                      random.randint(10, 100), fake.date_this_year(), p_id, target_warehouse)
#                 )
#                 v_id_counter += 1

#     conn.commit()
#     print(f"✅ Finished! Matrix created. Each category is locked to its own Israeli warehouse.")

# except Exception as e:
#     print(f"❌ Error: {e}")
# finally:
#     if conn:
#         cur.close(); conn.close()



# גרסה משודרגת עם יותר וריאציות וצבעים, תוך שמירה על האילוץ של מחסן ייעודי לכל קטגוריה. הוספתי גם לוגיקה למידות כדי להגדיל את מספר הווריאציות בצורה משמעותית, והרחבתי את טווח הצבעים כדי להעשיר את המגוון. כעת אנחנו מכוונים ליצירת 20,000+ וריאציות, מה שיספק בסיס טוב לבדיקות עתידיות של המערכת.

import os
import psycopg2
import random
from dotenv import load_dotenv

load_dotenv()

# רשימת צבעים שתואמת בדיוק ל-Constraint check_colors
ALLOWED_COLORS = ['Black', 'White', 'Navy Blue', 'Charcoal Grey', 'Forest Green', 'Burgundy', 'Beige', 'Royal Blue']
# רשימת גזרות שתואמת בדיוק ל-Constraint check_fit_type
ALLOWED_FITS = ['Slim', 'Regular', 'Oversized', 'Wide Fit', 'Standard Fit', 'Narrow Fit', 'One Size']

try:
    conn = psycopg2.connect(
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT")
    )
    cur = conn.cursor()
    print("Populating Product Variants (Target: 20,000+)...")

    cur.execute("TRUNCATE TABLE product_variants CASCADE;")

    cur.execute("SELECT p_id, p_name, c_id FROM products")
    all_products = cur.fetchall()

    v_id_counter = 10000
    
    for p_id, p_name, c_id in all_products:
        # הגרלת צבעים מתוך הרשימה המותרת בלבד
        selected_colors = random.sample(ALLOWED_COLORS, 4)
        target_warehouse = c_id 

        # לוגיקת מידות וקטגוריות גוף (תואם ל-check_body_cat ו-check_size_logic)
        if any(x in p_name for x in ['Bag', 'Jewelry', 'Accessories']):
            sizes, body_cat = ['OS'], 'One Size'
            fit = 'One Size'
        elif 'Shoes' in p_name:
            # בחירה מתוך הערכים המותרים ב-body_category עבור נעליים
            rule = random.choice([('Infants', 16, 21), ('Kids', 22, 30), ('Women', 36, 41), ('Men', 40, 46)])
            body_cat, sizes = rule[0], [str(s) for s in range(rule[1], rule[1] + 8)]
            fit = 'Standard Fit'
        else:
            body_cat = random.choice(['Adults', 'Unisex', 'Maternity', 'Plus Size', 'Kids'])
            sizes = ['XXS', 'XS', 'S', 'M', 'L', 'XL', 'XXL']
            fit = random.choice(['Slim', 'Regular', 'Oversized'])

        for color in selected_colors:
            for size in sizes:
                cur.execute(
                    """INSERT INTO product_variants (v_id, v_size, v_color, body_category, fit_type, 
                       quantity_on_hand, last_date, p_id, w_id) VALUES (%s, %s, %s, %s, %s, %s, CURRENT_DATE, %s, %s)""",
                    (v_id_counter, size[:10], color, body_cat, fit, random.randint(10, 200), p_id, target_warehouse)
                )
                v_id_counter += 1

    conn.commit()
    print(f"✅ Created {v_id_counter - 10000} variants successfully.")

except Exception as e:
    print(f"❌ Error: {e}")
finally:
    if conn:
        cur.close(); conn.close()