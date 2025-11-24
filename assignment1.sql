show search_path;
set search_path to hospital;

--1. Retrieve the list of all male patients who were born after 1990, including their patient ID, first
--name, last name, and date of birth. 

select patient_id, first_name, last_name, date_of_birth from patients
where gender = 'M'
  and date_of_birth > '1990-12-31';

--2. Produce a report showing the ten most recent appointments in the system, ordered from the
--newest to the oldest. 

select appointment_id, patient_id, doctor_id, appointment_date, status from hospital.appointments
order by appointment_date desc
limit 10;

--3. Generate a report that shows all appointments along with the full names of the patients and
--doctors involved. 
 
select a.appointment_id, a.appointment_date, a.status,

    CONCAT(p.first_name, ' ', p.last_name) as patient_full_name,
    CONCAT(d.first_name, ' ', d.last_name) as doctor_full_name

from hospital.appointments a
join hospital.patients p 
    on a.patient_id = p.patient_id
join hospital.doctors d
    on a.doctor_id = d.doctor_id

order by a.appointment_date desc;


--4. Prepare a list that shows all patients together with any treatments they have received, ensuring
--that patients without treatments also appear in the results. 

select p.patient_id, p.first_name, p.last_name, t.treatment_id, t.treatment_type, t.outcome

from hospital.patients p
left join hospital.appointments a  
	on p.patient_id = a.patient_id
left join hospital.treatments t
	on a.appointment_id = t.appointment_id
order by t.treatment_id;
	
--5. Identify any treatments recorded in the system that do not have a matching appointment.  

select t.treatment_id, t.appointment_id 
from hospital.treatments t

where t.appointment_id is null;

--6. Create a summary that shows how many appointments each doctor has handled, ordered from
--the highest to the lowest count.

select COUNT(a.appointment_id) AS appointment_count, a.doctor_id,
    CONCAT(d.first_name, ' ', d.last_name) as doctor_full_name
from hospital.appointments a
join hospital.doctors d 
	on a.doctor_id = d.doctor_id 
group by  a.doctor_id, doctor_full_name
order by  appointment_count desc;
	
--7. Produce a list of doctors who have handled more than twenty appointments, showing their
--doctor ID, specialization, and total appointment count. 

select 
	d.doctor_id,
	CONCAT(d.first_name, ' ', d.last_name) AS doctor_full_name,
	d.specialization,
	COUNT(a.appointment_id) AS appointment_count
from hospital.doctors d 
join hospital.appointments a 
	on d.doctor_id = a.doctor_id 
group by  d.doctor_id, doctor_full_name, d.specialization
having count(a.appointment_id) > 20
order by appointment_count desc;

--8. Retrieve the details of all patients who have had appointments with doctors whose
--specialization is “Cardiology.”

SELECT 
    p.patient_id,
    p.first_name,
    p.last_name
from hospital.patients p
join hospital.appointments a
    on p.patient_id = a.patient_id
join hospital.doctors d
    on a.doctor_id = d.doctor_id
where d.specialization = 'Cardiology'
order by p.patient_id;

--9. Produce a list of patients who have at least one bill that remains unpaid. 
select 
	p.patient_id,
	p.first_name,
	p.last_name,
	count(b.outstanding_amount) as unpaid_bill_count
from hospital.patients p
join hospital.admissions a 
	on p.patient_id = a.patient_id 
join hospital.bills b 
	on a.admission_id = b.admission_id  
group by p.patient_id, p.first_name, p.last_name
having count(b.outstanding_amount)  >= 1
order by unpaid_bill_count desc;
	


--10. Retrieve all bills whose total amount is higher than the average total amount for all bills in
--the system. 

select
	b.bill_id,
	b.admission_id,
	b.total_amount,
	b.paid_amount,
	b.outstanding_amount
from hospital.bills b 
where b.total_amount > (
select AVG(b.total_amount)
from hospital.bills b )
order by  b.total_amount desc;

	

--11. For each patient in the database, identify their most recent appointment and list it along with
--the patient’s ID.
select
	a.appointment_id,
	a.appointment_date, 
	p.patient_id,
	p.first_name,
	p.last_name
from hospital.patients p 
join hospital.appointments a 
	on p.patient_id = a.patient_id 
order by p.patient_id,  a.appointment_date desc;
	

--12. For every appointment in the system, assign a sequence number that ranks each patient’s
--appointments from most recent to oldest. 
select 
    a.appointment_id,
    a.patient_id,
    a.doctor_id,
    a.appointment_date,
    ROW_NUMBER() over (
        partition by a.patient_id 
        order by a.appointment_date desc
    ) as appointment_rank
from hospital.appointments a
order by a.patient_id, appointment_rank;

--13. Generate a report showing the number of appointments per day for October 2021, including a
--running total across the month.

