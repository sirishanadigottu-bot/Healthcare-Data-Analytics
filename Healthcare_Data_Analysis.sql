
-- 1. PATIENTS TABLE
CREATE TABLE patients (
    patient_id VARCHAR(10),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    gender VARCHAR(10),
    date_of_birth DATE,
    contact_number VARCHAR(20),
    address VARCHAR(150),
    registration_date DATE,
    insurance_provider VARCHAR(50),
    insurance_number VARCHAR(30),
    email VARCHAR(100)
);

-- 2. DOCTORS TABLE
CREATE TABLE doctors (
    doctor_id VARCHAR(10),
    first_name VARCHAR(50),
    last_name VARCHAR(50),
    specialization VARCHAR(50),
    phone_number VARCHAR(20),
    years_experience INT,
    hospital_branch VARCHAR(100),
    email VARCHAR(100)
);

-- 3. APPOINTMENTS TABLE
CREATE TABLE appointments (
    appointment_id VARCHAR(10),
    patient_id VARCHAR(10),
    doctor_id VARCHAR(10),
    appointment_date DATE,
    appointment_time TIME,
    reason_for_visit VARCHAR(50),
    status VARCHAR(30)
);

-- 4. TREATMENTS TABLE
CREATE TABLE treatments (
    treatment_id VARCHAR(10),
    appointment_id VARCHAR(10),
    treatment_type VARCHAR(50),
    description VARCHAR(100),
    cost NUMERIC(10,2),
    treatment_date DATE
);

-- 5. BILLING TABLE
CREATE TABLE billing (
    bill_id VARCHAR(10),
    patient_id VARCHAR(10),
    treatment_id VARCHAR(10),
    bill_date DATE,
    amount NUMERIC(10,2),
    payment_method VARCHAR(30),
    payment_status VARCHAR(30)
);
SELECT * FROM patients;
cSELECT * FROM billing;
SELECT * FROM doctors;
SELECT * FROM treatments;



SELECT 'patients' AS table_name, COUNT(*) AS total_records
FROM patients

UNION ALL

SELECT 'doctors', COUNT(*)
FROM doctors

UNION ALL

SELECT 'appointments', COUNT(*)
FROM appointments

UNION ALL

SELECT 'treatments', COUNT(*)
FROM treatments

UNION ALL

SELECT 'billing', COUNT(*)
FROM billing;

Section 1: Basic Data Exploration

#1. How many records are present in each of the five tables?
SELECT 'patients' AS table_name, COUNT(*) AS total_records
FROM patients

UNION ALL

SELECT 'doctors', COUNT(*)
FROM doctors

UNION ALL

SELECT 'appointments', COUNT(*)
FROM appointments

UNION ALL

SELECT 'treatments', COUNT(*)
FROM treatments

UNION ALL

SELECT 'billing', COUNT(*)
FROM billing;

#2. How many different medical specializations are available in the hospital?
SELECT
    COUNT(DISTINCT specialization) AS total_specializations
FROM doctors;

SELECT DISTINCT
    specialization
FROM doctors
ORDER BY specialization;


#3. What is the gender distribution of registered patients?
SELECT
    gender,
    COUNT(*) AS total_patients
FROM patients
GROUP BY gender
ORDER BY total_patients DESC;

#4. What is the distribution of appointments based on their status?
SELECT
    status,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY status
ORDER BY total_appointments DESC;
 
#5. How many appointments were booked in each month?
SELECT
    EXTRACT(YEAR FROM appointment_date) AS year,
    EXTRACT(MONTH FROM appointment_date) AS month,
    COUNT(*) AS total_appointments
FROM appointments
GROUP BY
    EXTRACT(YEAR FROM appointment_date),
    EXTRACT(MONTH FROM appointment_date)
ORDER BY year, month;


Section 2: Intermediate Data Analysis

#6. What are the most common reasons for patients visiting the hospital?
SELECT
    reason_for_visit,
    COUNT(*) AS total_visits
FROM appointments
GROUP BY reason_for_visit
ORDER BY total_visits DESC;

#7. Which doctors handle the highest number of appointments?
SELECT
    d.doctor_id,
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    COUNT(a.appointment_id) AS total_appointments
FROM doctors d
JOIN appointments a
    ON d.doctor_id = a.doctor_id
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name,
    d.specialization
ORDER BY total_appointments DESC;

#8. What percentage of appointments are no-shows?
SELECT
    COUNT(*) FILTER (WHERE status = 'No-Show') AS no_show_appointments,
    COUNT(*) AS total_appointments,
    ROUND(
        COUNT(*) FILTER (WHERE status = 'No-Show') * 100.0
        / NULLIF(COUNT(*), 0),
        2
    ) AS no_show_percentage
FROM appointments;

#9. How many treatments were performed under each treatment category?
SELECT
    treatment_type,
    COUNT(*) AS total_treatments
FROM treatments
GROUP BY treatment_type
ORDER BY total_treatments DESC;

#10. What is the average, minimum and maximum treatment cost for each treatment type?
SELECT
    treatment_type,
    ROUND(AVG(cost), 2) AS average_cost,
    MIN(cost) AS minimum_cost,
    MAX(cost) AS maximum_cost
FROM treatments
GROUP BY treatment_type
ORDER BY average_cost DESC;

#11. What is the total billing amount according to each payment status?
SELECT
    payment_status,
    SUM(amount) AS total_billing_amount
FROM billing
GROUP BY payment_status
ORDER BY total_billing_amount DESC;

#12. Which payment method is used most frequently by patients?
SELECT
    payment_method,
    COUNT(*) AS total_transactions
FROM billing
GROUP BY payment_method
ORDER BY total_transactions DESC;

Section 3: JOINs and Business Analysis

