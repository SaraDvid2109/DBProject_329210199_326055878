👗 Clothing Store Inventory & Procurement System
👤 Project Information
Prepared by: Ayala Biton, Sara David

System Name: FashionChain ERP

Module: Inventory & Supplier Procurement Management

📖 Table of Contents:

1. Introduction

2. AI-Generated Prototypes

3. Logical Design (ERD & DSD)

4. Data Population Methods

5. Backup & Recovery

📝 Introduction
The FashionChain ERP is a comprehensive database system designed to streamline the operations of a large-scale clothing retail chain.

Data & Functionality:
The system tracks the lifecycle of apparel products—from procurement via global suppliers to specialized warehousing in Israel. It handles a complex Inventory Matrix where each product model is expanded into various colors and sizes. Key functionalities include automated order total calculations, supplier-brand mapping, and category-based storage optimization.

🖼️ AI-Generated Prototypes
System Screens: [כאן תכניסי את צילומי המסך של המסכים שיצרת עם ה-AI - למשל מסך ניהול מלאי או הזמנת רכש]

Live Demo: [כאן שימי את הלינק לאתר שעשית ב-AI STUDIO]

📐 Logical Design
Entity Relationship Diagram (ERD) & Data Structure Diagram (DSD)
[כאן תכניסי את צילום המסך של ה-ERD שייצאת מ-pgAdmin]

Design Decisions & Rationale:
Size Curve Implementation: Instead of random stock units, we implemented a "Size Curve" logic. Every product model is assigned a full range of sizes (e.g., 36-46 for shoes) to ensure the database reflects real retail stock.

Warehouse Specialization: We mapped each of the 15 categories to a specific Israeli city (e.g., Shoes in Beer Sheba, Suits in Tel Aviv). This minimizes shipping errors and mimics professional logistics.

Automated Derived Attributes: We used Database Triggers to calculate total_amount in orders. This ensures data integrity even when manual updates occur.

📥 Data Population Methods
To ensure a robust dataset of 5,000+ records, three methods were utilized:

1. Python Scripts (Advanced Logic)
We used Python with the Faker library to generate complex dependencies between brands and suppliers.

Screenshot: [צילום מסך של קוד ה-Python שלך - למשל חלק מ-populate_data.py]

2. External Generation Tools
Static entities like Categories and Suppliers were generated using Mockaroo to ensure standardized naming conventions.

Screenshot: [צילום מסך של קובץ ה-CSV או האתר Mockaroo שבו השתמשת]

3. CSV/Direct SQL Import
Initial warehouse locations and historical order headers were imported directly via the pgAdmin Import tool.

Screenshot: [צילום מסך של חלון ה-Import ב-pgAdmin או פקודת ה-COPY]

💾 Backup & Recovery
Ensuring data safety is a core part of the system's maintenance.

Data Backup:
We performed a full "Plain Text" SQL backup, exporting both the schema (tables, triggers) and the populated data.

Screenshot: [צילום מסך של חלון ה-Backup ב-pgAdmin שבו רואים את הפורמט Plain]

Data Recovery:
The system can be fully restored using the Restore tool or by executing the generated .sql script in the Query Tool.

Screenshot: [צילום מסך של הודעת ה-Backup Completed המוצלחת ב-pgAdmin]