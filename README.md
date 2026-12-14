# SQL Schema Design and Normalisation

Taking data models from the conceptual level down to working SQL: an ERD turned into a MySQL schema, an EER model mapped to a relational schema, and two messy tables normalised step by step to 3NF.

## Architecture

![SQL Schema Design and Normalisation architecture](docs/architecture.png)

From conceptual models to working MySQL: one physical schema, one EER mapping and two normalisations to 3NF.

## What I learnt / practised

- **ERD to physical schema**: turning entities, relationships and optionality into `CREATE TABLE` statements with the right data types, primary keys, composite keys and foreign keys
- **Business rules as constraints**: `CHECK` constraints (no negative fees, no movies before 1900), `DEFAULT` values and `NOT NULL` where the model demands it
- **Bridge tables**: resolving an M:N relationship (RENTAL ↔ VIDEO) with a DETAILRENTAL table keyed on both sides
- **Changing a live schema**: `ALTER TABLE` to add columns and domain constraints, `UPDATE` with arithmetic, conditional updates and a subquery
- **EER mapping**: supertype/subtype tables, enforcing a 1:1 with `UNIQUE`, and pointing a foreign key at a subtype so only valid rows can be referenced
- **Normalisation**: picking a primary key from sample data, spotting partial and transitive dependencies, and splitting tables through 1NF → 2NF → 3NF with dependency diagrams
- **Update anomalies**: concrete insertion, deletion and update anomalies, and why normalising removes them

## Tools and libraries

- SQL (MySQL 8 dialect)
- Crow's foot ERD / EER notation
- Dependency diagrams for normalisation

## Data

There are no external data files. The small sample datasets used for normalisation are written into the docs as tables:

- [docs/staffing_agency_normalisation.md](docs/staffing_agency_normalisation.md): staff hours worked on hotel contracts (4 rows)
- [docs/dental_appointments_normalisation.md](docs/dental_appointments_normalisation.md): dentist/patient appointments with surgery allocations (6 rows)

## Repo layout

```text
sql/
  elite_video_schema.sql                 DDL + updates + ALTERs for a DVD kiosk rental database
docs/
  parking_lot_relational_schema.md       EER model mapped to a relational schema
  staffing_agency_normalisation.md       1NF → 3NF with dependency diagrams
  dental_appointments_normalisation.md   Update anomalies, then 1NF → 3NF
  diagrams/                              Dependency diagrams for each step
```

## How to run

The SQL script is written for **MySQL 8.0.16 or later** (earlier versions parse `CHECK` constraints but don't enforce them).

```bash
# create an empty database and run the script
mysql -u root -p -e "CREATE DATABASE elitevideo;"
mysql -u root -p elitevideo < sql/elite_video_schema.sql
```

Or open `sql/elite_video_schema.sql` in MySQL Workbench, select a database, and run the whole script. It drops and recreates the tables each time, so it's safe to re-run.

The script creates the tables empty, so the `UPDATE` statements run without errors but change zero rows until you insert some sample movies, prices and rentals.

The normalisation write-ups are plain Markdown and render directly on GitHub.

## Key results or outputs

- **EliteVideo schema**: six tables (PRICE, MOVIE, VIDEO, MEMBERSHIP, RENTAL, DETAILRENTAL) with named PK, FK and CHECK constraints, then extended with `detail_dayslate`, `vid_status` (`IN`/`OUT`/`LOST`, default `IN`) and `price_rentdays` (default 3)
- **Parking lot**: six relations (STAFF, PARKINGLOT, SPACE, COVERED, UNCOVERED, BOOKING) mapped from the EER model
- **Staffing agency**: one table normalised into STAFF, WORK, CONTRACT and HOTEL (3NF)
- **Dental appointments**: one table normalised into DENTIST, SURGERY_ALLOCATION, APPOINTMENT and PATIENT (3NF), plus worked examples of all three anomaly types

## What I would explore next

- Add `INSERT` scripts with realistic sample data so every update can be tested end to end
- Write the 3NF designs as real DDL and check that the anomalies above can no longer happen
- Use a trigger or generated column to calculate `detail_dayslate` automatically instead of storing it by hand
- Take the designs further to BCNF and see whether any of them change
- Port the schema to PostgreSQL and compare how constraints and `ALTER TABLE` behave

---

Devendra Chaudhari
