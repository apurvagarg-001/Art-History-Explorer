# Art History Explorer

## About the Project

Art History Explorer is a Database Management System (DBMS) project designed to organize and manage information related to artworks, artists, art movements, historical periods, museums, exhibitions, and geographical locations.

The project uses a relational database to maintain relationships between different art-history entities and provides efficient data retrieval, data integrity, and automated database operations.

## Technologies Used

- **Database:** MySQL 8.0
- **Tool:** MySQL Workbench
- **Language:** SQL
- **Concepts:** Database Design, ER Modelling, Normalization, Joins, Stored Procedures, Functions, Cursors, and Triggers.

## Project Phases

### Phase 1 – Case Study
- Defined the project scope and objectives.
- Identified entities and their attributes.
- Defined relationships, cardinalities, and business rules.

### Phase 2 – ER Modelling
- Designed individual and integrated ER models.
- Identified primary keys and foreign keys.
- Converted the ER design into a relational schema.

### Phase 3 – Database Normalization and Implementation
- Normalized the database up to **BCNF**.
- Implemented 15 relational tables.
- Applied primary key, foreign key, UNIQUE, NOT NULL, CHECK, and DEFAULT constraints.
- Inserted sample records.
- Implemented SQL JOIN queries and database verification queries.

### Phase 4 – Stored Programs and Automation
Implemented the following MySQL stored programs:

- **2 Cursors:** Artist Portfolio Report and Exhibition Status Refresh.
- **2 Stored Procedures:** Add Artwork and Cancel Exhibition.
- **2 Functions:** Calculate Artwork Age and Determine Exhibition Status.
- **2 Triggers:** Validate Artwork Display and Audit Exhibition Status Changes.
- Implemented exception handling using SQL handlers and `SIGNAL SQLSTATE '45000'`.

## Database Tables

The database consists of 15 normalized tables:

1. Artist
2. Location
3. ArtPeriod
4. Medium
5. HistoricalContext
6. Movement
7. Museum
8. Exhibition
9. Artwork
10. ArtworkImage
11. ArtworkArtist
12. ArtworkMovement
13. ArtworkMedium
14. MovementContext
15. ArtworkDisplay

An additional `ExhibitionStatusLog` table is created in Phase 4 for recording exhibition status changes.

## Repository Structure

```text
Art-History-Explorer/
│
├── Art_History_Explorer.sql
├── phase_3.sql
├── phase_4.sql
└── README.md
```

- `Art_History_Explorer.sql` – Combined project SQL implementation.
- `phase_3.sql` – Database creation, table implementation, sample data, constraints, and queries.
- `phase_4.sql` – Stored procedures, functions, cursors, triggers, and exception handling.
- `README.md` – Project documentation.

## How to Run the Project

1. Install MySQL 8.0 or later and open MySQL Workbench.
2. Clone or download this repository.
3. Open `phase_3.sql` in MySQL Workbench.
4. Execute Phase 3 to create the database, tables, and sample records.
5. Open `phase_4.sql` in a new SQL tab.
6. Execute Phase 4 to create and test the stored programs.

**Important:** Run Phase 3 before Phase 4 because Phase 4 depends on the database tables created in Phase 3. Check whether the Phase 3 script drops or resets an existing database before executing it.

## Key Learning Outcomes

- Understanding relational database design.
- Applying normalization up to BCNF.
- Implementing relationships using primary and foreign keys.
- Writing complex SQL queries using joins.
- Developing stored procedures and user-defined functions.
- Using cursors for row-by-row processing.
- Implementing triggers and exception handling.
- Maintaining data consistency and audit records.

---

**Project:** Art History Explorer  
**Subject:** Database Management Systems  
**DBMS:** MySQL
