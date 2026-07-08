-- Task 1
DROP TABLE IF EXISTS public.employee;

CREATE TABLE public.employee (
id serial PRIMARY KEY,
name varchar,
status varchar);

-- TASK 2 & 5: Simulation & System Columns Evaluation [cite: 10, 21]
BEGIN;
SELECT txid_current();
INSERT INTO public.employee ("name", status) VALUES ('Alice', 'Not fired');
SELECT *, xmin, xmax, cmin, cmax FROM public.employee;
COMMIT;

SELECT *, xmin, xmax, cmin, cmax FROM public.employee;

BEGIN;
SELECT *, xmin, xmax, cmin, cmax FROM public.employee;
-- Keep this transaction open, now go to Session 2

BEGIN;
SELECT txid_current();
DELETE FROM public.employee WHERE id = 1;
SELECT *, xmin, xmax, cmin, cmax FROM public.employee; 
COMMIT;

SELECT *, xmin, xmax, cmin, cmax FROM public.employee;
COMMIT;

INSERT INTO public.employee (name, status) VALUES ('Bob', 'Active'), ('Charlie', 'Active');

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT SUM(id) FROM public.employee WHERE status = 'Active'; -- Reads table

BEGIN TRANSACTION ISOLATION LEVEL SERIALIZABLE;
SELECT SUM(id) FROM public.employee WHERE status = 'Active'; -- Reads table

INSERT INTO public.employee (name, status) VALUES ('David', 'Active'); -- Modifies based on previous read

INSERT INTO public.employee (name, status) VALUES ('Eva', 'Active'); -- Modifies based on previous read

COMMIT; -- Succeeds
COMMIT; -- ERROR!

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
UPDATE public.employee SET status = 'Fired' WHERE id = 2;
-- Do not commit yet! Go to Session 2

BEGIN TRANSACTION ISOLATION LEVEL READ COMMITTED;
UPDATE public.employee SET status = 'Promoted' WHERE id = 2; 
-- Notice that Session 2 HANGS (freezes) and waits.

COMMIT;

COMMIT;

/*
QUESTION 5: 
Recreate employee table and redo the second task but modify the code so that 
select statements would now include cmin and cmax system columns. What changed? [cite: 21, 22]

ANSWER: 
While 'xmin' and 'xmax' track the global Transaction IDs responsible for creating 
or deleting a row, 'cmin' and 'cmax' track the internal Command Identifier. 
They show the exact sequence number of the SQL query executing inside that specific 
transaction block (starting at 0). This allows Postgres to understand row visibility 
between multiple separate commands in the same BEGIN...COMMIT block.
*/


-- ----------------------------------------------------------------------------
-- TASK 6: Serialization Anomaly [cite: 23, 24]
-- ----------------------------------------------------------------------------
/*
QUESTION 6: 
Change your isolation level to serializable and try to cause serialization anomaly 
one more time. What happened? [cite: 24]

ANSWER: 
When both concurrent sessions were switched to SERIALIZABLE, PostgreSQL actively 
monitored the read/write dependencies between the transactions. Instead of letting 
both proceed and create an inconsistent state, Postgres intercepted the conflict, 
threw a strict serialization failure error:
"ERROR: could not serialize access due to read/write dependencies among transactions"
and forcefully rolled back the second transaction completely to preserve data integrity.
*/


-- ----------------------------------------------------------------------------
-- TASK 7: Lost Update Anomaly [cite: 25]
-- ----------------------------------------------------------------------------
/*
QUESTION 7: 
Set your isolation level to read committed. Try to cause a lost update database 
anomaly on the employee table. What happened? What do you think are the 
downsides of the approach that Postgres took to handle this anomaly? [cite: 25, 26]

ANSWER: 
* What happened: Under READ COMMITTED, when both sessions tried to UPDATE the exact 
  same row simultaneously, the second transaction was forced to pause and wait until 
  the first transaction committed. Once unblocked, the second transaction overwrote 
  the first transaction's changes, resulting in a "lost update."
  
* Downsides to PostgreSQL's approach: 
  1. Performance and Latency: Forcing concurrent transactions to wait on row-level 
     locks creates major performance bottlenecks and introduces latency in high-traffic, 
     real-world applications.
  2. Risk of Deadlocks: If Transaction 1 locks Row A and waits for Row B, while 
     Transaction 2 locks Row B and waits for Row A, the system completely freezes 
     until Postgres actively terminates one of the queries to break the loop.
*/