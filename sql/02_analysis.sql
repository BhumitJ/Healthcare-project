-- Abnormal-result rules used throughout:
-- Blood Sugar > 120, Cholesterol > 200, Hemoglobin < 13.

-- What does each patient's lab history look like, with diagnosis and outcome?
-- LEFT JOIN keeps the patients who have no lab rows.
SELECT p.patientid, p.name, p.age, d.diagnosisname, o.outcomename,
       l.testname, l.result, l.normalrange
FROM patients p
JOIN diagnosis d ON p.diagnosisid = d.diagnosisid
JOIN outcomes  o ON p.outcomeid  = o.outcomeid
LEFT JOIN labs l ON p.patientid  = l.patientid
ORDER BY p.patientid, l.testname;

-- What is the average result of each lab test, by diagnosis?
SELECT d.diagnosisname, l.testname,
       ROUND(AVG(l.result), 2) AS avg_result,
       COUNT(*)                AS n_results
FROM patients p
JOIN diagnosis d ON p.diagnosisid = d.diagnosisid
JOIN labs l      ON p.patientid   = l.patientid
GROUP BY d.diagnosisname, l.testname
ORDER BY d.diagnosisname, l.testname;

-- Which patients have the most abnormal lab results
SELECT p.patientid, p.name, COUNT(*) AS abnormal_count
FROM patients p
JOIN labs l ON p.patientid = l.patientid
WHERE (l.testname = 'Blood Sugar' AND l.result > 120)
   OR (l.testname = 'Cholesterol' AND l.result > 200)
   OR (l.testname = 'Hemoglobin'  AND l.result < 13)
GROUP BY p.patientid, p.name
ORDER BY abnormal_count DESC, p.patientid;

-- How are patients spread across abnormal-lab counts, INCLUDING patients with zero?
-- The CTE counts per patient; LEFT JOIN + FILTER keeps patients with no labs or no abnormal labs.
WITH per_patient AS (
    SELECT p.patientid,
           COUNT(*) FILTER (WHERE (l.testname = 'Blood Sugar' AND l.result > 120)
                               OR (l.testname = 'Cholesterol' AND l.result > 200)
                               OR (l.testname = 'Hemoglobin'  AND l.result < 13)) AS abnormal_count
    FROM patients p
    LEFT JOIN labs l ON p.patientid = l.patientid
    GROUP BY p.patientid
)
SELECT abnormal_count, COUNT(*) AS n_patients,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS pct_of_patients
FROM per_patient
GROUP BY abnormal_count
ORDER BY abnormal_count;

-- Which diagnoses cost the most to treat, in total and per patient?
SELECT d.diagnosisname,
       COUNT(*)                      AS n_patients,
       SUM(p.treatmentcost)          AS total_cost,
       ROUND(AVG(p.treatmentcost), 0) AS avg_cost_per_patient
FROM patients p
JOIN diagnosis d ON p.diagnosisid = d.diagnosisid
GROUP BY d.diagnosisname
ORDER BY total_cost DESC;

-- Who is the most expensive patient within each diagnosis? (window function, top-N per group)
SELECT diagnosisname, patientid, name, treatmentcost
FROM (
    SELECT d.diagnosisname, p.patientid, p.name, p.treatmentcost,
           ROW_NUMBER() OVER (PARTITION BY d.diagnosisname ORDER BY p.treatmentcost DESC) AS rn
    FROM patients p JOIN diagnosis d ON p.diagnosisid = d.diagnosisid
) ranked
WHERE rn = 1
ORDER BY treatmentcost DESC;

-- How many patients over 65 had a non-recovered outcome, by gender?
SELECT p.gender, COUNT(*) AS n_patients
FROM patients p
JOIN outcomes o ON p.outcomeid = o.outcomeid
WHERE p.age > 65 AND o.outcomename <> 'Recovered'
GROUP BY p.gender
ORDER BY p.gender;

-- What does one patient's lab panel look like?
SELECT p.patientid, p.admissiondate, l.testname, l.result, l.normalrange
FROM patients p
JOIN labs l ON l.patientid = p.patientid
WHERE p.patientid = 10
ORDER BY l.testname;

-- How are outcomes distributed within each diagnosis (counts and share of that diagnosis)?
SELECT d.diagnosisname, o.outcomename,
       COUNT(*) AS outcome_count,
       ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY d.diagnosisname), 1) AS pct_within_diagnosis
FROM patients p
JOIN diagnosis d ON p.diagnosisid = d.diagnosisid
JOIN outcomes  o ON p.outcomeid   = o.outcomeid
GROUP BY d.diagnosisname, o.outcomename
ORDER BY d.diagnosisname, outcome_count DESC;
