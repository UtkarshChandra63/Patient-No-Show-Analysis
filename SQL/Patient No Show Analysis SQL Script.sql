USE healthcare_analytics;

SELECT * FROM medicalappointment
LIMIT 10;

ALTER TABLE medicalappointment
	CHANGE COLUMN Hipertension hypertension INT,
    CHANGE COLUMN Handcap disability_count INT,
    CHANGE COLUMN `No-show` no_show VARCHAR(3);
    
SELECT
	disability_count,
    COUNT(*)
FROM medicalappointment
GROUP BY disability_count;

SELECT
	ScheduledDay,
    AppointmentDay
FROM medicalappointment
LIMIT 10;

UPDATE medicalappointment
SET 
	ScheduledDay = STR_TO_DATE(ScheduledDay, '%Y-%m-%dT%H:%i:%sZ'),
	AppointmentDay = STR_TO_DATE(AppointmentDay, '%Y-%m-%dT%H:%i:%sZ');

ALTER TABLE medicalappointment
MODIFY ScheduledDay DATETIME,
MODIFY AppointmentDay DATE;

SELECT ScheduledDay, AppointmentDay FROM medicalappointment
LIMIT 10;

SELECT
	MIN(age),
    MAX(age)
FROM medicalappointment;

DELETE FROM medicalappointment
WHERE age = -1;

ALTER TABLE medicalappointment
ADD COLUMN lead_time_days INT;

UPDATE medicalappointment
SET lead_time_days = DATEDIFF(AppointmentDay, DATE(ScheduledDay));

SELECT
	MIN(lead_time_days),
    MAX(lead_time_days)
FROM medicalappointment;

SELECT * FROM medicalappointment
WHERE lead_time_days < 0;

DELETE FROM medicalappointment
WHERE lead_time_days < 0;

-- Data Exploration
-- 1: What's our overall no-show rate?

-- 1st way to calculate overall no-show rate

SELECT
	no_show,
    COUNT(*) AS total_appointments,
	ROUND(COUNT(*) * 100 / (SELECT COUNT(*) FROM medicalappointment), 2) AS pct_of_total
FROM medicalappointment
GROUP BY no_show;

-- 2nd way to calculate overall no-show rate

SELECT (SELECT COUNT(*) FROM medicalappointment WHERE no_show = 'Yes') * 100 / (SELECT COUNT(*) FROM medicalappointment) AS overall_no_show_rate;

-- 2: Does the day of the week matter?

SELECT
	DAYNAME(AppointmentDay) AS appointment_day,
    COUNT(*) AS total_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
    ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS rate_of_no_shows
FROM medicalappointment
GROUP BY appointment_day
ORDER BY rate_of_no_shows DESC;

-- 3: Does lead time matter

-- same day
-- 1-3 days
-- within a week (4-7 days)
-- long lead (8+ days)

SELECT
CASE
	WHEN lead_time_days = 0 THEN 'Same Day'
    WHEN lead_time_days <= 3 THEN 'Short (1-3 days)'
    WHEN lead_time_days <= 7 THEN 'Within a Week (4-7 days)'
    ELSE 'Long Lead (8+ days)'
END AS lead_time_bucket,
COUNT(*) AS total_appointments,
SUM(CASE WHEN no_show ='Yes' THEN 1 ELSE 0 END) AS no_shows,
ROUND(SUM(CASE WHEN no_show ='Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS rate_of_no_shows
FROM medicalappointment
GROUP BY lead_time_bucket
ORDER BY rate_of_no_shows DESC;

-- 4: Age groups

-- child (0-12)
-- teen (13-19)
-- young adult (20-39)
-- adult (40-59)

SELECT
CASE
	WHEN Age <= 12 THEN 'Child (0-12)'
    WHEN Age <= 19 THEN 'Teen (13-19)'
    WHEN Age <= 39 THEN 'Young Adult (20-39)'
    WHEN Age <= 59 THEN 'Adult (40-59)'
    ELSE 'Senior (>=60)'
END AS age_group,
COUNT(*) AS total_appointments,
SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS no_show_rate
FROM medicalappointment
GROUP BY age_group
ORDER BY no_show_rate DESC;

-- 5: Do SMS reminders help

SELECT
CASE
	WHEN SMS_received = 0 THEN 'No SMS'
    ELSE 'Received SMS'
END AS sms_status,
COUNT(*) AS total_appointments,
SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS no_show_rate
FROM medicalappointment
GROUP BY sms_status;

-- 6: Which neighborhoods have the highest risk?

SELECT
	neighbourhood,
	COUNT(*) AS total_appointments,
	SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) AS no_shows,
	ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) AS no_show_rate,
	RANK() OVER(ORDER BY ROUND(SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) * 100 / COUNT(*), 2) DESC) AS risk_rank
FROM medicalappointment
GROUP BY neighbourhood
HAVING total_appointments >= 100
ORDER BY no_show_rate DESC
LIMIT 15;

-- Patient-level risk scoring

SELECT
	patientid,
    appointmentid,
    appointmentday,
    no_show,
    COUNT(*) OVER(
    PARTITION BY patientid
    ORDER BY appointmentday
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS prior_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) OVER(
    PARTITION BY patientid
    ORDER BY appointmentday
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS prior_no_shows
    FROM medicalappointment
    ORDER BY patientid, appointmentday;
    
CREATE OR REPLACE VIEW v_appointment_risk AS
WITH patient_history AS (
	SELECT
	patientid,
	appointmentid,
	appointmentday,
	neighbourhood,
    lead_time_days,
    sms_received,
    scholarship,
    no_show,
    COUNT(*) OVER(
		PARTITION BY patientid
		ORDER BY appointmentday
		ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_appointments,
    SUM(CASE WHEN no_show = 'Yes' THEN 1 ELSE 0 END) OVER(
		PARTITION BY patientid
		ORDER BY appointmentday
		ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
    ) AS prior_no_shows
    FROM medicalappointment
)
SELECT
	patientid,
    appointmentid,
    appointmentday,
    neighbourhood,
    lead_time_days,
    prior_appointments,
    prior_no_shows,
    ROUND(prior_no_shows / NULLIF(prior_appointments, 0), 2) AS prior_no_show_rate,
    CASE
		WHEN prior_appointments = 0 THEN 'New Patient - Monitor'
        WHEN prior_no_shows / NULLIF(prior_appointments, 0) >= 0.5 OR lead_time_days >= 8 THEN 'High Risk'
        WHEN prior_no_shows / NULLIF(prior_appointments, 0) >= 0.2 OR lead_time_days >= 4 THEN 'Medium Risk'
        ELSE 'Low Risk'
    END AS risk_tier
    FROM patient_history;
    
SELECT
*
FROM v_appointment_risk
WHERE risk_tier = 'High Risk'
ORDER BY appointmentday
LIMIT 50;

SELECT * FROM medicalappointment;

SELECT * FROM v_appointment_risk;














    
    
    
    
    
    
    
    
    



















































    