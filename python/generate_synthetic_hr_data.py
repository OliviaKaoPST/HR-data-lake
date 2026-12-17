"""Generate realistic synthetic HR data as CSVs (no real people).

Usage: python generate_synthetic_hr_data.py [n_employees]
Writes data/employees.csv, data/compensation.csv, data/requisitions.csv,
data/applications.csv next to this repo root.
"""
import csv
import random
import sys
from datetime import date, timedelta
from pathlib import Path

random.seed(42)
N = int(sys.argv[1]) if len(sys.argv) > 1 else 500

DEPARTMENTS = {
    "Engineering": ["Software Engineer", "Data Engineer", "QA Engineer", "Engineering Manager"],
    "People": ["HR Business Partner", "People Analyst", "Recruiter", "Total Rewards Analyst"],
    "Sales": ["Account Executive", "Sales Manager", "SDR"],
    "Finance": ["Financial Analyst", "Accountant", "FP&A Manager"],
    "Operations": ["Operations Manager", "Program Manager", "Support Specialist"],
}
LOCATIONS = ["San Jose", "New York", "Austin", "Remote", "Chicago"]
LEVELS = ["L3", "L4", "L5", "L6"]
BASE_PAY = {"L3": 95000, "L4": 130000, "L5": 165000, "L6": 205000}
FIRST = ["Ava", "Ben", "Cara", "Dan", "Eve", "Finn", "Gia", "Hugo", "Ivy", "Jay",
         "Kim", "Leo", "Mia", "Noah", "Ora", "Paul", "Quinn", "Rosa", "Sam", "Tara"]
LAST = ["Chen", "Ortiz", "Liu", "Kim", "Novak", "Ross", "Park", "Singh", "Garcia",
        "Brown", "Wilson", "Taylor", "Lee", "Walker", "Hall", "Young", "King"]

out = Path(__file__).resolve().parent.parent / "data"
out.mkdir(exist_ok=True)
today = date(2026, 12, 17)

employees, compensation = [], []
for i in range(1, N + 1):
    dept = random.choice(list(DEPARTMENTS))
    title = random.choice(DEPARTMENTS[dept])
    level = random.choice(LEVELS)
    hire = today - timedelta(days=random.randint(30, 2200))
    terminated = random.random() < 0.18
    term = hire + timedelta(days=random.randint(90, 1500)) if terminated else None
    if term and term > today:
        term = None
    emp_id = f"E{i:04d}"
    employees.append({
        "employee_id": emp_id,
        "full_name": f"{random.choice(FIRST)} {random.choice(LAST)}",
        "email": f"employee{i}@example.com",
        "department": dept,
        "job_title": title,
        "job_level": level,
        "location": random.choice(LOCATIONS),
        "manager_id": f"E{random.randint(1, max(2, N // 10)):04d}",
        "hire_date": hire.isoformat(),
        "termination_date": term.isoformat() if term else "",
        "employment_type": random.choices(["Full-time", "Contract"], weights=[9, 1])[0],
        "source_system": "HRIS",
    })
    compensation.append({
        "employee_id": emp_id,
        "base_salary": round(BASE_PAY[level] * random.uniform(0.85, 1.2)),
        "currency": "USD",
        "effective_date": "2026-01-01",
        "source_system": "COMP",
    })

requisitions, applications = [], []
for j in range(1, 81):
    dept = random.choice(list(DEPARTMENTS))
    opened = today - timedelta(days=random.randint(10, 400))
    filled = random.random() < 0.7
    filled_date = opened + timedelta(days=random.randint(21, 90)) if filled else None
    req_id = f"R{j:03d}"
    requisitions.append({
        "requisition_id": req_id,
        "job_title": random.choice(DEPARTMENTS[dept]),
        "department": dept,
        "opened_date": opened.isoformat(),
        "filled_date": filled_date.isoformat() if filled_date else "",
        "status": "Filled" if filled else "Open",
        "source_system": "ATS",
    })
    for k in range(random.randint(5, 40)):
        stage = random.choices(
            ["Applied", "Screen", "Interview", "Offer", "Hired"],
            weights=[50, 25, 15, 5, 5])[0]
        applications.append({
            "application_id": f"A{j:03d}-{k:03d}",
            "requisition_id": req_id,
            "candidate_id": f"C{random.randint(1000, 9999)}",
            "stage": stage,
            "applied_date": (opened + timedelta(days=random.randint(0, 30))).isoformat(),
            "source_system": "ATS",
        })

for name, rows in [("employees", employees), ("compensation", compensation),
                   ("requisitions", requisitions), ("applications", applications)]:
    with open(out / f"{name}.csv", "w", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0].keys()))
        writer.writeheader()
        writer.writerows(rows)
    print(f"wrote data/{name}.csv ({len(rows)} rows)")
