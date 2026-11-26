"""
MTN Customer & Revenue Analytics - SAMPLE DATA LOADER
-----------------------------------------------------
Fills the MTN_Analytics database (created in SSMS) with SIMULATED data:
  - 12 plans
  - 500 customers
  - about 20,000 recharges
  - monthly usage records
  - 300 complaints

All data is made up for practice. It is NOT real MTN data.
You can run this script again at any time: it clears the tables first.
"""

import random
from datetime import date, timedelta

import pyodbc

# ============================================================
# 1. SETTINGS - change SERVER if needed
# ============================================================
SERVER = r"localhost"          # use r"localhost\SQLEXPRESS" if you installed Express
DATABASE = "MTN_Analytics"

START = date(2025, 1, 1)       # data period start
END = date(2026, 10, 31)       # data period end
NUM_CUSTOMERS = 500
NUM_COMPLAINTS = 300

random.seed(42)                # same data every run

# ============================================================
# 2. REFERENCE DATA
# ============================================================
MALE_NAMES = ["Chinedu", "Emeka", "Tunde", "Ibrahim", "Segun", "Obinna", "Musa",
              "Femi", "Chukwuemeka", "Yusuf", "Kelechi", "Ayodele", "Uche", "Bashir",
              "Tobi", "Ikenna", "Sani", "Damilola", "Nnamdi", "Gbenga"]
FEMALE_NAMES = ["Amaka", "Ngozi", "Funke", "Aisha", "Chioma", "Blessing", "Zainab",
                "Adaeze", "Folake", "Hauwa", "Ifeoma", "Temitope", "Nkechi", "Halima",
                "Bukola", "Oluwaseun", "Chidinma", "Fatima", "Kemi", "Ebere"]
LAST_NAMES = ["Okafor", "Adeyemi", "Bello", "Nwosu", "Ogunleye", "Abubakar", "Eze",
              "Balogun", "Udoh", "Lawal", "Okoro", "Ibrahim", "Afolabi", "Danjuma",
              "Obi", "Adebayo", "Musa", "Chukwu", "Ojo", "Umar", "Nnaji", "Ajayi"]

STATES = ["Lagos", "FCT Abuja", "Rivers", "Kano", "Oyo", "Delta", "Enugu",
          "Kaduna", "Anambra", "Ogun", "Edo", "Imo"]
STATE_WEIGHTS = [25, 14, 10, 9, 7, 6, 5, 5, 5, 5, 5, 4]

AGE_GROUPS = ["18-24", "25-34", "35-44", "45-54", "55+"]
AGE_WEIGHTS = [20, 38, 24, 12, 6]

# (plan_id, plan_name, category, price, data_mb, validity_days)
PLANS = [
    (1, "Daily 100MB", "Data", 100, 100, 1),
    (2, "Daily 1GB", "Data", 350, 1024, 1),
    (3, "Weekly 2GB", "Data", 500, 2048, 7),
    (4, "Weekly 6GB", "Data", 1500, 6144, 7),
    (5, "Monthly 10GB", "Data", 3000, 10240, 30),
    (6, "Monthly 25GB", "Data", 6500, 25600, 30),
    (7, "Monthly 75GB", "Data", 15000, 76800, 30),
    (8, "Talk More 200", "Voice", 200, 0, 7),
    (9, "Talk More 500", "Voice", 500, 0, 30),
    (10, "Xtra Combo 1500", "Combo", 1500, 3072, 30),
    (11, "Xtra Combo 5000", "Combo", 5000, 15360, 30),
    (12, "SMS Bundle 100", "SMS", 100, 0, 30),
]

CHANNELS = ["USSD", "MyMTN App", "Agent", "MoMo", "Bank"]
CHANNEL_WEIGHTS = [40, 25, 20, 10, 5]

COMPLAINT_CATEGORIES = ["Network", "Billing", "Data", "SIM"]
COMPLAINT_WEIGHTS = [40, 25, 25, 10]
RESOLVE_DAYS = {"Network": (3, 14), "Billing": (1, 5), "Data": (2, 8), "SIM": (1, 4)}


# ============================================================
# 3. HELPER FUNCTIONS
# ============================================================
def rand_date(start, end):
    """Random date between start and end (inclusive)."""
    if end < start:
        return start
    return start + timedelta(days=random.randint(0, (end - start).days))


def month_starts(start, end):
    """List of the first day of every month from start to end."""
    months = []
    d = date(start.year, start.month, 1)
    while d <= end:
        months.append(d)
        d = date(d.year + (d.month == 12), (d.month % 12) + 1, 1)
    return months


def month_end(first_day):
    nxt = date(first_day.year + (first_day.month == 12), (first_day.month % 12) + 1, 1)
    return nxt - timedelta(days=1)


