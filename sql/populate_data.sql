-- ============================================================
-- Comprehensive Seed Data: Users, Patients, Hospitals,
-- Specialists, Doctors, Availability Slots, Symptoms
-- ============================================================

-- ─── Hospitals ────────────────────────────────────────────
INSERT INTO hospitals (name, address, contact_number, website) VALUES
  ('St. Mary''s Medical Center',   '450 W 10th Ave, Denver, CO 80204',     '3031234567', 'https://stmarysdenver.org'),
  ('Riverside Hospital',           '220 River Rd, Austin, TX 73301',        '5124567890', 'https://riversideatx.com'),
  ('Metro Health System',          '88 Metro Blvd, Chicago, IL 60601',      '3129876543', 'https://metrohealth.org'),
  ('Northside Medical Center',     '515 Northpark Dr, Atlanta, GA 30342',   '4045556789', 'https://northsidemc.com'),
  ('Sunview Community Hospital',   '900 Sunview Ln, Phoenix, AZ 85001',     '6023334444', 'https://sunviewhospital.com'),
  ('Pacific Medical Center',       '1 Pacific Ave, San Francisco, CA 94102','4159998888', 'https://pacificmedcenter.com'),
  ('Lakewood Regional Hospital',   '300 Lakewood Dr, Cleveland, OH 44101',  '2168887777', 'https://lakewoodregional.org')
ON CONFLICT (name) DO NOTHING;

-- ─── Specialists ──────────────────────────────────────────
INSERT INTO specialists (name) VALUES
  ('Pulmonologist'),
  ('Endocrinologist'),
  ('Rheumatologist'),
  ('Urologist'),
  ('Ophthalmologist'),
  ('Oncologist'),
  ('Hematologist'),
  ('Nephrologist'),
  ('Allergist'),
  ('Cardiologist Surgeon')
ON CONFLICT (name) DO NOTHING;

-- ─── Symptoms ─────────────────────────────────────────────
INSERT INTO symptoms (name) VALUES
  -- Pulmonologist
  ('Persistent Cough'),
  ('Wheezing'),
  ('Chest Tightness'),
  ('Difficulty Breathing'),
  ('Coughing Up Blood'),
  -- Endocrinologist
  ('Excessive Thirst'),
  ('Frequent Urination'),
  ('Unexplained Weight Gain'),
  ('Fatigue'),
  ('Thyroid Swelling'),
  -- Rheumatologist
  ('Joint Stiffness'),
  ('Swollen Joints'),
  ('Muscle Pain'),
  ('Morning Stiffness'),
  ('Chronic Joint Pain'),
  -- Urologist
  ('Painful Urination'),
  ('Blood in Urine'),
  ('Lower Abdominal Pain'),
  ('Decreased Urine Flow'),
  -- Ophthalmologist
  ('Blurred Vision'),
  ('Eye Pain'),
  ('Redness in Eyes'),
  ('Vision Loss'),
  ('Light Sensitivity'),
  -- Oncologist / Hematologist
  ('Unexplained Weight Loss'),
  ('Night Sweats'),
  ('Painless Lumps'),
  ('Prolonged Fatigue'),
  -- Nephrologist
  ('Swelling in Legs'),
  ('Foamy Urine'),
  ('Reduced Urine Output'),
  -- Allergist
  ('Runny Nose'),
  ('Sneezing'),
  ('Watery Eyes'),
  ('Skin Hives'),
  ('Food Allergy Reaction')
ON CONFLICT (name) DO NOTHING;

