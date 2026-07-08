-- task 1: table creation
drop table if exists public.employee;

create table public.employee (
id serial primary key,
name varchar,
status varchar
);

-- task 2: replicate the exact example given in the lecture
/*
instructions for replication:
open two parallel query windows (session 1 and session 2) side-by-side.
execute these commands in order to see how rows update transaction ids.

--- first transaction block ---
session 1:
begin;
select txid_current();
insert into public.employee ("name", status) values ('alice', 'not fired');
select *, xmin, xmax from public.employee e;
commit;

session 2:
begin;
select *, xmin, xmax from public.employee e;
commit;

--- second transaction block ---
session 1:
begin;
select *, xmin, xmax from public.employee e;

session 2:
begin;
select txid_current();
delete from public.employee where id = 1;
commit;

session 1:
select *, xmin, xmax from public.employee e;
commit;

-- insert row again to keep data for the third block
insert into public.employee ("name", status) values ('alice', 'not fired');

--- third transaction block ---
session 1:
begin;
select *, xmin, xmax from public.employee e;

session 2:
begin;
select txid_current();
update public.employee set status = 'fired' where id = 2;
select *, xmin, xmax from public.employee e;
commit;

session 1:
select *, xmin, xmax from public.employee e;
commit;
*/

-- task 3: change isolation level to repeatable read
-- run this command in both session windows:
-- set transaction isolation level repeatable read;

-- task 4: check your current isolation level in each session
show transaction_isolation;

-- task 5: recreate employee table and redo task 2 with cmin and cmax system columns
/*
to execute this task, run task 1 to drop and recreate the table.
then run the first, second, and third transaction blocks exactly as written above, 
but modify every select statement to include cmin and cmax:
select *, xmin, xmax, cmin, cmax from public.employee e;

question: what changed?
answer:
when adding cmin and cmax, two new internal system columns appear in the query output.
while xmin and xmax track the global transaction IDs responsible for creating or deleting a row version, cmin and cmax represent the command identifier sequence numbers.
they track the exact execution index of a dml query within that specific transaction block, starting at 0 for the first statement.
this allows postgresql to keep track of row visibility when multiple separate statements modify or reference data inside the exact same begin...commit block.
*/

-- task 6: cause serialization anomaly under standard level and serializable level
/*
instructions to simulate anomaly:
insert initial rows to test:
insert into public.employee (name, status) values ('bob', 'active'), ('charlie', 'active');

step 6a: test under standard isolation level (read committed)
session 1:
begin;
select sum(id) from public.employee where status = 'active';
session 2:
begin;
select sum(id) from public.employee where status = 'active';
session 1:
insert into public.employee (name, status) values ('david', 'active');
session 2:
insert into public.employee (name, status) values ('eva', 'active');
session 1:
commit;
session 2:
commit;
observation: both transactions successfully commit without errors under read committed.

step 6b: test under serializable isolation level
session 1:
begin transaction isolation level serializable;
select sum(id) from public.employee where status = 'active';
session 2:
begin transaction isolation level serializable;
select sum(id) from public.employee where status = 'active';
session 1:
insert into public.employee (name, status) values ('david', 'active');
session 2:
insert into public.employee (name, status) values ('eva', 'active');
session 1:
commit;
session 2:
commit;

question: what happened?
answer:
under the serializable isolation level, the second transaction fails on commit and throws a serialization failure error:
"error: 40001: could not serialize access due to read/write dependencies among transactions"
postgresql actively monitors read and write dependencies across the concurrent sessions.
because letting both transactions commit would create a non-serializable state where each write depends on data read before the other session's write took place, postgresql automatically terminates and rolls back session 2 completely to protect data consistency.
*/

-- task 7: lost update database anomaly under read committed
/*
instructions to simulate lost update:
session 1:
begin transaction isolation level read committed;
update public.employee set status = 'fired' where id = 2;

session 2:
begin transaction isolation level read committed;
update public.employee set status = 'promoted' where id = 2;

observation: session 2 immediately freezes and hangs. it waits for session 1 to release its row lock.

session 1:
commit;

observation: session 2 instantly unblocks, evaluates the row, and completes its execution.

session 2:
commit;

question: what happened? what do you think are the downsides of the approach that postgres took to handle this anomaly?
answer:
what happened:
under read committed, postgresql applies row-level locking.
when session 2 tries to update the exact same row currently held by an uncommitted transaction in session 1, it is forced to wait.
once session 1 commits, session 2 wakes up, re-reads the updated row, and applies its own update.
this completely overwrites and obliterates the value saved by session 1, resulting in a lost update.

downsides of this approach:
1. performance bottlenecks and latency: forcing concurrent operations to stop and wait for row locks introduces heavy delays and limits overall application throughput in high-concurrency systems.
2. deadlock vulnerabilities: if transaction a locks row 1 and requests row 2, while transaction b locks row 2 and requests row 1, the two sessions will lock each other indefinitely.
the database remains frozen until postgresql forcefully kills one of the active queries to resolve the loop.
*/