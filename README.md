# 🏥 Patient No-Show Analysis: No-Show Risk Prediction for Medical Appointments with SQL & Tableau

**An end-to-end healthcare analytics project that takes 110,527 raw, messy appointment records through data cleaning, data exploration and patient-level risk scoring in MySQL, and turns them into an interactive Tableau dashboard that flags which appointments are most likely to be missed.**

![Appointment No-Show Analysis Dashboard]([images/dashboard.png](https://github.com/UtkarshChandra63/Patient-No-Show-Analysis/blob/main/Snapshot%20of%20the%20Tableau%20Dashboard.png))

> 🔗 **Live dashboard:** *[Add your Tableau Public link here]*

---

## 📌 Table of Contents

1. [Short Description / Purpose](#-short-description--purpose)
2. [Tech Stack](#-tech-stack)
3. [Data Source](#-data-source)
4. [Project Workflow](#-project-workflow)
5. [Features / Highlights](#-features--highlights)
   - [Business Problem](#1-business-problem)
   - [Goal of the Project](#2-goal-of-the-project)
   - [Walkthrough of the MySQL Script](#3-walkthrough-of-the-mysql-script)
   - [Key Visuals in the Tableau Dashboard](#4-key-visuals-in-the-tableau-dashboard)
   - [Business Impact & Insights](#5-business-impact--insights)
6. [Recommendations](#-recommendations)
7. [Limitations & Future Improvements](#-limitations--future-improvements)
8. [Repository Structure](#-repository-structure)
9. [How to Reproduce This Project](#-how-to-reproduce-this-project)
10. [Skills Demonstrated](#-skills-demonstrated)

---

## 📝 Short Description / Purpose

Every hospital and clinic deals with patients who book an appointment, receive all the instructions, and then simply don't show up. No-shows waste doctors' time, lengthen waiting lists for other patients and cost healthcare providers real money.

This project uses a real-world dataset of **over 110,000 medical appointments from Brazil** to answer one question: **why do patients miss their scheduled appointments, and can we predict who will?**

The raw data is cleaned and transformed in **MySQL**, explored through seven business questions using **advanced SQL** (CTEs, window functions, CASE logic), and condensed into a reusable **patient-level risk-scoring view**. The results are presented in a polished, interactive **Tableau dashboard** that a clinic could use to decide which patients need a reminder call, an overbooked slot, or closer follow-up.

---

## 🛠 Tech Stack

| Technology | Purpose |
|---|---|
| **MySQL 8.0** | Database engine used to store, clean, transform and analyse the data |
| **MySQL Workbench** | Schema creation, CSV import (Table Data Import Wizard), running queries and exporting result sets |
| **SQL (Advanced)** | `ALTER TABLE`, `UPDATE`, `STR_TO_DATE`, `DATEDIFF`, `CASE WHEN`, aggregate functions, subqueries, **CTEs**, **window functions** (`COUNT() OVER`, `SUM() OVER`, `RANK() OVER`), `NULLIF`, views |
| **Tableau Desktop / Tableau Public** | Data modelling (relating two tables), calculated fields, KPI cards, charts, filters and the final interactive dashboard |
| **CSV** | Format for the raw dataset and for the two tables exported from MySQL into Tableau |

---

## 📂 Data Source

**Dataset:** [Medical Appointment No Shows (Kaggle)](https://www.kaggle.com/datasets/joniarroba/noshowappointments/data) by Joni Hoppen

**Raw file used:** `KaggleV2-May-2016-Workbench-Import.csv`

The dataset contains **110,527 medical appointments** and **14 variables** describing each patient and appointment. The most important variable is whether the patient **showed up or not**. It covers appointments scheduled between **November 2015 and June 2016** for appointment dates from **29 April 2016 to 8 June 2016**, across **81 neighbourhoods** in Vitória, Brazil, for about **62,000 unique patients**.

Like most real-world healthcare data, it is **messy**: column names are misspelled, dates are stored as ISO text strings (`2016-04-29T18:38:08Z`), there is an impossible negative age, and some appointments appear to be scheduled *after* the appointment itself took place.

### Data Dictionary

| # | Original Column | Renamed To | Description |
|---|---|---|---|
| 01 | `PatientId` | — | Identification of a patient |
| 02 | `AppointmentID` | — | Identification of each appointment (unique key) |
| 03 | `Gender` | — | Male (`M`) or Female (`F`). Females make up about 65% of appointments |
| 04 | `ScheduledDay` | — | The date and time the patient called or registered the appointment |
| 05 | `AppointmentDay` | — | The day of the actual appointment, when the patient has to visit the doctor |
| 06 | `Age` | — | How old the patient is |
| 07 | `Neighbourhood` | — | Where the appointment takes place |
| 08 | `Scholarship` | — | `1` / `0`: whether the patient is enrolled in Brazil's *Bolsa Família* welfare programme |
| 09 | `Hipertension` | `hypertension` | `1` / `0`: whether the patient has hypertension (spelling fixed) |
| 10 | `Diabetes` | — | `1` / `0`: whether the patient has diabetes |
| 11 | `Alcoholism` | — | `1` / `0`: whether the patient suffers from alcoholism |
| 12 | `Handcap` | `disability_count` | Number of disabilities (0–4). Renamed because it is a **count**, not a true/false flag |
| 13 | `SMS_received` | — | `1` if one or more SMS reminders were sent to the patient, otherwise `0` |
| 14 | `No-show` | `no_show` | `Yes` = the patient **did not** show up; `No` = the patient **did** show up |
| 15 | — | `lead_time_days` *(new)* | Days between scheduling and the appointment, created during cleaning |

### Exported Tables (connected to Tableau)

| File | Source in MySQL | Rows | Columns |
|---|---|---|---|
| `Medical_Appointments_Table.csv` | `SELECT * FROM medicalappointment;` (the cleaned base table) | 110,521 | 15 |
| `V_Appointment_Risk_Table.csv` | `SELECT * FROM v_appointment_risk;` (the risk-scoring view) | 110,521 | 9 (`patientid`, `appointmentid`, `appointmentday`, `neighbourhood`, `lead_time_days`, `prior_appointments`, `prior_no_shows`, `prior_no_show_rate`, `risk_tier`) |

The two tables are related in Tableau on **`AppointmentID`**.

---

## 🔄 Project Workflow

```
Raw Kaggle CSV (110,527 rows)
        │
        ▼
MySQL: create schema → import data
        │
        ▼
Data cleaning: rename columns → fix date formats & data types
               → remove invalid age → create lead_time_days
               → remove negative lead times        (110,521 rows)
        │
        ▼
Data exploration: 7 business questions (rates, buckets, window functions)
        │
        ▼
Risk scoring: CTE + window functions → v_appointment_risk view
        │
        ▼
Export 2 tables as CSV → Tableau (related on AppointmentID)
        │
        ▼
8 worksheets → 1 interactive dashboard with a global Risk Tier filter
```

---

## ✨ Features / Highlights

### 1. Business Problem

A patient books an appointment, receives all the instructions, and doesn't show up. **Who is to blame, and could it have been predicted?**

In this dataset roughly **1 in every 5 appointments (20.19%) is a no-show**. For a hospital, that means:

- **Lost revenue and wasted capacity**: doctors, rooms and equipment sit idle.
- **Longer waiting lists**: an empty slot is one another patient could have used.
- **Worse health outcomes**: patients who miss appointments often miss diagnoses, follow-ups and treatments.

Hospitals usually treat every appointment the same way. Without knowing *which* appointments are at risk, they can't focus reminders, follow-up calls or overbooking where they would actually help.

### 2. Goal of the Project

1. **Clean and prepare** a messy, real-world healthcare dataset so it can be trusted for analysis.
2. **Identify the factors** linked to no-shows (day of week, lead time, age, SMS reminders, neighbourhood) by testing real hypotheses with SQL.
3. **Build a patient-level risk score** from each patient's appointment history and booking lead time, without data leakage.
4. **Package the logic in a reusable SQL view** so it can feed dashboards or targeted interventions without rewriting queries.
5. **Deliver an interactive Tableau dashboard** that lets clinic staff see the overall picture at a glance and drill into high-risk appointments.

### 3. Walkthrough of the MySQL Script

The full script is in [`Patient_No_Show_Analysis_SQL_Script.sql`](Patient_No_Show_Analysis_SQL_Script.sql). It runs in four stages.

#### Stage A: Schema Setup & Data Loading

A schema called `healthcare_analytics` was created in MySQL Workbench and the raw CSV was imported into a table called `medicalappointment` using the Table Data Import Wizard.

```sql
USE healthcare_analytics;

SELECT * FROM medicalappointment
LIMIT 10;
```

#### Stage B: Data Cleaning

| Issue Found | Fix Applied | Rows Affected |
|---|---|---|
| Misspelled / unclear column names (`Hipertension`, `Handcap`, `No-show`) | Renamed to `hypertension`, `disability_count`, `no_show` | All columns |
| `Handcap` holds values 0–4, so it is not a true/false flag | Checked distribution with `GROUP BY`, renamed to `disability_count` | — |
| Dates stored as ISO text (`2016-04-29T18:38:08Z`) | Parsed with `STR_TO_DATE`, then converted `ScheduledDay` → `DATETIME`, `AppointmentDay` → `DATE` | All rows |
| Impossible negative age (`-1`) | Deleted | 1 row |
| No measure of how far in advance appointments were booked | Created `lead_time_days` = `DATEDIFF(AppointmentDay, DATE(ScheduledDay))` | New column |
| Appointments scheduled *after* the appointment date (`lead_time_days < 0`) | Deleted | 5 rows |

**Result:** 110,527 → **110,521 clean rows**.

```sql
-- Rename columns and fix data types
ALTER TABLE medicalappointment
    CHANGE COLUMN Hipertension hypertension INT,
    CHANGE COLUMN Handcap disability_count INT,
    CHANGE COLUMN `No-show` no_show VARCHAR(3);

-- Convert ISO text strings into real dates
UPDATE medicalappointment
SET
    ScheduledDay   = STR_TO_DATE(ScheduledDay,   '%Y-%m-%dT%H:%i:%sZ'),
    AppointmentDay = STR_TO_DATE(AppointmentDay, '%Y-%m-%dT%H:%i:%sZ');

ALTER TABLE medicalappointment
    MODIFY ScheduledDay DATETIME,
    MODIFY AppointmentDay DATE;

-- Remove the invalid age
DELETE FROM medicalappointment WHERE age = -1;

-- Create lead time and remove impossible negative values
ALTER TABLE medicalappointment ADD COLUMN lead_time_days INT;

UPDATE medicalappointment
SET lead_time_days = DATEDIFF(AppointmentDay, DATE(ScheduledDay));

DELETE FROM medicalappointment WHERE lead_time_days < 0;
```

> 💡 `DATE(ScheduledDay)` strips the time portion before the comparison. Without it, a patient who booked at 10:00 AM for the same day would get a misleading result, because `AppointmentDay` has no time component.

#### Stage C: Data Exploration (7 Business Questions)

Each question follows the same pattern: group the data, count appointments and no-shows, and calculate a no-show rate with `SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*)`.

**Q1. What's our overall no-show rate?**

Calculated in two ways (a `GROUP BY` with a subquery for the share of the total, and a ratio of two subqueries) to cross-check the result.

| Result | Value |
|---|---|
| Total appointments | 110,521 |
| No-shows | 22,314 |
| **Overall no-show rate** | **20.19%** |

**Q2. Does the day of the week matter?**

```sql
SELECT
    DAYNAME(AppointmentDay) AS appointment_day,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS rate_of_no_shows
FROM medicalappointment
GROUP BY appointment_day
ORDER BY rate_of_no_shows DESC;
```

| Day | Appointments | No-Show Rate |
|---|---|---|
| Saturday | 39 | 23.08% |
| Friday | 19,019 | 21.23% |
| Monday | 22,713 | 20.64% |
| Tuesday | 25,638 | 20.09% |
| Wednesday | 25,866 | 19.69% |
| Thursday | 17,246 | 19.35% |

**Finding:** No-show rates are very similar across weekdays (≈19–21%), so **the day of the week is not a strong driver**. Tuesday and Wednesday are the busiest days. Saturday has only 39 appointments, which suggests the clinic opens on Saturdays only occasionally; its rate is based on too few appointments to be reliable.

**Q3. Does lead time matter?**

Lead time was grouped into four buckets with `CASE WHEN`.

```sql
SELECT
    CASE
        WHEN lead_time_days = 0 THEN 'Same Day'
        WHEN lead_time_days <= 3 THEN 'Short (1-3 days)'
        WHEN lead_time_days <= 7 THEN 'Within a Week (4-7 days)'
        ELSE 'Long Lead (8+ days)'
    END AS lead_time_bucket,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS rate_of_no_shows
FROM medicalappointment
GROUP BY lead_time_bucket
ORDER BY rate_of_no_shows DESC;
```

| Lead Time Bucket | Appointments | No-Show Rate |
|---|---|---|
| Long Lead (8+ days) | 39,774 | **32.06%** |
| Within a Week (4–7 days) | 17,510 | 25.20% |
| Short (1–3 days) | 14,675 | 22.89% |
| Same Day | 38,562 | **4.65%** |

**Finding:** This is the **strongest pattern in the data**. Same-day appointments are almost never missed, while long-lead appointments are missed nearly **7× as often**. The no-show rate rises steadily with every bucket. The hypothesis: **the longer someone waits, the more likely life gets in the way or they forget.**

**Q4. Does age affect the no-show rate?**

| Age Group | Appointments | No-Show Rate |
|---|---|---|
| Teen (13–19) | 9,374 | **25.95%** |
| Young Adult (20–39) | 28,868 | 23.13% |
| Child (0–12) | 21,035 | 20.47% |
| Adult (40–59) | 30,072 | 18.81% |
| Senior (60+) | 21,172 | **15.31%** |

**Finding:** **Younger patients miss appointments more often than older patients.** Seniors are likely more focused on their health, while teens and young adults are juggling school, work and life in ways that retired people usually aren't.

**Q5. Do SMS reminders help?**

```sql
SELECT
    CASE WHEN SMS_received = 0 THEN 'No SMS' ELSE 'Received SMS' END AS sms_status,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS no_show_rate
FROM medicalappointment
GROUP BY sms_status;
```

| SMS Status | Appointments | No-Show Rate | Avg. Lead Time |
|---|---|---|---|
| No SMS | 75,039 | 16.70% | ~6 days |
| Received SMS | 35,482 | **27.57%** | ~19 days |

**Finding:** At first glance this looks backwards: patients who **received** an SMS missed **more** appointments. That doesn't mean reminders backfire. **SMS reminders are mostly sent for appointments booked far in advance**, and Q3 already showed those have a much higher no-show rate on their own. Same-day appointments, which have the lowest no-show rate, never receive an SMS.

When the comparison is made **within the same lead-time bucket**, the picture flips and SMS reminders are linked to *lower* no-show rates:

| Lead Time Bucket | No SMS | Received SMS |
|---|---|---|
| Within a Week (4–7 days) | 27.11% | 23.97% |
| Long Lead (8+ days) | 36.05% | 29.41% |

> 🎓 **Key analytics lesson:** *correlation is not causation.* Lead time is a **confounding variable** here. Always ask "what else could be explaining this?" before trusting the first number you see.

**Q6. Which neighbourhoods have the highest risk?**

Uses a **window function** (`RANK() OVER`) to rank neighbourhoods, and a `HAVING` clause to keep only neighbourhoods with **at least 100 appointments**, so tiny areas with a handful of visits don't distort the ranking.

```sql
SELECT
    neighbourhood,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS no_show_rate,
    RANK() OVER (ORDER BY ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) DESC) AS risk_rank
FROM medicalappointment
GROUP BY neighbourhood
HAVING total_appointments >= 100
ORDER BY no_show_rate DESC
LIMIT 15;
```

| Rank | Neighbourhood | Appointments | No-Show Rate |
|---|---|---|---|
| 1 | Santos Dumont | 1,276 | 28.92% |
| 2 | Santa Cecília | 448 | 27.46% |
| 3 | Santa Clara | 506 | 26.48% |
| 4 | Itararé | 3,514 | 26.27% |
| 5 | Jesus de Nazareth | 2,853 | 24.40% |
| … | *(top 15 shown in the dashboard)* | | |

**Finding:** The highest-risk neighbourhoods have no-show rates **6–9 percentage points above** the overall average of 20.19%. These areas are candidates for targeted outreach, and a clinic opening in one of them should expect a higher share of empty slots.

**Q7. Patient-level risk scoring (window functions)**

So far every appointment was looked at on its own. This step adds **patient history**: for each appointment, how many earlier appointments did the same patient have, and how many of those were no-shows?

```sql
SELECT
    patientid,
    appointmentid,
    appointmentday,
    no_show,
    COUNT(*) OVER (
        PARTITION BY patientid
        ORDER BY appointmentday
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) OVER (
        PARTITION BY patientid
        ORDER BY appointmentday
        ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_no_shows
FROM medicalappointment
ORDER BY patientid, appointmentday;
```

> 🔒 **Preventing data leakage:** the frame `ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING` makes each row look only at **earlier** appointments by the same patient and excludes the current one. Including the current row would use the outcome of an appointment to predict that same appointment, letting the answer sneak into the prediction.

#### Stage D: The Reusable Risk-Scoring View (`v_appointment_risk`)

All of the learnings above are combined into a single **view**, organised with a **CTE** in two logical steps:

1. **`patient_history` CTE:** calculates each patient's prior appointments and prior no-shows with window functions.
2. **Final `SELECT`:** turns that history into a `prior_no_show_rate` (using `NULLIF` to avoid dividing by zero) and assigns a **risk tier** by combining prior no-show behaviour with booking lead time.

```sql
CREATE OR REPLACE VIEW v_appointment_risk AS
WITH patient_history AS (
    SELECT
        patientid, appointmentid, appointmentday, neighbourhood,
        lead_time_days, sms_received, scholarship, no_show,
        COUNT(*) OVER (
            PARTITION BY patientid ORDER BY appointmentday
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS prior_appointments,
        SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) OVER (
            PARTITION BY patientid ORDER BY appointmentday
            ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
        ) AS prior_no_shows
    FROM medicalappointment
)
SELECT
    patientid, appointmentid, appointmentday, neighbourhood, lead_time_days,
    prior_appointments, prior_no_shows,
    ROUND(prior_no_shows / NULLIF(prior_appointments, 0), 2) AS prior_no_show_rate,
    CASE
        WHEN prior_appointments = 0 THEN 'New Patient - Monitor'
        WHEN prior_no_shows / NULLIF(prior_appointments, 0) >= 0.5 OR lead_time_days >= 8 THEN 'High Risk'
        WHEN prior_no_shows / NULLIF(prior_appointments, 0) >= 0.2 OR lead_time_days >= 4 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_tier
FROM patient_history;
```

**Risk tier rules:**

| Risk Tier | Rule |
|---|---|
| 🔵 **New Patient – Monitor** | No prior appointments on record, so there is no history to score yet |
| 🔴 **High Risk** | Missed **≥ 50%** of prior appointments **OR** booked **8+ days** in advance |
| 🟡 **Medium Risk** | Missed **≥ 20%** of prior appointments **OR** booked **4+ days** in advance |
| 🟢 **Low Risk** | Everyone else: a reliable history and a short lead time |

Because the logic lives in a view, it can be reused for reporting, dashboards or daily intervention lists without rewriting it. For example, pulling the next 50 high-risk appointments:

```sql
SELECT * FROM v_appointment_risk
WHERE risk_tier = 'High Risk'
ORDER BY appointmentday
LIMIT 50;
```

**Does the risk score actually work?** Joining the view back to the actual outcomes shows that the tiers separate patients well:

| Risk Tier | Appointments | Share | Actual No-Show Rate |
|---|---|---|---|
| High Risk | 22,186 | 20.07% | **31.24%** |
| Medium Risk | 8,851 | 8.01% | 21.68% |
| New Patient – Monitor | 62,298 | 56.37% | 19.23% |
| Low Risk | 17,186 | 15.55% | **8.66%** |

High-risk appointments are missed about **3.6× as often** as low-risk ones, which confirms that a simple, explainable rule built on lead time and history has real predictive value.

Finally, both the cleaned table and the view were exported as CSV files from MySQL Workbench and loaded into Tableau:

```sql
SELECT * FROM medicalappointment;
SELECT * FROM v_appointment_risk;
```

### 4. Key Visuals in the Tableau Dashboard

The two CSV files were imported into Tableau and **related on `AppointmentID`**. Eight visuals were built on separate worksheets, then assembled into one dashboard with consistent alignment, formatting, a colour scheme and a healthcare-themed background.

| # | Visual | Type | What It Shows / How It Was Built |
|---|---|---|---|
| 1 | **Total Appointments** | KPI card | Total number of appointments after cleaning (**110,521**) |
| 2 | **No-Show Rate** | KPI card | Overall no-show rate (**20.19%**) using a calculated measure (below) |
| 3 | **Average Lead Time (Days)** | KPI card | Average number of days between booking and appointment (**10.18**) |
| 4 | **No-Show Rate by Day of Week** | Bar chart | No-show rate for each weekday; shows the rate is flat across days |
| 5 | **No-Show Rate by Lead Time** | Bar chart | No-show rate for each lead-time bucket; shows the strong rise from same-day to long-lead |
| 6 | **Top 15 Neighbourhoods with Highest No-Show Rates** | Horizontal bar chart | Highest-risk neighbourhoods, limited to those with at least 100 appointments |
| 7 | **Risk Tier Breakdown** | Stacked bar | What proportion of appointments falls into each risk tier, at a glance |
| 8 | **Patient Filter by Risk Tier** | Detail table | Appointment-level list (Appointment ID, Neighbourhood, Prior No-Show %, Risk Tier) for drilling into individual appointments |

#### Calculated Fields

**No-Show Rate** (measure used across the KPI card and charts):

```
SUM(IF [No Show] = "Yes" THEN 1 ELSE 0 END) / COUNT([No Show])
```

**Lead Time Bucket** (the bucket logic lived in a SQL `CASE WHEN` and wasn't a column in the exported data, so it was recreated as a Tableau calculated field):

```
IF [Lead Time Days] = 0 THEN "Same Day"
ELSEIF [Lead Time Days] <= 3 THEN "Short (1-3 Days)"
ELSEIF [Lead Time Days] <= 7 THEN "Within a Week (4-7 Days)"
ELSE "Long Lead (8+ Days)"
END
```

#### Top 15 Neighbourhoods: Filter Logic

1. `Neighbourhood` (from the Medical Appointments table) placed on **Rows**, the `No-Show Rate` measure on **Columns**.
2. `Neighbourhood` dragged to **Filters** → **Condition → By Formula**: `COUNTD([Appointment ID]) >= 100`, so neighbourhoods with fewer than 100 appointments are excluded (matching the `HAVING` clause in SQL).
3. **Top → By Field:** Top 15 by `No-Show Rate`.

#### Interactivity: Global Risk Tier Filter

`Risk Tier` (from the `V Appointment Risk` table) was added to Filters with **Show Filter** enabled, then set to **Apply to Worksheets → All Using Related Data Sources**. Selecting **High Risk**, **Medium Risk**, **Low Risk** or **New Patient – Monitor** updates **every KPI and chart on the dashboard at once**, so a user can, for example, see the lead-time profile and the neighbourhoods of high-risk patients only.

### 5. Business Impact & Insights

#### Key Insights

1. **Lead time is the single biggest driver of no-shows.** Same-day appointments are missed only 4.65% of the time, compared with 32.06% for appointments booked 8+ days ahead.
2. **Age matters.** Teens (25.95%) and young adults (23.13%) miss appointments far more often than seniors (15.31%).
3. **Day of the week barely matters.** All weekdays sit around 19–21%, so scheduling changes by weekday alone won't fix the problem.
4. **SMS reminders look harmful in raw numbers but help once lead time is accounted for.** A textbook example of a confounding variable, and a reminder not to take the first number at face value.
5. **Location matters.** Several neighbourhoods, led by Santos Dumont (28.92%), sit well above the overall average.
6. **Past behaviour predicts future behaviour.** The simple, rule-based risk score separates appointments into tiers whose actual no-show rates range from 8.66% (Low) to 31.24% (High).
7. **Most appointments (56%) belong to patients with no prior history in the data**, so lead time and demographics are especially important for scoring first-time patients.

#### Business Impact

- **Targeted interventions instead of blanket ones:** staff can focus reminder calls, confirmation requests and follow-ups on the ~20% of appointments flagged High Risk, where the no-show rate is highest, rather than spreading effort evenly.
- **Smarter overbooking:** knowing which slots are likely to go empty lets schedulers overbook selectively and reduce idle doctor time without overloading clinics.
- **Better capacity planning:** the shift from 4.65% to 32.06% no-shows by lead time gives a clear, data-backed case for offering more short-notice and same-day slots.
- **A reusable, maintainable asset:** because the logic lives in a SQL view, the risk score can feed daily reports or future dashboards without rewriting queries.
- **Operational-ready dashboard:** the single Risk Tier filter turns the dashboard from a static report into a working tool clinic staff can use day to day.

---

## 💡 Recommendations

1. **Shorten lead times where possible:** expand same-day and next-few-days booking capacity, since these appointments are far more reliable.
2. **Add a confirmation step for long-lead bookings:** a call or "reply YES to confirm" message 1–2 days before any appointment booked 8+ days in advance.
3. **Keep SMS reminders, and extend them:** within the same lead-time bucket, patients who received an SMS missed fewer appointments.
4. **Engage younger patients differently:** flexible after-school or after-work hours and mobile-friendly reminders for teens and young adults.
5. **Run neighbourhood-level outreach:** investigate access issues (transport, distance, socio-economic barriers) in the top-risk neighbourhoods.
6. **Use the risk tiers daily:** export each day's High Risk list from `v_appointment_risk` and assign follow-up calls.

---

## ⚠️ Limitations & Future Improvements

- **Short time window:** appointment dates cover only about six weeks (April–June 2016), so "prior history" is limited and many patients appear as *New Patient – Monitor* simply because their earlier visits fall outside the data.
- **Same-day ordering:** the window functions order by `appointmentday` (a date with no time). If a patient has two appointments on the same day, their relative order is arbitrary. Adding `appointmentid` as a tie-breaker (`ORDER BY appointmentday, appointmentid`) would make the history fully deterministic.
- **Rule-based scoring:** the risk tiers use clear, explainable thresholds. A natural next step is a statistical or machine learning model (e.g. logistic regression in Python) that weighs age, neighbourhood, scholarship status and health conditions alongside lead time and history.
- **Unexplored variables:** scholarship, hypertension, diabetes, alcoholism and disability could be added to the dashboard and the risk score.
- **Saturday sample size:** with only 39 Saturday appointments, the Saturday rate shouldn't be used for decisions.

---

## 📁 Repository Structure

```
├── README.md
├── data/
│   ├── KaggleV2-May-2016-Workbench-Import.csv      # Raw dataset from Kaggle
│   ├── Medical_Appointments_Table.csv              # Cleaned table exported from MySQL
│   └── V_Appointment_Risk_Table.csv                # Risk-scoring view exported from MySQL
├── sql/
│   └── Patient_No_Show_Analysis_SQL_Script.sql     # Full MySQL script (cleaning, EDA, risk view)
├── tableau/
│   └── Appointment_No_Show_Analysis.twbx           # Packaged Tableau workbook
└── images/
    └── dashboard.png                               # Screenshot of the final dashboard
```

*(Adjust the paths above and in the README links to match how you organise your repository.)*

---

## ▶️ How to Reproduce This Project

1. **Download the dataset** from [Kaggle](https://www.kaggle.com/datasets/joniarroba/noshowappointments/data) (or use the CSV in `data/`).
2. **Open MySQL Workbench** and create the schema:
   ```sql
   CREATE SCHEMA healthcare_analytics;
   ```
3. **Import the CSV** into a table named `medicalappointment` using *Table Data Import Wizard*.
4. **Run** `Patient_No_Show_Analysis_SQL_Script.sql` from top to bottom to clean the data, run the exploration queries and create the `v_appointment_risk` view.
5. **Export** the results of `SELECT * FROM medicalappointment;` and `SELECT * FROM v_appointment_risk;` as CSV files.
6. **Open the `.twbx` file** in Tableau Desktop or Tableau Public, or connect the two CSVs yourself and relate them on `AppointmentID`.

---

## 🧠 Skills Demonstrated

- **Data cleaning & transformation:** fixing column names, data types and date formats; removing invalid records; feature engineering (`lead_time_days`).
- **Exploratory data analysis:** hypothesis-driven questions, bucketing with `CASE WHEN`, rate calculations.
- **Advanced SQL:** CTEs, window functions (`COUNT/SUM OVER` with custom frames, `RANK`), subqueries, `NULLIF`, views.
- **Analytical thinking:** spotting a confounding variable (SMS vs. lead time) and preventing data leakage in a predictive feature.
- **Data visualisation & dashboard design:** KPI cards, calculated fields, condition and Top-N filters, cross-source filtering, layout and colour design.
- **Business storytelling:** turning numbers into actionable recommendations for healthcare operations.

---

## 🙋 Author

**[Your Name]**
[LinkedIn](#) · [Tableau Public](#) · [Portfolio](#) · [Email](#)

*If you found this project useful, consider giving the repository a ⭐!*
