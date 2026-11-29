# Dental appointments: update anomalies and normalising to 3NF

The table below lists dentist and patient appointment data. A patient is given an appointment at a specific time and date with a dentist located at a particular surgery. On each day of appointments, a dentist is allocated to one surgery for that day.

| staffNo | dentistName   | patNo | patName       | aptDate   | aptTime | surgeryNo |
|---------|---------------|-------|---------------|-----------|---------|-----------|
| S1011   | Tony Smith    | P100  | Gillian White | 12-Sep-23 | 10:00   | S15       |
| S1011   | Tony Smith    | P105  | Jill Bell     | 12-Sep-23 | 12:00   | S15       |
| S1024   | Helen Pearson | P108  | Ian MacKay    | 12-Sep-23 | 10:00   | S10       |
| S1024   | Helen Pearson | P108  | Ian MacKay    | 14-Sep-23 | 14:00   | S10       |
| S1032   | Robin Plevin  | P105  | Jill Bell     | 14-Sep-23 | 16:30   | S15       |
| S1021   | Robin Plevin  | P110  | John Walker   | 15-Sep-23 | 18:00   | S13       |

## Assumptions

- Each dentist has a different staffNo, and that gives us their name. I didn't use dentistName to identify a dentist because two dentists with different numbers, S1032 and S1021, are both called Robin Plevin.
- Each patient gets one specific patNo, and from that we can get their name.
- A patient is not tied to one dentist. Jill Bell (P105), for example, sees two different dentists (S1011 and S1032).
- A dentist works in one surgery each day. So if we know the dentist and the date, we know the surgery.
- A dentist can't see two patients at the same time. The dentist, date and time together point to one appointment.
- A patient can make more than one appointment, even on the same day, but not at the same time.
- I've shortened appointment date and time to aptDate and aptTime in the diagrams.

## Update anomalies

| Anomaly   | Example from the data |
|-----------|-----------------------|
| Insertion | A new dentist, S1040, joins the practice. We can't add them yet, because a row can't be added without an appointment date and time. The same is true for a new patient who hasn't booked anything, and for allocating a dentist to a surgery on a day when nobody has booked with them yet. |
| Deletion  | John Walker has only one appointment, on 15 Sep 23. If he cancels and that row is deleted, we don't just lose the appointment. We also lose the only record of patient P110, of dentist S1021 Robin Plevin, and of S1021 being in surgery S13 that day. |
| Update    | Tony Smith's name appears in two rows. If his name changes and only one row is updated, S1011 now has two names. Jill Bell's name has the same risk. The same thing happens with surgeries: if S1011 is moved from S15 to S10 on 12 Sep 23 and only one row changes, he's in two surgeries at once. |

## First Normal Form (1NF)

The table has no repeating groups and holds one value per cell, so it's already in 1NF. staffNo alone doesn't work as a key, as S1011 and S1024 both repeat. The date and time on their own don't work either, since some repeat. Every row is different when staffNo, aptDate and aptTime are combined, so those three together form the primary key. Since a patient can't have two appointments at the same time, (patNo, aptDate, aptTime) is also a candidate key, but I chose (staffNo, aptDate, aptTime) as the primary key.

Only two attributes need just part of this key: dentistName needs only staffNo, and surgeryNo needs only staffNo and aptDate. These are the partial dependencies. patName depends on patNo, which isn't part of the key, so that one is a transitive dependency.

![1NF APPOINTMENT](diagrams/dental_1nf_appointment.png)

## Second Normal Form (2NF)

For 2NF, I split out the two partial dependencies. dentistName went into a DENTIST table keyed on staffNo. surgeryNo went into a SURGERY_ALLOCATION table with (staffNo, aptDate) as the key, because the surgery depends on the dentist and the date. patNo depends on the full key, and patName depends on it only through patNo, so both stay in APPOINTMENT for now. APPOINTMENT is in 2NF, but patNo → patName is still a transitive dependency.

![2NF DENTIST](diagrams/dental_2nf_dentist.png)

![2NF SURGERY_ALLOCATION](diagrams/dental_2nf_surgery_allocation.png)

![2NF APPOINTMENT](diagrams/dental_2nf_appointment.png)

## Third Normal Form (3NF)

So I set up a PATIENT table for patName, with patNo as the key. patNo is used as a foreign key in APPOINTMENT so we can still tell which patient each appointment belongs to. APPOINTMENT also uses staffNo as a foreign key to DENTIST, and (staffNo, aptDate) as a foreign key to SURGERY_ALLOCATION, so each appointment is linked to the surgery the dentist is in that day. SURGERY_ALLOCATION uses staffNo as a foreign key to DENTIST. From there, each non-key attribute in each table depends only on that table's key, which means all four tables are in 3NF.

![3NF DENTIST](diagrams/dental_3nf_dentist.png)

![3NF SURGERY_ALLOCATION](diagrams/dental_3nf_surgery_allocation.png)

![3NF APPOINTMENT](diagrams/dental_3nf_appointment.png)

![3NF PATIENT](diagrams/dental_3nf_patient.png)
