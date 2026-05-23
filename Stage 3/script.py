import os
import psycopg2
import random
import json
from datetime import datetime, timedelta
from dotenv import load_dotenv

# טעינת משתני סביבה
load_dotenv()

# ==========================================
# קבועים והגדרות בסיס
# ==========================================
ALLOWED_COLORS = ['Black', 'White', 'Navy Blue', 'Charcoal Grey', 'Forest Green', 'Burgundy', 'Beige', 'Royal Blue']

# רשימה מורחבת של 15 שמות תיקים ייחודיים (חח"ע)
UNIQUE_BAG_NAMES = [
    'Crossbody Bag',        # תיק צד 1
    'Backpack',             # תיק גב 2
    'Evening Bag',          # תיק ערב 3
    'Sports Bag',           # תיק ספורט 4
    'Tote Bag',             # תיק קניות 5
    'Laptop Bag',           # תיק מחשב 6
    'Duffle Bag',           # צ'ימידן 7
    'Messenger Bag',        # תיק דוור 8
    'Bucket Bag',           # תיק דלי 9
    'Satchel Bag',          # תיק ילקוט 10
    'Hobo Bag',             # תיק כתף רך 11
    'Clutch Bag',           # קלאצ' 12
    'Belt Bag',             # פאוץ' / תיק חגורה 13
    'Shopper Bag',          # תיק שוק 14
    'Travel Weekender'      # תיק סופ"ש 15
]

MATERIAL_SUPPLIERS = [901, 902, 903, 904]