-- ─── Specialist ↔ Symptom Mappings ───────────────────────
INSERT INTO specialist_symptom (specialist_id, symptom_id)
SELECT s.id, sy.id FROM specialists s, symptoms sy
WHERE
  (s.name = 'Pulmonologist'   AND sy.name IN ('Persistent Cough','Wheezing','Chest Tightness','Difficulty Breathing','Coughing Up Blood','Shortness of Breath'))
  OR (s.name = 'Endocrinologist' AND sy.name IN ('Excessive Thirst','Frequent Urination','Unexplained Weight Gain','Fatigue','Thyroid Swelling','Weight Loss'))
  OR (s.name = 'Rheumatologist'  AND sy.name IN ('Joint Stiffness','Swollen Joints','Muscle Pain','Morning Stiffness','Chronic Joint Pain','Joint Pain'))
  OR (s.name = 'Urologist'       AND sy.name IN ('Painful Urination','Blood in Urine','Lower Abdominal Pain','Decreased Urine Flow','Frequent Urination'))
  OR (s.name = 'Ophthalmologist' AND sy.name IN ('Blurred Vision','Eye Pain','Redness in Eyes','Vision Loss','Light Sensitivity','Headache'))
  OR (s.name = 'Oncologist'      AND sy.name IN ('Unexplained Weight Loss','Night Sweats','Painless Lumps','Prolonged Fatigue','Lump','Swelling'))
  OR (s.name = 'Hematologist'    AND sy.name IN ('Prolonged Fatigue','Night Sweats','Unexplained Weight Loss','Chronic Fatigue'))
  OR (s.name = 'Nephrologist'    AND sy.name IN ('Swelling in Legs','Foamy Urine','Reduced Urine Output','High Blood Pressure','Fatigue'))
  OR (s.name = 'Allergist'       AND sy.name IN ('Runny Nose','Sneezing','Watery Eyes','Skin Hives','Food Allergy Reaction','Itching','Skin Rash'))
  OR (s.name = 'Cardiologist Surgeon' AND sy.name IN ('Chest Pain','Shortness of Breath','Heart Palpitations'))
ON CONFLICT DO NOTHING;

-- ─── Doctors ──────────────────────────────────────────────
-- Pulmonologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Rachel Kim',
       (SELECT id FROM specialists WHERE name = 'Pulmonologist'),
       (SELECT id FROM hospitals    WHERE name = 'St. Mary''s Medical Center'),
       'Interventional Pulmonology', 12, 4.8, 175
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Rachel Kim');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Carlos Vega',
       (SELECT id FROM specialists WHERE name = 'Pulmonologist'),
       (SELECT id FROM hospitals    WHERE name = 'Metro Health System'),
       'Respiratory & Sleep Medicine', 9, 4.6, 155
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Carlos Vega');

-- Endocrinologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Priya Nair',
       (SELECT id FROM specialists WHERE name = 'Endocrinologist'),
       (SELECT id FROM hospitals    WHERE name = 'Pacific Medical Center'),
       'Diabetes & Thyroid Disorders', 15, 4.9, 200
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Priya Nair');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Marcus Reid',
       (SELECT id FROM specialists WHERE name = 'Endocrinologist'),
       (SELECT id FROM hospitals    WHERE name = 'Northside Medical Center'),
       'Metabolic & Hormonal Disorders', 8, 4.5, 185
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Marcus Reid');

-- Rheumatologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Sofia Reyes',
       (SELECT id FROM specialists WHERE name = 'Rheumatologist'),
       (SELECT id FROM hospitals    WHERE name = 'Riverside Hospital'),
       'Autoimmune & Inflammatory Diseases', 11, 4.7, 190
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Sofia Reyes');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Alan Park',
       (SELECT id FROM specialists WHERE name = 'Rheumatologist'),
       (SELECT id FROM hospitals    WHERE name = 'Lakewood Regional Hospital'),
       'Arthritis & Connective Tissue Disorders', 7, 4.4, 170
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Alan Park');

-- Urologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. James Okafor',
       (SELECT id FROM specialists WHERE name = 'Urologist'),
       (SELECT id FROM hospitals    WHERE name = 'Sunview Community Hospital'),
       'Urologic Oncology', 14, 4.8, 210
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. James Okafor');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Linda Chu',
       (SELECT id FROM specialists WHERE name = 'Urologist'),
       (SELECT id FROM hospitals    WHERE name = 'Metro Health System'),
       'Female Urology & Pelvic Medicine', 10, 4.6, 195
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Linda Chu');

-- Ophthalmologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Raj Mehta',
       (SELECT id FROM specialists WHERE name = 'Ophthalmologist'),
       (SELECT id FROM hospitals    WHERE name = 'Pacific Medical Center'),
       'Retina & Vitreous Surgery', 18, 4.9, 230
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Raj Mehta');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Anne Fischer',
       (SELECT id FROM specialists WHERE name = 'Ophthalmologist'),
       (SELECT id FROM hospitals    WHERE name = 'Northside Medical Center'),
       'Glaucoma & Cornea', 13, 4.7, 205
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Anne Fischer');

-- Oncologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Samuel Grant',
       (SELECT id FROM specialists WHERE name = 'Oncologist'),
       (SELECT id FROM hospitals    WHERE name = 'Metro Health System'),
       'Medical Oncology', 20, 5.0, 300
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Samuel Grant');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Amara Diallo',
       (SELECT id FROM specialists WHERE name = 'Oncologist'),
       (SELECT id FROM hospitals    WHERE name = 'St. Mary''s Medical Center'),
       'Radiation Oncology', 16, 4.8, 275
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Amara Diallo');

-- Hematologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Mei Zhang',
       (SELECT id FROM specialists WHERE name = 'Hematologist'),
       (SELECT id FROM hospitals    WHERE name = 'Lakewood Regional Hospital'),
       'Hematologic Malignancies', 11, 4.7, 220
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Mei Zhang');

-- Nephrologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Omar Hassan',
       (SELECT id FROM specialists WHERE name = 'Nephrologist'),
       (SELECT id FROM hospitals    WHERE name = 'Riverside Hospital'),
       'Chronic Kidney Disease', 13, 4.6, 195
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Omar Hassan');

-- Allergists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Elena Russo',
       (SELECT id FROM specialists WHERE name = 'Allergist'),
       (SELECT id FROM hospitals    WHERE name = 'Sunview Community Hospital'),
       'Allergy, Asthma & Immunology', 9, 4.5, 140
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Elena Russo');

-- Additional Cardiologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Patricia Walsh',
       (SELECT id FROM specialists WHERE name = 'Cardiologist'),
       (SELECT id FROM hospitals    WHERE name = 'Northside Medical Center'),
       'Preventive Cardiology', 17, 4.9, 220
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Patricia Walsh');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Ethan Brooks',
       (SELECT id FROM specialists WHERE name = 'Cardiologist'),
       (SELECT id FROM hospitals    WHERE name = 'Riverside Hospital'),
       'Interventional Cardiology', 10, 4.7, 180
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Ethan Brooks');

-- Additional Neurologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Fatima Al-Amin',
       (SELECT id FROM specialists WHERE name = 'Neurologist'),
       (SELECT id FROM hospitals    WHERE name = 'Pacific Medical Center'),
       'Stroke & Cerebrovascular', 14, 4.8, 215
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Fatima Al-Amin');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Lucas Fernandez',
       (SELECT id FROM specialists WHERE name = 'Neurologist'),
       (SELECT id FROM hospitals    WHERE name = 'St. Mary''s Medical Center'),
       'Epilepsy & Movement Disorders', 8, 4.5, 190
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Lucas Fernandez');

-- Additional Dermatologists
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Aisha Patel',
       (SELECT id FROM specialists WHERE name = 'Dermatologist'),
       (SELECT id FROM hospitals    WHERE name = 'Metro Health System'),
       'Cosmetic & Medical Dermatology', 6, 4.6, 130
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Aisha Patel');

-- Additional Orthopedic Surgeons
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Connor Blake',
       (SELECT id FROM specialists WHERE name = 'Orthopedic Surgeon'),
       (SELECT id FROM hospitals    WHERE name = 'Lakewood Regional Hospital'),
       'Sports Medicine & Joint Replacement', 12, 4.7, 240
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Connor Blake');

-- Pediatrician
INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Yuki Tanaka',
       (SELECT id FROM specialists WHERE name = 'Pediatrician'),
       (SELECT id FROM hospitals    WHERE name = 'Sunview Community Hospital'),
       'Developmental Pediatrics', 10, 4.8, 120
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Yuki Tanaka');

