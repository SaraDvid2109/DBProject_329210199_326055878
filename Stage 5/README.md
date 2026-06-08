<!-- # ClothoHub – ממשק ניהול מסד נתונים (Stage 5)

מערכת ווב לניהול מסד הנתונים PostgreSQL של פרויקט **ClothoHub** – ניהול מלאי ורכש לחנות אופנה.

---

## תוכן עניינים

1. [סקירה כללית](#סקירה-כללית)
2. [מבנה הפרויקט](#מבנה-הפרויקט)
3. [טכנולוגיות](#טכנולוגיות)
4. [דרישות מקדימות](#דרישות-מקדימות)
5. [התקנה והרצה](#התקנה-והרצה)
6. [זרימת העבודה](#זרימת-העבודה)
7. [שילוב SQL מתקדם](#שילוב-sql-מתקדם)
8. [צילומי מסך](#צילומי-מסך)
9. [פתרון בעיות](#פתרון-בעיות)

---

## סקירה כללית

האפליקציה מספקת:

- **מסך התחברות** – שער כניסה למערכת (JWT)
- **לוח בקרה** – סיכומי מלאי, ספקים פעילים והתראות מלאי נמוך
- **CRUD מלא** – יצירה, קריאה, עדכון ומחיקה לכל הטבלאות
- **עדכון חכם** – הזנת מפתח ראשי ממלא אוטומטית את שאר השדות
- **מפתחות זרים קריאים** – הצגת שמות במקום מזהים גולמיים (JOIN)
- **שילוב אורגני** של שאילתות Stage 2 ופונקציות/פרוצדורות Stage 4 בתוך המסכים הרגילים

---

## מבנה הפרויקט

```
Stage 5/
├── README.md                 ← מסמך זה
├── backend/                  ← שרת FastAPI (Python)
│   ├── requirements.txt
│   ├── .env.example
│   └── app/
│       ├── main.py           ← נקודת כניסה, CORS, ראוטרים
│       ├── config.py         ← הגדרות מסד נתונים ואימות
│       ├── database.py       ← חיבור PostgreSQL (psycopg2)
│       ├── auth.py           ← JWT והגנת נתיבים
│       ├── table_metadata.py ← הגדרות טבלאות ו-FK
│       └── routers/
│           ├── auth.py       ← POST /api/auth/login
│           ├── tables.py     ← CRUD גנרי + Smart Update
│           └── dashboard.py  ← שאילתות ופונקציות משולבות
└── frontend/                 ← React + TypeScript + Tailwind
    ├── package.json
    ├── vite.config.ts
    └── src/
        ├── api/client.ts     ← לקוח HTTP
        ├── context/AuthContext.tsx
        ├── components/
        │   ├── Login.tsx
        │   ├── Layout.tsx
        │   └── ProtectedRoute.tsx
        ├── pages/
        │   └── Dashboard.tsx
        ├── App.tsx
        └── main.tsx
```

---

## טכנולוגיות

| שכבה | טכנולוגיה | תפקיד |
|------|-----------|--------|
| מסד נתונים | PostgreSQL | אחסון נתונים, פונקציות, טריגרים |
| Backend | FastAPI + psycopg2 | API REST, חיבור למסד |
| אימות | JWT (python-jose) | הגנת נתיבים |
| Frontend | React 18 + TypeScript | ממשק משתמש |
| עיצוב | Tailwind CSS | עיצוב קל ומודרני |
| Build | Vite | פיתוח והרצה מהירים |

---

## דרישות מקדימות

1. **PostgreSQL** מותקן ופועל (פורט 5432)
2. מסד הנתונים `clothing_store_db` נוצר והורץ לפי שלבים 1–4:
   - Stage 1: `createTables.sql`, נתונים
   - Stage 2: `Queries.sql`, אינדקסים
   - Stage 3: `Integrate.sql` (אם רלוונטי)
   - Stage 4: `install_stage4.sql`
3. **Python 3.11+**
4. **Node.js 18+** ו-**npm**

---

## התקנה והרצה

### 1. הגדרת משתני סביבה

העתיקו את קובץ הדוגמה או ודאו שקיים `.env` בתיקיית הפרויקט הראשית:

```bash
# מתוך DBProject_329210199_326055878/
# הקובץ .env כבר קיים עם פרטי החיבור
```

ניתן גם להוסיף ל-`Stage 5/backend/.env`:

```env
DB_NAME=clothing_store_db
DB_USER=postgres
DB_PASSWORD=1234
DB_HOST=localhost
DB_PORT=5432

APP_USERNAME=admin
APP_PASSWORD=clothohub2025
JWT_SECRET=your-secret-key-here
```

### 2. הרצת השרת (Backend)

```bash
cd Stage 5/backend
python -m venv venv

# Windows:
venv\Scripts\activate

# Linux/Mac:
source venv/bin/activate

pip install -r requirements.txt
uvicorn app.main:app --reload --port 8000
```

בדיקה: פתחו בדפדפן `http://127.0.0.1:8000/docs` – תיעוד Swagger של ה-API.

### 3. הרצת הממשק (Frontend)

```bash
cd Stage 5/frontend
npm install
npm run dev
```

פתחו: `http://localhost:5173`

**פרטי התחברות ברירת מחדל:** `admin` / `clothohub2025`

---

## זרימת העבודה

```
┌─────────────┐     JWT      ┌──────────────┐     SQL      ┌────────────┐
│   דפדפן     │ ──────────► │  FastAPI     │ ──────────► │ PostgreSQL │
│  React+TS   │ ◄────────── │  Port 8000   │ ◄────────── │ clothing_  │
│  Port 5173  │   JSON      └──────────────┘   rows      │ store_db   │
└─────────────┘                                           └────────────┘
```

1. המשתמש נכנס דרך **מסך התחברות** → השרת מחזיר טוקן JWT
2. כל בקשה ל-API כוללת `Authorization: Bearer <token>`
3. **לוח הבקרה** טוען נתונים משולבים (שאילתות + פונקציה)
4. **דפי טבלה** מבצעים CRUD דרך `/api/tables/{שם_טבלה}`
5. **עדכון חכם:** `GET /api/tables/{table}/record?pk=123` מחזיר רשומה קיימת לפי מפתח ראשי

---

## שילוב SQL מתקדם

השילוב נעשה **בתוך המסכים הרגילים** – ללא לשונית "שאילתות מתקדמות":

| מקור | שילוב באפליקציה | מיקום |
|------|-----------------|--------|
| שאילתה 1 (Stage 2) | ערך מלאי לפי מחסן | לוח בקרה |
| שאילתה 2 (Stage 2) | ספקים פעילים ברבעון | לוח בקרה |
| `fn_get_low_stock_report` | התראות מלאי נמוך | לוח בקרה |
| `proc_balance_nova_production_hours` | כפתור "איזון שעות ייצור" | דף וריאציות (בשלב הבא) |
| `proc_sync_delivered_orders` | כפתור "סנכרון הזמנות" | דף הזמנות (בשלב הבא) |

---

## צילומי מסך

הדביקו כאן את צילומי המסך שלכם לפי הסדר:

### מסך התחברות

[הכנס תמונת מסך כאן - מסך התחברות]

### לוח בקרה

[הכנס תמונת מסך כאן - לוח בקרה]

### טבלת נתונים (קריאה)

[הכנס תמונת מסך כאן - טבלת נתונים]

### יצירת רשומה חדשה

[הכנס תמונת מסך כאן - יצירת רשומה]

### עדכון פריט (Smart Update)

[הכנס תמונת מסך כאן - עדכון פריט]

### מפתח זר קריא (בחירה מרשימה)

[הכנס תמונת מסך כאן - מפתח זר קריא]

### התראות מלאי נמוך

[הכנס תמונת מסך כאן - התראות מלאי נמוך]

### איזון שעות ייצור Nova

[הכנס תמונת מסך כאן - איזון שעות ייצור]

---

## פתרון בעיות

| בעיה | פתרון |
|------|--------|
| `connection refused` ל-PostgreSQL | ודאו ש-PostgreSQL פועל ושפרטי `.env` נכונים |
| `401 Unauthorized` | התחברו מחדש; בדקו שתוקף ה-JWT לא פג |
| פונקציות Stage 4 לא נמצאות | הריצו `Stage 4/install_stage4.sql` |
| טבלאות Stage 3 חסרות | הריצו אינטגרציה (`Integrate.sql`) לפני Stage 4 |
| CORS errors | ודאו שה-Backend רץ על פורט 8000 וה-Frontend על 5173 |

---

## מפתחות API עיקריים

| Method | Endpoint | תיאור |
|--------|----------|--------|
| POST | `/api/auth/login` | התחברות |
| GET | `/api/tables` | רשימת טבלאות |
| GET | `/api/tables/{name}` | שורות עם JOIN ל-FK |
| GET | `/api/tables/{name}/record?pk=` | Smart Update |
| POST/PUT/DELETE | `/api/tables/{name}` | CRUD |
| GET | `/api/dashboard/low-stock-alerts` | פונקציית מלאי נמוך |
| GET | `/api/dashboard/warehouse-stock-value` | שאילתת ערך מלאי |
| POST | `/api/dashboard/balance-nova-hours` | פרוצדורת איזון שעות |

---

**מפתחים:** איילה ביטון, שרה דוד  
**קורס:** מסדי נתונים – פרויקט ClothoHub -->



---

# Stage 5: GUI Application (Web Interface)

## Overview
In this stage, we developed a web-based Graphical User Interface (GUI) to fully manage the ClothoHub database. This system replaces direct pgAdmin interaction and provides suppliers, logistics managers, and production managers with a convenient, secure, and user-friendly environment. 
The interface is designed with a modern **Glassmorphism** style, utilizing transparent elements, soft shadows, and dynamic colorful backgrounds to create a lightweight and pleasant user experience.

## Tech Stack
* **Frontend:** Built with React and TypeScript (TSX), using `react-router-dom` for page navigation.
* **Styling:** Tailwind CSS is used to create the frosted glass effect and maintain a responsive design.
* **Backend & DB Connection:** The server (Node.js/Python) handles the PostgreSQL connection and exposes data to the client via an API.

## Installation & Execution
To run the system locally on your machine, follow these steps:

1. Ensure **Node.js** is installed on your computer.
2. Open the terminal and navigate to the frontend directory:
   `cd "Stage 5/frontend"`
3. Install the required dependencies:
   `npm install`
4. Start the frontend development server:
   `npm run dev`
5. Open a second terminal for the Backend folder, install its dependencies (`npm install` / `pip install -r requirements.txt`), and start the backend server. The app will be available in your browser at `http://localhost:5173`.

## System Features

### Full Access & CRUD Capabilities
The system features a Login screen as the main gateway. Once logged in, the sidebar navigation provides access to all 11 database tables (including core entities and junction tables like `WORKS_ON` and `REQUIRED`). 
Every table fully supports the 4 CRUD operations (Create, Read, Update, and Delete).

### Smart Update
When selecting a record to update, the system identifies the Primary Key and automatically fetches and populates all other fields from the server into the edit form. The user can easily view the existing data and modify only what is necessary before saving.

### Human-Readable Foreign Keys (JOINs)
In accordance with the project requirements, raw, meaningless IDs are never displayed for foreign keys. Across all screens (e.g., `Order Items` or `Production Hours`), SQL `JOIN` commands are executed behind the scenes to present meaningful data (e.g., displaying "Gap Sporty Socks - Forest Green, Size M" instead of Variant ID 4).

## Integration of Advanced Operations
Instead of creating a generic "Technical Operations" screen, the queries, functions, and procedures from previous stages were integrated organically into the site's business logic:

1. **Complex Queries (Stage 2):**
   * **Top 5 Best-Selling Variants:** Displayed as a summary table on the Dashboard, highlighting the store's top hits.
   * **Low Stock Alerts:** A query identifying products with an average stock quantity below 60, presented as special alerts for inventory managers.

2. **Functions and Procedures (Stage 4):**
   * **`fn_get_low_stock_report` & `fn_restock_low_inventory`:** Functions for identifying and automatically replenishing low stock are directly embedded into the inventory management screens (Variants/Dashboard).
   * **`proc_sync_delivered_orders`:** This synchronization procedure is integrated as a dedicated "Sync Delivered Orders" button on the `Stock Orders` screen, allowing logistics managers to update delivery statuses and warehouse stock with a single click.

---

## Screenshots & Demonstrations

**1. System Login Screen:**
<!-- Replace the text below with a screenshot of the Login window -->
![alt text](image.png)

**2. Main Dashboard & Stage 2 Queries:**
<!-- Take a screenshot of the Dashboard showing the KPI info cards and the Top 5 Best Sellers table -->
![alt text](image-1.png)

**3. Human-Readable Foreign Keys (JOINs):**
<!-- Take a screenshot of the Order Items or Production Hours screen clearly showing product names and colors instead of numeric IDs -->
![alt text](image-2.png)
**4. Table Management & Update Process:**
<!-- Take a screenshot of an edit form after clicking "Edit" on an item, showing all its fields auto-populated (Smart Update) -->
![alt text](image-3.png)

**5. Executing a Stage 4 Procedure:**
<!-- Take a screenshot of the Stock Orders screen featuring the newly added "Sync Delivered Orders" button -->
![alt text](image-4.png)