try:
    # התחברות למסד הנתונים
    conn = psycopg2.connect(
        dbname=os.getenv("DB_NAME"),
        user=os.getenv("DB_USER"),
        password=os.getenv("DB_PASSWORD"),
        host=os.getenv("DB_HOST"),
        port=os.getenv("DB_PORT")
    )
    cur = conn.cursor()
    print("Connected to database successfully! Starting unified integration...")

    # ==========================================
    # שלב 1: עדכון אילוץ המותגים לאפשר את Nova
    # ==========================================
    print("\n--- Step 1: Updating brand constraints ---")
    cur.execute("""
        SELECT conname
        FROM pg_constraint
        WHERE conrelid = 'products'::regclass
        AND pg_get_constraintdef(oid) LIKE '%p_brand%';
    """)
    constraint_record = cur.fetchone()
    
    if constraint_record:
        constraint_name = constraint_record[0]
        cur.execute(f"ALTER TABLE products DROP CONSTRAINT {constraint_name};")
        
    cur.execute("""
        ALTER TABLE products 
        ADD CONSTRAINT check_p_brand 
        CHECK (p_brand IN ('Zara', 'Nike', 'Levi s', 'Adidas', 'H&M', 'Gucci', 'Prada', 'Uniqlo', 'Diesel', 'Gap', 'Nova'));
    """)
    print("✅ Brand constraint updated.")

    # ==========================================
    # שלב 2: עדכון עונה ושנה למוצרים המיובאים
    # ==========================================
    print("\n--- Step 2: Updating seasons and years for existing products ---")
    cur.execute("SELECT p_id, p_name FROM products WHERE season IS NULL OR year IS NULL")
    existing_products = cur.fetchall()

    update_count = 0
    for p_id, p_name in existing_products:
        name_lower = p_name.lower()
        
        if any(x in name_lower for x in ['coat', 'jacket', 'sweater', 'knitwear', 'boots', 'winter']):
            season = 'Winter'
        elif any(x in name_lower for x in ['swimwear', 't-shirt', 'shorts', 'summer', 'sandal']):
            season = 'Summer'
        else:
            season = 'All-Season'
            
        year = random.randint(2023, 2026)
        cur.execute("UPDATE products SET season = %s, year = %s WHERE p_id = %s", (season, year, p_id))
        update_count += 1

    print(f"✅ Updated {update_count} existing products.")

    # ==========================================
    # שלב 3: יצירת מחסן 16 בארה"ב
    # ==========================================
    print("\n--- Step 3: Creating Warehouse 16 ---")
    cur.execute("SELECT w_id FROM warehouses WHERE w_id = 16")
    if not cur.fetchone():
        cur.execute(
            """INSERT INTO warehouses (w_id, capacity, w_location, w_phone, manager_name) 
               VALUES (%s, %s, %s, %s, %s)""",
            (16, 5000, 'Seattle', '206-555-0199', 'Senior Manager - Liam Carter')
        )
        print("✅ Warehouse 16 (Seattle) created successfully.")
    else:
        print("ℹ️ Warehouse 16 already exists.")

    # ==========================================
    # שלב 4: יצירת מוצרי Nova ושיבוצם במחסן 16
    # ==========================================
    print("\n--- Step 4: Generating 'Nova' products directly into Warehouse 16 ---")
    cur.execute("SELECT c_id FROM category WHERE c_name ILIKE '%bag%' LIMIT 1")
    cat_result = cur.fetchone()
    bag_c_id = cat_result[0] if cat_result else 14
    
    cur.execute("SELECT COALESCE(MAX(p_id), 0) FROM products")
    next_p_id = cur.fetchone()[0] + 1
    
    cur.execute("SELECT COALESCE(MAX(v_id), 10000) FROM product_variants")
    next_v_id = cur.fetchone()[0] + 1
    
    variants_created = 0
    
    # שימוש ישיר ברשימת השמות הייחודיים ושיבוץ במחסן 16
    for new_name in UNIQUE_BAG_NAMES:
        p_brand = "Nova"
        p_price = round(random.uniform(150.00, 500.00), 2)
        season = random.choice(['All-Season', 'Summer', 'Winter'])
        year = 2026
        
        description = json.dumps({"material": random.choice(["Leather", "Vegan Leather", "Canvas", "Nylon"]), "care": "Wipe clean only", "origin": "In-House Production"})
        
        cur.execute(
            """INSERT INTO products (p_id, p_name, p_brand, p_description, p_price, c_id, season, year) 
               VALUES (%s, %s, %s, %s, %s, %s, %s, %s)""",
            (next_p_id, new_name, p_brand, description, p_price, bag_c_id, season, year)
        )
        
        selected_colors = random.sample(ALLOWED_COLORS, random.randint(2, 4))
        for color in selected_colors:
            work_time = round(random.uniform(2.5, 8.0), 2)
            
            cur.execute(
                """INSERT INTO product_variants (v_id, v_size, v_color, body_category, fit_type, 
                   quantity_on_hand, last_date, p_id, w_id, work_time) 
                   VALUES (%s, %s, %s, %s, %s, %s, CURRENT_DATE, %s, %s, %s)""",
                (next_v_id, 'OS', color, 'One Size', 'One Size', 
                 random.randint(5, 40), next_p_id, 16, work_time) # שובץ למחסן 16
            )
            next_v_id += 1
            variants_created += 1
            
        next_p_id += 1

    print(f"✅ Created {len(UNIQUE_BAG_NAMES)} unique 'Nova' bags with {variants_created} variants.")

    # ==========================================
    # שלב 5: עדכון טבלת ספקים
    # ==========================================
    print("\n--- Step 5: Updating Suppliers ---")
    cur.execute("""
        UPDATE suppliers 
        SET rating = FLOOR(RANDOM() * 5) + 1, 
            type = 'PRODUCT'
    """)
    cur.execute("""
        UPDATE suppliers 
        SET type = 'MATERIAL' 
        WHERE s_id IN (901, 902, 903, 904)
    """)
    print("✅ Suppliers updated (Types and random ratings).")

    # ==========================================
    # שלב 6: יצירת הזמנות רכש לחומרי גלם
    # ==========================================
    print("\n--- Step 6: Generating Material Orders ---")
    cur.execute("SELECT COALESCE(MAX(order_id), 0) FROM stock_orders")
    next_order_id = cur.fetchone()[0] + 1

    cur.execute("SELECT COALESCE(MAX(item_id), 0) FROM order_items")
    next_item_id = cur.fetchone()[0] + 1

    cur.execute("SELECT m_id, m_name FROM material")
    materials_by_type = {}
    for m_id, m_name in cur.fetchall():
        materials_by_type.setdefault(m_name, []).append(m_id)

    orders_created = 0
    items_created = 0

    for fabric_type, m_id_list in materials_by_type.items():
        s_id = random.choice(MATERIAL_SUPPLIERS)
        order_date = datetime.now().date() - timedelta(days=random.randint(1, 60))
        expected_delivery = order_date + timedelta(days=random.randint(7, 30))
        status = random.choice(['Pending', 'Shipped', 'Delivered'])

        cur.execute(
            """INSERT INTO stock_orders (order_id, order_date, order_status, expected_delivery, s_id, total_amount, total_items_count) 
               VALUES (%s, %s, %s, %s, %s, 0, 0)""",
            (next_order_id, order_date, status, expected_delivery, s_id)
        )
        
        order_total_amount = 0
        order_items_count = 0

        for m_id in m_id_list:
            unit_cost = round(random.uniform(5.0, 25.0), 2)
            quantity = random.randint(100, 1000)
            discount = random.choice([0, 5, 10, 15, 20])
            
            line_total = (quantity * unit_cost) * (1 - (discount / 100.0))
            order_total_amount += line_total
            order_items_count += quantity

            # V_ID הוא NULL עבור חומרי גלם
            cur.execute(
                """INSERT INTO order_items (item_id, unit_cost, quantity, discount_percent, order_id, v_id, m_id) 
                   VALUES (%s, %s, %s, %s, %s, %s, %s)""",
                (next_item_id, unit_cost, quantity, discount, next_order_id, None, m_id)
            )
            next_item_id += 1
            items_created += 1

        cur.execute(
            """UPDATE stock_orders 
               SET total_amount = %s, total_items_count = %s 
               WHERE order_id = %s""",
            (round(order_total_amount, 2), order_items_count, next_order_id)
        )
        next_order_id += 1
        orders_created += 1

    print(f"✅ Created {orders_created} new orders containing {items_created} material items.")

    # ==========================================
    # שלב 7: מילוי טבלאות קשרים (Works_on, Required_materials)
    # ==========================================
    print("\n--- Step 7: Populating Junction Tables ---")
    cur.execute("SELECT v_id, work_time FROM product_variants WHERE work_time IS NOT NULL")
    in_house_variants = cur.fetchall()

    if in_house_variants:
        cur.execute("SELECT e_id FROM employee")
        all_employees = [row[0] for row in cur.fetchall()]

        cur.execute("SELECT m_id FROM material")
        all_materials = [row[0] for row in cur.fetchall()]

        works_on_count = 0
        required_materials_count = 0

        for v_id, work_time in in_house_variants:
            num_employees = random.randint(1, min(3, len(all_employees)))
            assigned_employees = random.sample(all_employees, num_employees)
            avg_hours = float(work_time) / num_employees
            
            for e_id in assigned_employees:
                hours = round(random.uniform(avg_hours * 0.8, avg_hours * 1.2), 2)
                cur.execute(
                    "INSERT INTO works_on (e_id, v_id, hours) VALUES (%s, %s, %s)",
                    (e_id, v_id, hours)
                )
                works_on_count += 1

            num_materials = random.randint(2, min(4, len(all_materials)))
            assigned_materials = random.sample(all_materials, num_materials)
            
            for m_id in assigned_materials:
                amount = round(random.uniform(0.5, 3.0), 2)
                cur.execute(
                    "INSERT INTO required_materials (m_id, v_id, amount) VALUES (%s, %s, %s)",
                    (m_id, v_id, amount)
                )
                required_materials_count += 1

        print(f"✅ Populated 'works_on' with {works_on_count} assignments.")
        print(f"✅ Populated 'required_materials' with {required_materials_count} requirements.")

    # ביצוע סופי של השמירה
    conn.commit()
    print("\n🎉 All scripts executed and unified successfully!")

except Exception as e:
    print(f"❌ Error occurred: {e}")
    if conn:
        conn.rollback()
        print("🔄 Changes rolled back to protect the database.")
finally:
    if conn:
        cur.close()
        conn.close()