INSERT INTO doctors (name, specialist_id, hospital_id, specialization, experience, rating, fees)
SELECT 'Dr. Nina Kowalski',
       (SELECT id FROM specialists WHERE name = 'Pediatrician'),
       (SELECT id FROM hospitals    WHERE name = 'Riverside Hospital'),
       'Pediatric Emergency Medicine', 7, 4.5, 110
WHERE NOT EXISTS (SELECT 1 FROM doctors WHERE name = 'Dr. Nina Kowalski');

-- ─── Availability Slots ───────────────────────────────────
-- Generate multiple slots per doctor over 7 upcoming days
-- Morning (09:00-10:00), Mid-morning (10:30-11:30), Afternoon (14:00-15:00), Late (16:00-17:00)

DO $$
DECLARE
  doc   RECORD;
  d     INT;
  times INT[][];
  t     INT[];
BEGIN
  times := ARRAY[
    ARRAY[9, 0,  10, 0],
    ARRAY[10, 30, 11, 30],
    ARRAY[14, 0,  15, 0],
    ARRAY[16, 0,  17, 0]
  ];

  FOR doc IN SELECT id FROM doctors
  LOOP
    FOR d IN 1..7
    LOOP
      FOREACH t SLICE 1 IN ARRAY times
      LOOP
        INSERT INTO availability_slots (doctor_id, available_date, start_time, end_time)
        VALUES (
          doc.id,
          CURRENT_DATE + (d || ' days')::INTERVAL,
          MAKE_TIME(t[1], t[2], 0),
          MAKE_TIME(t[3], t[4], 0)
        )
        ON CONFLICT DO NOTHING;
      END LOOP;
    END LOOP;
  END LOOP;
END $$;

-- ─── Users ────────────────────────────────────────────────
INSERT INTO users (email, password) VALUES
  ('alice.johnson@example.com',  'hashed_pw_alice'),
  ('bob.martinez@example.com',   'hashed_pw_bob'),
  ('carol.williams@example.com', 'hashed_pw_carol'),
  ('david.chen@example.com',     'hashed_pw_david'),
  ('emma.davis@example.com',     'hashed_pw_emma'),
  ('frank.thompson@example.com', 'hashed_pw_frank'),
  ('grace.anderson@example.com', 'hashed_pw_grace'),
  ('henry.wilson@example.com',   'hashed_pw_henry'),
  ('isabella.moore@example.com', 'hashed_pw_isabella'),
  ('james.taylor@example.com',   'hashed_pw_james'),
  ('karen.brown@example.com',    'hashed_pw_karen'),
  ('liam.garcia@example.com',    'hashed_pw_liam'),
  ('mia.rodriguez@example.com',  'hashed_pw_mia'),
  ('noah.lee@example.com',       'hashed_pw_noah'),
  ('olivia.harris@example.com',  'hashed_pw_olivia')
ON CONFLICT (email) DO NOTHING;

-- ─── Patients ─────────────────────────────────────────────
INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Alice Johnson', '1988-03-14', 'Female', '4151112222', 'MRN10001', 'A+', 'Married'
FROM users u WHERE u.email = 'alice.johnson@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Bob Martinez', '1975-07-22', 'Male', '5122223333', 'MRN10002', 'B+', 'Married'
FROM users u WHERE u.email = 'bob.martinez@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Carol Williams', '1992-11-05', 'Female', '3123334444', 'MRN10003', 'O-', 'Single'
FROM users u WHERE u.email = 'carol.williams@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'David Chen', '1983-06-18', 'Male', '6024445555', 'MRN10004', 'AB+', 'Married'
FROM users u WHERE u.email = 'david.chen@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Emma Davis', '2000-01-30', 'Female', '4045556666', 'MRN10005', 'A-', 'Single'
FROM users u WHERE u.email = 'emma.davis@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Frank Thompson', '1968-09-12', 'Male', '2166667777', 'MRN10006', 'O+', 'Divorced'
FROM users u WHERE u.email = 'frank.thompson@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Grace Anderson', '1995-04-27', 'Female', '4157778888', 'MRN10007', 'B-', 'Single'
FROM users u WHERE u.email = 'grace.anderson@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Henry Wilson', '1980-12-03', 'Male', '5128889999', 'MRN10008', 'AB-', 'Married'
FROM users u WHERE u.email = 'henry.wilson@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Isabella Moore', '1972-08-16', 'Female', '3129990000', 'MRN10009', 'O+', 'Widowed'
FROM users u WHERE u.email = 'isabella.moore@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'James Taylor', '1990-05-08', 'Male', '6020001111', 'MRN10010', 'A+', 'Married'
FROM users u WHERE u.email = 'james.taylor@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Karen Brown', '1985-02-19', 'Female', '4041112222', 'MRN10011', 'B+', 'Married'
FROM users u WHERE u.email = 'karen.brown@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Liam Garcia', '2003-10-24', 'Male', '2162223333', 'MRN10012', 'O-', 'Single'
FROM users u WHERE u.email = 'liam.garcia@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Mia Rodriguez', '1978-07-11', 'Female', '4153334444', 'MRN10013', 'A-', 'Divorced'
FROM users u WHERE u.email = 'mia.rodriguez@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Noah Lee', '1998-03-29', 'Male', '5124445555', 'MRN10014', 'AB+', 'Single'
FROM users u WHERE u.email = 'noah.lee@example.com'
ON CONFLICT (contact_number) DO NOTHING;