select 
    DATE(a.appointment_date) AS appointment_day,
    COUNT(a.appointment_id) AS daily_appointments,
    SUM(COUNT(a.appointment_id)) OVER (
        order by DATE(a.appointment_date)
    ) AS running_total
from hospital.appointments a
where a.appointment_date >= '2021-10-01'
  and a.appointment_date <  '2021-11-01'
group by DATE(a.appointment_date)
order by appointment_day;

--14. Using a temporary query structure, calculate the average, minimum, and maximum total bill
--amount, and then return these values in a single result set. 

with bill_stats AS (
    select
        AVG(total_amount) AS average_total,
        MIN(total_amount) AS minimum_total,
        MAX(total_amount) AS maximum_total
    from hospital.bills
)
select *
from bill_stats;

--15. Build a query that identifies all patients who currently have an outstanding balance, based on
--information from admissions and billing records.

select 
    p.patient_id,
    p.first_name,
    p.last_name,
    b.bill_id,
    b.total_amount,
    b.paid_amount,
    b.outstanding_amount
from hospital.patients p
join hospital.admissions a
    on p.patient_id = a.patient_id
join hospital.bills b
    on a.admission_id = b.admission_id
where b.outstanding_amount > 0
order by p.patient_id;


--16. Create a query that generates all dates from January 1 to January 15, 2021, and show how
--many appointments occurred on each of those dates.

with dates AS (
    select generate_series(
        '2021-01-01'::date,
        '2021-01-15'::date,
        interval '1 day'
    ) as appointment_date
)
select
    d.appointment_date,
    COUNT(a.appointment_id) as total_appointments
from dates d
left join hospital.appointments a
    on a.appointment_date = d.appointment_date
group by d.appointment_date
order by d.appointment_date;

--17. Add a new patient record to the Patients table, providing appropriate information for all
--required fields. 
insert into hospital.patients (
	patient_id,
    first_name,
    last_name,
    gender,
    date_of_birth,
    email,
    phone_number
) values (
	'p1001',
    'James',
    'Mwangi',
    'M',
    '1995-04-12',
    'james.mwangi@example.com',
    '0798383434'
);

select * from hospital.patients;

--18. Modify the appointments table so that any appointment with a NULL status is updated to
--show “Scheduled.” 

update hospital.appointments
set status = 'Scheduled'
where status IS NULL;


--19. Remove all prescription records that belong to appointments marked as “Cancelled.” 

delete from hospital.prescriptions
where appointment_id IN (
    select appointment_id
    from hospital.appointments
    where status = 'Cancelled'
);


--20. Create a stored procedure that adds a new record to the Doctors table

create function hospital.add_doctor(
    doctor_id text,
    first_name VARCHAR,
    last_name VARCHAR,
    specialization VARCHAR,
    email VARCHAR,
    phone_number VARCHAR
)
RETURNS TEXT AS $$
BEGIN
    insert into hospital.doctors(
        doctor_id, first_name, last_name, specialization, email, phone_number
    )
    values (
        doctor_id, first_name, last_name,
        specialization, email, phone_number
    );

    RETURN 'Doctor added successfully.';
END;
$$ LANGUAGE plpgsql;

SELECT hospital.add_doctor(
    1002,
    'Peter',
    'Mwangi',
    'Cardiology',
    'peter.mwangi@hospital.org',
    '0712345678'
);

--21. Create a stored procedure that records a new appointment and automatically performs
--validation before inserting.
create function hospital.add_appointment(
    appointment_id text,
    patient_id text,
    doctor_id text,
    appointment_date TIMESTAMP,
   	status VARCHAR,
    nurse_id text
)
RETURNS TEXT AS $$
DECLARE
    v_patient_exists INT;
    v_doctor_exists INT;
BEGIN
  
    SELECT COUNT(*) INTO v_patient_exists
    FROM hospital.patients
    WHERE patient_id = patient_id;

    IF v_patient_exists = 0 THEN
        RETURN 'Error: Patient does not exist.';
    END IF;

    SELECT COUNT(*) INTO v_doctor_exists
    FROM hospital.doctors
    WHERE doctor_id = doctor_id;

    IF v_doctor_exists = 0 THEN
        RETURN 'Error: Doctor does not exist.';
    END IF;

    INSERT INTO hospital.appointments (
        appointment_id, patient_id, doctor_id,
        appointment_date, status, nurse_id
    )
    VALUES (
        appointment_id, patient_id, doctor_id,
        appointment_date, status, nurse_id
    );

    RETURN 'Appointment added successfully.';
END;
$$ LANGUAGE plpgsql;

SELECT hospital.add_appointment(
    A1001,
    POO01,           
    D00O1,         
    '2025-02-10 10:30:00',
    'Scheduled',
    N0869
)