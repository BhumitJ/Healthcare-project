-- Data Validation before analysis

-- 1. Row counts per table (check against the CSVs).
SELECT 'patients' AS table_name, COUNT(*) AS n FROM patients
UNION ALL SELECT 'labs',      COUNT(*) FROM labs
UNION ALL SELECT 'diagnosis', COUNT(*) FROM diagnosis
UNION ALL SELECT 'outcomes',  COUNT(*) FROM outcomes;

-- 2. Orphan lab rows (labs whose patient does not exist). The FK should make this 0.
SELECT COUNT(*) AS orphan_labs
FROM labs l LEFT JOIN patients p ON p.patientid = l.patientid
WHERE p.patientid IS NULL;

-- 3. Patients with no lab rows. These vanish from INNER JOINs to labs, so analysis queries use LEFT JOIN.
SELECT COUNT(*) AS patients_without_labs
FROM patients p LEFT JOIN labs l ON l.patientid = p.patientid
WHERE l.labid IS NULL;

-- 4. Logical consistency: discharge before admission (expect 0), and length-of-stay range.
SELECT COUNT(*) FILTER (WHERE dischargedate < admissiondate) AS discharge_before_admission,
       MIN(dischargedate - admissiondate)                    AS min_los_days,
       MAX(dischargedate - admissiondate)                    AS max_los_days
FROM patients;

-- 5. Completeness: NULLs in fields the analysis relies on.
SELECT COUNT(*) FILTER (WHERE age IS NULL)           AS null_age,
       COUNT(*) FILTER (WHERE diagnosisid IS NULL)   AS null_diagnosis,
       COUNT(*) FILTER (WHERE outcomeid IS NULL)     AS null_outcome,
       COUNT(*) FILTER (WHERE treatmentcost IS NULL) AS null_cost
FROM patients;

-- 6. Lab test names and counts.
SELECT testname, COUNT(*) AS n, MIN(result) AS min_result, MAX(result) AS max_result, MIN(normalrange) AS example_range
FROM labs GROUP BY testname ORDER BY n DESC;
-- It isn't the minimum of the normal range in any numeric sense. MIN is just a trick to pick one normalrange value per test.