#13. What is the monthly revenue generated from successful payments?
SELECT
    EXTRACT(YEAR FROM bill_date) AS year,
    EXTRACT(MONTH FROM bill_date) AS month,
    SUM(amount) AS monthly_revenue
FROM billing
WHERE payment_status = 'Paid'
GROUP BY
    EXTRACT(YEAR FROM bill_date),
    EXTRACT(MONTH FROM bill_date)
ORDER BY year, month;

#14. How many appointments has each patient booked, including patients with zero appointments?
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    COUNT(a.appointment_id) AS total_appointments
FROM patients p
LEFT JOIN appointments a
    ON p.patient_id = a.patient_id
GROUP BY
    p.patient_id,
    p.first_name,
    p.last_name
ORDER BY total_appointments DESC;

#15. Display patient names, doctor names, appointment dates and appointment statuses.
SELECT
    a.appointment_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    d.first_name || ' ' || d.last_name AS doctor_name,
    a.appointment_date,
    a.status
FROM appointments a
JOIN patients p
    ON a.patient_id = p.patient_id
JOIN doctors d
    ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_date;

#16. Display treatment details, patient names, doctor names and treatment costs.
SELECT
    a.appointment_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    d.first_name || ' ' || d.last_name AS doctor_name,
    a.appointment_date,
    a.status
FROM appointments a
JOIN patients p
    ON a.patient_id = p.patient_id
JOIN doctors d
    ON a.doctor_id = d.doctor_id
ORDER BY a.appointment_date;

#17. Which bills are still pending or have failed payments?
SELECT
    bill_id,
    patient_id,
    treatment_id,
    bill_date,
    amount,
    payment_method,
    payment_status
FROM billing
WHERE payment_status IN ('Pending', 'Failed')
ORDER BY bill_date;

#18. Which medical specializations have the highest average doctor experience?
SELECT
    specialization,
    ROUND(AVG(years_experience), 2) AS average_experience,
    MAX(years_experience) AS maximum_experience,
    COUNT(*) AS total_doctors
FROM doctors
GROUP BY specialization
ORDER BY average_experience DESC;

Section 4: Advanced SQL Analysis

#19. Which medical specializations handle the highest number of completed appointments?
SELECT
    d.specialization,
    COUNT(a.appointment_id) AS completed_appointments
FROM doctors d
JOIN appointments a
    ON d.doctor_id = a.doctor_id
WHERE a.status = 'Completed'
GROUP BY d.specialization
ORDER BY completed_appointments DESC;

#20. How are patients distributed across different age groups?
SELECT
    CASE
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) < 18
            THEN 'Below 18'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 18 AND 30
            THEN '18-30'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 31 AND 45
            THEN '31-45'
        WHEN EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)) BETWEEN 46 AND 60
            THEN '46-60'
        ELSE 'Above 60'
    END AS age_group,
    COUNT(*) AS total_patients
FROM patients
GROUP BY age_group
ORDER BY MIN(EXTRACT(YEAR FROM AGE(CURRENT_DATE, date_of_birth)));

#21. Which treatment types generate the highest revenue from paid bills?
SELECT
    t.treatment_type,
    SUM(b.amount) AS total_revenue,
    COUNT(b.bill_id) AS total_paid_bills
FROM treatments t
JOIN billing b
    ON t.treatment_id = b.treatment_id
WHERE b.payment_status = 'Paid'
GROUP BY t.treatment_type
ORDER BY total_revenue DESC;

#22. Which registered patients have never booked an appointment?
SELECT
    p.patient_id,
    p.first_name || ' ' || p.last_name AS patient_name,
    p.gender,
    p.contact_number
FROM patients p
LEFT JOIN appointments a
    ON p.patient_id = a.patient_id
WHERE a.appointment_id IS NULL
ORDER BY p.patient_id;

#23. Which doctors have more appointments than the average doctor?
WITH doctor_appointments AS (
    SELECT
        d.doctor_id,
        d.first_name || ' ' || d.last_name AS doctor_name,
        COUNT(a.appointment_id) AS total_appointments
    FROM doctors d
    LEFT JOIN appointments a
        ON d.doctor_id = a.doctor_id
    GROUP BY
        d.doctor_id,
        d.first_name,
        d.last_name
)
SELECT
    doctor_id,
    doctor_name,
    total_appointments
FROM doctor_appointments
WHERE total_appointments > (
    SELECT AVG(total_appointments)
    FROM doctor_appointments
)
ORDER BY total_appointments DESC;

#24. Rank doctors based on their number of completed appointments.
SELECT
    d.doctor_id,
    d.first_name || ' ' || d.last_name AS doctor_name,
    d.specialization,
    COUNT(a.appointment_id) AS completed_appointments,
    RANK() OVER (
        ORDER BY COUNT(a.appointment_id) DESC
    ) AS doctor_rank
FROM doctors d
LEFT JOIN appointments a
    ON d.doctor_id = a.doctor_id
    AND a.status = 'Completed'
GROUP BY
    d.doctor_id,
    d.first_name,
    d.last_name,
    d.specialization
ORDER BY doctor_rank;

#25. What is the monthly paid revenue and cumulative revenue throughout the year?
WITH monthly_revenue AS (
    SELECT
        DATE_TRUNC('month', bill_date) AS revenue_month,
        SUM(amount) AS monthly_paid_revenue
    FROM billing
    WHERE payment_status = 'Paid'
    GROUP BY DATE_TRUNC('month', bill_date)
)
SELECT
    TO_CHAR(revenue_month, 'YYYY-MM') AS month,
    monthly_paid_revenue,
    SUM(monthly_paid_revenue) OVER (
        ORDER BY revenue_month
    ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY revenue_month;