# ============================================================
# 4. GENERATE THE DATA (in Python lists, nothing sent yet)
# ============================================================
def generate_data():
    customers, recharges, usage = [], [], []
    recharge_id = 1
    months = month_starts(START, END)

    for cid in range(1, NUM_CUSTOMERS + 1):
        gender = random.choice(["Male", "Female"])
        first = random.choice(MALE_NAMES if gender == "Male" else FEMALE_NAMES)
        name = f"{first} {random.choice(LAST_NAMES)}"
        state = random.choices(STATES, STATE_WEIGHTS)[0]
        age_group = random.choices(AGE_GROUPS, AGE_WEIGHTS)[0]
        reg_date = rand_date(date(2019, 1, 1), date(2026, 6, 30))
        cust_type = random.choices(["Prepaid", "Postpaid"], [85, 15])[0]

        first_active = max(reg_date, START)
        # about 18% of customers stop recharging (churn)
        if random.random() < 0.18:
            last_active = rand_date(first_active, END - timedelta(days=61))
        else:
            last_active = END

        freq = random.choices([1, 2, 3, 5, 8], [20, 30, 25, 15, 10])[0]
        preferred = random.choices(["Data", "Combo", "Voice", "SMS"], [50, 30, 17, 3])[0]
        last_recharge = None

        for m in months:
            w_start = max(first_active, m)
            w_end = min(last_active, month_end(m))
            if w_start > w_end:
                continue

            # monthly usage record
            usage.append((
                cid, m,
                random.randint(200, 1500) * freq,
                random.randint(10, 400),
                random.randint(0, 60),
            ))

            # recharges in this month
            for _ in range(max(0, freq + random.randint(-1, 1))):
                if random.random() < 0.75:
                    pool = [p for p in PLANS if p[2] == preferred]
                else:
                    pool = PLANS
                plan = random.choices(pool, [1 / (p[3] ** 0.7) for p in pool])[0]
                r_date = rand_date(w_start, w_end)
                channel = random.choices(CHANNELS, CHANNEL_WEIGHTS)[0]
                recharges.append((recharge_id, cid, plan[0], float(plan[3]), channel, r_date))
                recharge_id += 1
                if last_recharge is None or r_date > last_recharge:
                    last_recharge = r_date

        # Active = recharged within the last 60 days of the data period
        if last_recharge and last_recharge >= END - timedelta(days=60):
            status = "Active"
        else:
            status = "Inactive"
        customers.append((cid, name, gender, age_group, state, reg_date, cust_type, status))

    complaints = []
    for i in range(1, NUM_COMPLAINTS + 1):
        cid = random.randint(1, NUM_CUSTOMERS)
        cat = random.choices(COMPLAINT_CATEGORIES, COMPLAINT_WEIGHTS)[0]
        opened = rand_date(START, END)
        lo, hi = RESOLVE_DAYS[cat]
        closed = opened + timedelta(days=random.randint(lo, hi))
        if random.random() < 0.12 or closed > END:
            complaints.append((i, cid, cat, "Open", opened, None))
        else:
            complaints.append((i, cid, cat, "Resolved", opened, closed))

    return customers, recharges, usage, complaints


# ============================================================
# 5. CONNECT AND LOAD INTO SQL SERVER
# ============================================================
def get_connection():
    drivers = [d for d in pyodbc.drivers() if d.startswith("ODBC Driver") and "SQL Server" in d]
    if drivers:
        driver = sorted(drivers)[-1]
        extra = "TrustServerCertificate=yes;"
    elif "SQL Server" in pyodbc.drivers():
        driver = "SQL Server"
        extra = ""
    else:
        raise SystemExit("No SQL Server ODBC driver found. Install 'ODBC Driver 18 for SQL Server' from Microsoft.")
    conn_str = (f"DRIVER={{{driver}}};SERVER={SERVER};DATABASE={DATABASE};"
                f"Trusted_Connection=yes;{extra}")
    print(f"Connecting with driver: {driver}")
    return pyodbc.connect(conn_str)


def main():
    print("Generating sample data...")
    customers, recharges, usage, complaints = generate_data()

    conn = get_connection()
    cur = conn.cursor()

    print("Clearing old data...")
    for table in ["Complaints", "Usage", "Recharges", "Customers", "Plans"]:
        cur.execute(f"DELETE FROM {table}")
    cur.execute("DBCC CHECKIDENT ('Usage', RESEED, 0)")

    print("Loading Plans...")
    cur.executemany("INSERT INTO Plans VALUES (?,?,?,?,?,?)", PLANS)

    print("Loading Customers...")
    cur.executemany("INSERT INTO Customers VALUES (?,?,?,?,?,?,?,?)", customers)

    print("Loading Recharges...")
    cur.fast_executemany = True
    cur.executemany("INSERT INTO Recharges VALUES (?,?,?,?,?,?)", recharges)

    print("Loading Usage...")
    cur.executemany(
        "INSERT INTO Usage (customer_id, usage_month, data_used_mb, call_minutes, sms_count) "
        "VALUES (?,?,?,?,?)", usage)

    print("Loading Complaints...")
    cur.fast_executemany = False
    cur.executemany("INSERT INTO Complaints VALUES (?,?,?,?,?,?)", complaints)

    conn.commit()
    conn.close()

    print("\nDONE. Rows loaded:")
    print(f"  Plans:      {len(PLANS)}")
    print(f"  Customers:  {len(customers)}")
    print(f"  Recharges:  {len(recharges)}")
    print(f"  Usage:      {len(usage)}")
    print(f"  Complaints: {len(complaints)}")


if __name__ == "__main__":
    main()