INSERT INTO patients (user_id, name, date_of_birth, gender, contact_number, medical_record_number, blood_group, marital_status)
SELECT u.id, 'Olivia Harris', '1965-12-01', 'Female', '3125556666', 'MRN10015', 'O+', 'Married'
FROM users u WHERE u.email = 'olivia.harris@example.com'
ON CONFLICT (contact_number) DO NOTHING;

-- ─── Patient History ──────────────────────────────────────
INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Seasonal allergies, mild asthma',
  'Appendectomy (2015)',
  'None in the past 5 years',
  'Flu vaccine (annual), Tdap, MMR, COVID-19',
  'Mother: Type 2 Diabetes; Father: Hypertension',
  'Non-smoker, occasional alcohol, exercises 3x/week'
FROM patients p WHERE p.medical_record_number = 'MRN10001'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Type 2 Diabetes, Hypertension',
  'Knee replacement (2020)',
  'Hospitalized for hypertensive crisis (2019)',
  'Flu vaccine (annual), Shingles, Pneumococcal, COVID-19',
  'Father: Heart Disease; Sibling: Type 2 Diabetes',
  'Former smoker (quit 2018), social drinker, sedentary lifestyle'
FROM patients p WHERE p.medical_record_number = 'MRN10002'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Anxiety disorder, Irritable Bowel Syndrome',
  'None',
  'None',
  'All standard childhood vaccines, COVID-19, Flu (annual)',
  'Mother: Anxiety, Depression; Maternal grandmother: Colon cancer',
  'Non-smoker, non-drinker, yoga 4x/week, vegetarian diet'
FROM patients p WHERE p.medical_record_number = 'MRN10003'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Hypercholesterolemia, GERD',
  'Cholecystectomy (2017)',
  'None',
  'Hepatitis B, Flu (annual), COVID-19',
  'Father: Stroke at 60; Mother: Hypercholesterolemia',
  'Non-smoker, moderate alcohol, desk-job, gym 2x/week'
FROM patients p WHERE p.medical_record_number = 'MRN10004'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Polycystic Ovary Syndrome (PCOS)',
  'None',
  'None',
  'HPV vaccine series, COVID-19, Flu (annual)',
  'Mother: PCOS, Thyroid disorder; No paternal family history available',
  'Non-smoker, light drinker, active runner, balanced diet'
FROM patients p WHERE p.medical_record_number = 'MRN10005'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Chronic Obstructive Pulmonary Disease (COPD), Atrial Fibrillation',
  'Hernia repair (2005), Cataract surgery (2022)',
  'COPD exacerbation requiring hospitalization (2021, 2023)',
  'Flu (annual), Pneumococcal, COVID-19, Shingles',
  'Father: COPD, Lung cancer; Mother: Atrial Fibrillation',
  'Smoker (40 pack-years), occasional alcohol, limited physical activity'
FROM patients p WHERE p.medical_record_number = 'MRN10006'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Eczema, Iron-deficiency anemia',
  'None',
  'None',
  'All standard vaccines, COVID-19, Flu (annual)',
  'Mother: Eczema, Psoriasis; Father: No known conditions',
  'Non-smoker, non-drinker, pilates 3x/week, lactose intolerant'
FROM patients p WHERE p.medical_record_number = 'MRN10007'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Rheumatoid Arthritis, Hypertension',
  'Total hip replacement (2022)',
  'Joint surgery admission (2022)',
  'Flu (annual), COVID-19 (boosted), Pneumococcal',
  'Mother: Rheumatoid Arthritis; Father: Hypertension, Heart Disease',
  'Non-smoker, non-drinker, swimming for joint health, anti-inflammatory diet'
FROM patients p WHERE p.medical_record_number = 'MRN10008'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Type 2 Diabetes, Chronic Kidney Disease (Stage 3), Hypertension',
  'Coronary artery bypass graft (2018)',
  'Hospitalized for acute kidney injury (2020), Cardiac event (2018)',
  'Flu (annual), COVID-19 (boosted), Pneumococcal, Shingles',
  'Husband: Heart disease (deceased); Son: Hypertension; Daughter: Type 2 Diabetes',
  'Former smoker (quit 2010), non-drinker, limited mobility, low-sodium diet'
FROM patients p WHERE p.medical_record_number = 'MRN10009'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Exercise-induced asthma, Mild depression',
  'None',
  'None',
  'All standard vaccines, COVID-19, Flu (annual)',
  'Father: Depression; Mother: Asthma',
  'Non-smoker, social drinker, marathon runner, CBT therapy ongoing'
FROM patients p WHERE p.medical_record_number = 'MRN10010'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Migraine disorder, Hypothyroidism',
  'Laparoscopic fibroid removal (2019)',
  'None',
  'All standard vaccines, COVID-19, Flu (annual), HPV series',
  'Mother: Hypothyroidism, Migraine; Sister: Autoimmune thyroid disease',
  'Non-smoker, non-drinker, meditation daily, desk job with ergonomic setup'
FROM patients p WHERE p.medical_record_number = 'MRN10011'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'No significant medical history',
  'Tonsillectomy (childhood)',
  'None',
  'All standard childhood vaccines, COVID-19, Flu (annual)',
  'Father: No known conditions; Mother: Mild hypertension',
  'Non-smoker, social drinker on weekends, basketball 4x/week, college student'
FROM patients p WHERE p.medical_record_number = 'MRN10012'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Fibromyalgia, Generalized Anxiety Disorder',
  'None',
  'Short-term psychiatric admission for anxiety crisis (2021)',
  'All standard vaccines, COVID-19, Flu (annual)',
  'Mother: Fibromyalgia; Father: Anxiety disorder; Sister: Depression',
  'Non-smoker, non-drinker, low-impact stretching, currently on SSRI'
FROM patients p WHERE p.medical_record_number = 'MRN10013'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Allergic rhinitis, Mild eczema',
  'None',
  'None',
  'All standard vaccines, COVID-19, Flu (annual)',
  'Father: Allergic asthma; Mother: Eczema',
  'Non-smoker, light drinker, gym 3x/week, avoids known allergens'
FROM patients p WHERE p.medical_record_number = 'MRN10014'
ON CONFLICT DO NOTHING;

INSERT INTO patient_history (patient_id, past_diagnoses, surgeries, hospital_admissions, immunization_records, family_medical_history, lifestyle_factors)
SELECT p.id,
  'Osteoporosis, Type 2 Diabetes, Glaucoma',
  'Hip fracture surgery (2023), Cataract surgery (bilateral, 2021)',
  'Hip fracture hospitalization (2023)',
  'Flu (annual), COVID-19 (boosted), Pneumococcal, Shingles, Tdap',
  'Husband: Diabetes (deceased); Daughter: Osteoporosis; Son: Glaucoma',
  'Non-smoker, non-drinker, daily walks, calcium & vitamin D supplementation, low-sugar diet'
FROM patients p WHERE p.medical_record_number = 'MRN10015'
ON CONFLICT DO NOTHING;
