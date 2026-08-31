/* ============================================================
   PRACTICE FILE: SUBQUERIES, CTEs AND JOINS
   Scenario: Merchant Navy Operations
   Tables: Ships -> Sailors -> VoyageLogs
   ============================================================
   Ships      : the vessels operated by the shipping company
   Sailors    : crew members, each posted on one ship
   VoyageLogs : each sailor's logged duty record for a voyage

   Write the SQL query below each question.
   ============================================================ */
Create database Navy;
use navy;
/* ------------------------------------------------------------
   TABLE 1: Ships (Parent table)
   ------------------------------------------------------------ */

CREATE TABLE Ships (
    ship_id INT PRIMARY KEY,
    ship_name VARCHAR(50) NOT NULL UNIQUE,
    ship_type VARCHAR(30) NOT NULL,
    capacity_tons INT CHECK (capacity_tons > 0),
    built_year INT CHECK (built_year >= 1950)
);

INSERT INTO Ships VALUES
(1, 'MV Sagar Kanya', 'Cargo', 45000, 2005),
(2, 'MV Ratna Prabha', 'Tanker', 62000, 1998),
(3, 'MV Nilgiri Express', 'Container', 38000, 2012),
(4, 'MV Coromandel Star', 'Bulk Carrier', 55000, 2001),
(5, 'MV Konkan Voyager', 'Cargo', 30000, 2016);

select * from Ships;

/* ------------------------------------------------------------
   TABLE 2: Sailors (Child of Ships)
   ------------------------------------------------------------ */

CREATE TABLE Sailors (
    sailor_id INT PRIMARY KEY,
    sailor_name VARCHAR(50) NOT NULL,
    rank_name VARCHAR(30) NOT NULL,
    ship_id INT,
    age INT CHECK (age >= 18),
    email VARCHAR(100) UNIQUE,
    FOREIGN KEY (ship_id) REFERENCES Ships(ship_id)
);

INSERT INTO Sailors VALUES
(101, 'Ravi Kumar', 'Captain', 1, 42, 'ravi.kumar@merchantnavy.com'),
(102, 'Aman Gupta', 'Deck Officer', 1, 29, 'aman.gupta@merchantnavy.com'),
(103, 'Priya Sharma', 'Engineer', 2, 35, 'priya.sharma@merchantnavy.com'),
(104, 'Karan Mehta', 'Captain', 2, 47, 'karan.mehta@merchantnavy.com'),
(105, 'Sneha Iyer', 'Deck Officer', 3, 27, 'sneha.iyer@merchantnavy.com'),
(106, 'Rohit Verma', 'Engineer', 3, 33, 'rohit.verma@merchantnavy.com'),
(107, 'Divya Nair', 'Captain', 4, 45, 'divya.nair@merchantnavy.com'),
(108, 'Anjali Singh', 'Deck Officer', 4, 26, 'anjali.singh@merchantnavy.com'),
(109, 'Vikram Rao', 'Engineer', 5, 31, 'vikram.rao@merchantnavy.com'),
(110, 'Neha Joshi', 'Captain', 5, 39, 'neha.joshi@merchantnavy.com');

select * from Sailors;
/* ------------------------------------------------------------
   TABLE 3: VoyageLogs (Child of Sailors)
   ------------------------------------------------------------ */

CREATE TABLE VoyageLogs (
    log_id INT PRIMARY KEY,
    sailor_id INT,
    voyage_date DATE,
    distance_covered_nm INT CHECK (distance_covered_nm >= 0),
    hours_on_duty INT CHECK (hours_on_duty BETWEEN 0 AND 24),
    cargo_handled_tons DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (sailor_id) REFERENCES Sailors(sailor_id)
);

INSERT INTO VoyageLogs VALUES
(1, 101, '2026-05-01', 1200, 10, 500.00),
(2, 101, '2026-05-08', 950, 8, 300.00),
(3, 102, '2026-05-01', 1200, 12, 0.00),
(4, 102, '2026-05-08', 950, 9, 0.00),
(5, 103, '2026-05-02', 1600, 11, 800.00),
(6, 104, '2026-05-02', 1600, 14, 0.00),
(7, 104, '2026-05-09', 1100, 10, 0.00),
(8, 105, '2026-05-03', 700, 7, 200.00),
(9, 106, '2026-05-03', 700, 9, 650.00),
(10, 106, '2026-05-10', 900, 10, 400.00),
(11, 107, '2026-05-04', 1400, 13, 0.00),
(12, 108, '2026-05-04', 1400, 8, 0.00),
(13, 108, '2026-05-11', 1000, 6, 0.00),
(14, 109, '2026-05-05', 500, 6, 900.00),
(15, 110, '2026-05-05', 500, 12, 0.00),
(16, 110, '2026-05-12', 1300, 11, 0.00);
select * from voyageLogs;
-- Note: Deck Officers and Captains have 0 cargo_handled_tons in most rows
-- since cargo handling is primarily logged for Engineers -- useful for
-- filtering and comparison questions.


/* ============================================================
   SECTION A: SUBQUERY IN WHERE CLAUSE
   ============================================================ */

-- Q1. Find all sailors who work on the ship 'MV Sagar Kanya'.
select sailor_id,sailor_name
from Sailors
Where ship_id=
(select ship_id
from Ships
Where ship_name='MV Sagar Kanya');

-- Q2. Find the ship details where sailor 'Priya Sharma' is posted.

select *
from Ships
where ship_id = (
select ship_id
from Sailors
where sailor_name = 'Priya Sharma'
);

-- Q3. Find all voyage logs of the sailor with the highest age.
select *
from VoyageLogs
where sailor_id = 
(select sailor_id
from Sailors
where age = (select  MAX(age) from Sailors)
);

-- Q4. Find the ship that was built in the same year as 'MV Ratna Prabha'.
select *
from Ships
where built_year = 
(select built_year
from Ships
where ship_name = 'MV Ratna Prabha'
);

-- Q5. Find all sailors whose age is greater than the age of 'Anjali Singh'.
select *
from Sailors
where age > 
(select age
from Sailors
where sailor_name = 'Anjali Singh'
);

-- Q6. Find all voyage logs belonging to the sailor who has rank 'Captain'
--     and works on ship_id 1.
select *
from VoyageLogs
where sailor_id=
(select sailor_id
from Sailors
where rank_name='Captain'
And ship_id=1);

-- Q7. Find the sailor(s) who logged the maximum distance_covered_nm in a
--     single voyage (use a subquery with MAX).
select *
from Sailors
where sailor_id IN 
(select sailor_id
from VoyageLogs
where distance_covered_nm = (
select MAX(distance_covered_nm)
from VoyageLogs));

-- Q8. Find all ships whose capacity_tons is greater than the capacity of
--     'MV Konkan Voyager'.
select *
from Ships
where capacity_tons > 
(select capacity_tons
from Ships
where ship_name = 'MV Konkan Voyager'
);

-- Q9. Find the sailor with the lowest age on the ship 'MV Nilgiri Express'.
select sailor_name,age
from Sailors
where ship_id = (
select ship_id
from Ships
where ship_name = 'MV Nilgiri Express'
)
order by age asc
limit 1;

-- Q10. Find all voyage logs where hours_on_duty is greater than the average
--      hours_on_duty across all logs.
select *
from VoyageLogs
where hours_on_duty > (
select avg(hours_on_duty)
from VoyageLogs
);


/* ============================================================
   SECTION B: SUBQUERY WITH IN (MULTIPLE VALUES)
   ============================================================ */

-- Q11. Find all sailors who work on ships of type 'Cargo'.
select *
from Sailors
where ship_id in (
select ship_id
from Ships
where ship_type = 'Cargo'
);

-- Q12. Find all voyage logs of sailors whose rank is 'Engineer'.
select *
from VoyageLogs
where sailor_id in (
    select sailor_id
    from Sailors
    where rank_name = 'Engineer'
);

-- Q13. Find all ships that have at least one sailor aged above 40.
select *
from Ships
where ship_id in (
    select ship_id
    from Sailors
    where age > 40
);

-- Q14. Find all sailors who have logged a voyage with hours_on_duty
--      greater than 12.
select *
from Sailors
where sailor_id in (
    select sailor_id
    from VoyageLogs
    where hours_on_duty > 12
);

-- Q15. Find all sailors who belong to ships built after the year 2005.
select *
from Sailors
where ship_id in (
    select ship_id
    from Ships
    where built_year > 2005
);

-- Q16. Find all voyage logs of sailors who work on 'MV Ratna Prabha' or
--      'MV Coromandel Star'.
select *
from VoyageLogs
where sailor_id in (
    select sailor_id
    from Sailors
    where ship_id in (
        select ship_id
        from Ships
        where ship_name in ('MV Ratna Prabha', 'MV Coromandel Star')
    )
);

-- Q17. Find all ships that have at least one sailor with the rank
--      'Captain'.
select *
from Ships
where ship_id in (
    select ship_id
    from Sailors
    where rank_name = 'Captain');

-- Q18. Find all sailors who have logged at least one voyage with
--      cargo_handled_tons greater than 500.
select *
from Sailors
where sailor_id in (
    select sailor_id
    from VoyageLogs
    where cargo_handled_tons > 500
);

-- Q19. Find all sailors whose ship_id is among the ships with
--      capacity_tons greater than 40000.
select *
from Sailors
where ship_id in (
    select ship_id
    from Ships
    where capacity_tons > 40000
);

-- Q20. Find all voyage logs where the sailor_id belongs to sailors
--      younger than 30.
select *
from VoyageLogs
where sailor_id in (
    select sailor_id
    from Sailors
    where age < 30
);


/* ============================================================
   SECTION C: BASIC CTE
   ============================================================ */

-- Q21. Using a CTE, find the total distance covered by each sailor
--      across all voyages.
WITH SailorDistance AS
(
    SELECT s.sailor_name,
           SUM(v.distance_covered_nm) AS Total_distance
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sd.Total_distance
FROM SailorDistance sd
INNER JOIN Sailors s
ON sd.sailor_name = s.sailor_name
ORDER BY Total_distance DESC;


-- Q22. Using a CTE, find the total hours on duty logged by each sailor.
WITH SailorHours AS
(
    SELECT s.sailor_name,
           SUM(v.hours_on_duty) AS Total_hours
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sh.Total_hours
FROM SailorHours sh
INNER JOIN Sailors s
ON sh.sailor_name = s.sailor_name
ORDER BY Total_hours DESC;

-- Q23. Using a CTE, find sailors whose total cargo handled is greater
--      than 500 tons.
WITH SailorCargo AS
(
    SELECT s.sailor_name,
           SUM(v.cargo_handled_tons) AS Total_cargo
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sc.Total_cargo
FROM SailorCargo sc
INNER JOIN Sailors s
ON sc.sailor_name = s.sailor_name
WHERE sc.Total_cargo > 500
ORDER BY Total_cargo DESC;

-- Q24. Using a CTE, find the average distance covered per voyage for
--      each sailor.
WITH SailorAverageDistance AS
(
    SELECT s.sailor_name,
           AVG(v.distance_covered_nm) AS Average_distance
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sad.Average_distance
FROM SailorAverageDistance sad
INNER JOIN Sailors s
ON sad.sailor_name = s.sailor_name
ORDER BY Average_distance DESC;

-- Q25. Using a CTE, find the number of voyage logs recorded for each
--      sailor.
WITH SailorVoyages AS
(
    SELECT s.sailor_name,
           COUNT(v.log_id) AS Total_voyages
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sv.Total_voyages
FROM SailorVoyages sv
INNER JOIN Sailors s
ON sv.sailor_name = s.sailor_name
ORDER BY Total_voyages DESC;

-- Q26. Using a CTE, find sailors whose average hours_on_duty is more
--      than 9.
WITH SailorAverageHours AS
(
    SELECT s.sailor_name,
           AVG(v.hours_on_duty) AS Average_hours
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sah.Average_hours
FROM SailorAverageHours sah
INNER JOIN Sailors s
ON sah.sailor_name = s.sailor_name
WHERE sah.Average_hours > 9
ORDER BY Average_hours DESC;

-- Q27. Using a CTE, find the maximum distance covered in a single
--      voyage by each sailor.
WITH SailorMaxDistance AS
(
    SELECT s.sailor_name,
           MAX(v.distance_covered_nm) AS Maximum_distance
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, smd.Maximum_distance
FROM SailorMaxDistance smd
INNER JOIN Sailors s
ON smd.sailor_name = s.sailor_name
ORDER BY Maximum_distance DESC;
-- Q28. Using a CTE, find the total cargo handled per sailor, showing
--      only sailors with more than 0 tons handled.
WITH SailorCargo AS
(
    SELECT s.sailor_name,
           SUM(v.cargo_handled_tons) AS Total_cargo
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, sc.Total_cargo
FROM SailorCargo sc
INNER JOIN Sailors s
ON sc.sailor_name = s.sailor_name
WHERE sc.Total_cargo > 0
ORDER BY Total_cargo DESC;
-- Q29. Using a CTE, find the minimum hours_on_duty logged by each
--      sailor.
WITH SailorMinimumHours AS
(
    SELECT s.sailor_name,
           MIN(v.hours_on_duty) AS Minimum_hours
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_name
)
SELECT s.sailor_name, smh.Minimum_hours
FROM SailorMinimumHours smh
INNER JOIN Sailors s
ON smh.sailor_name = s.sailor_name
ORDER BY Minimum_hours ASC;

-- Q30. Using a CTE, find the total number of voyages logged on each
--      voyage_date.
WITH VoyageDateCount AS
(
    SELECT voyage_date,
           COUNT(log_id) AS Total_voyages
    FROM VoyageLogs
    GROUP BY voyage_date
)
SELECT voyage_date, Total_voyages
FROM VoyageDateCount
ORDER BY voyage_date ASC;


/* ============================================================
   SECTION D: CTE WITH JOINS
   ============================================================ */

-- Q31. Using a CTE, find each sailor's name, ship name, and total
--      distance covered.
WITH SailorDistance AS
(
    SELECT s.sailor_id,
           SUM(v.distance_covered_nm) AS Total_distance
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_id
)
SELECT s.sailor_name,
       sh.ship_name,
       sd.Total_distance
FROM SailorDistance sd
INNER JOIN Sailors s
ON sd.sailor_id = s.sailor_id
INNER JOIN Ships sh
ON s.ship_id = sh.ship_id
ORDER BY Total_distance DESC;
  

-- Q32. Using a CTE, find each ship's name along with the total cargo
--      handled by all its sailors combined.
with ShipCargo as
(
    select s.ship_id,
           sum(v.cargo_handled_tons) as Total_cargo
    from Sailors s
    inner join VoyageLogs v
    on s.sailor_id = v.sailor_id
    group by s.ship_id
)
select sh.ship_name,
       sc.Total_cargo
from ShipCargo sc
inner join Ships sh
on sc.ship_id = sh.ship_id
order by Total_cargo desc;

-- Q33. Using a CTE, find each sailor's name, rank, and total hours on
--      duty, joined with their ship name.
WITH SailorHours AS
(
    SELECT s.sailor_id,
           SUM(v.hours_on_duty) AS Total_hours
    FROM Sailors s
    INNER JOIN VoyageLogs v
    ON s.sailor_id = v.sailor_id
    GROUP BY s.sailor_id
)
SELECT s.sailor_name,
       s.rank_name,
       sh.ship_name,
       shh.Total_hours
FROM SailorHours shh
INNER JOIN Sailors s
ON shh.sailor_id = s.sailor_id
INNER JOIN Ships sh
ON s.ship_id = sh.ship_id
ORDER BY Total_hours DESC;

-- Q34. Using a CTE, find ships whose combined total distance covered
--      (by all sailors) is greater than 2000 nautical miles.
with ShipDistance as
(
    select s.ship_id,
           sum(v.distance_covered_nm) as Total_distance
    from Sailors s
    inner join VoyageLogs v
    on s.sailor_id = v.sailor_id
    group by s.ship_id
)
select sh.ship_name,
       sd.Total_distance
from ShipDistance sd
inner join Ships sh
on sd.ship_id = sh.ship_id
where sd.Total_distance > 2000
order by Total_distance desc;

-- Q35. Using a CTE, find each sailor's name and average hours on duty,
--      along with the ship type they work on.
with SailorHours as
(
    select sailor_id,
           avg(hours_on_duty) as Average_hours
    from VoyageLogs
    group by sailor_id
)
select s.sailor_name,
       sh.ship_name,
       shh.Average_hours
from SailorHours shh
inner join Sailors s
on shh.sailor_id = s.sailor_id
inner join Ships sh
on s.ship_id = sh.ship_id
order by Average_hours desc;

-- Q36. Using a CTE, find each ship's name and the number of voyage
--      logs recorded by sailors on that ship.
with ShipLogs as
(
    select s.ship_id,
           count(v.log_id) as Total_logs
    from Sailors s
    inner join VoyageLogs v
    on s.sailor_id = v.sailor_id
    group by s.ship_id
)
select sh.ship_name,
       sl.Total_logs
from ShipLogs sl
inner join Ships sh
on sl.ship_id = sh.ship_id
order by Total_logs desc;

-- Q37. Using a CTE, find sailors whose total distance covered is above
--      the average total distance across all sailors (join required
--      to show ship name too).
with SailorDistance as
(
    select sailor_id,
           sum(distance_covered_nm) as Total_distance
    from VoyageLogs
    group by sailor_id
),
AverageDistance as
(
    select avg(Total_distance) as Average_distance
    from SailorDistance
)
select s.sailor_name,
       sh.ship_name,
       sd.Total_distance
from SailorDistance sd
inner join Sailors s
on sd.sailor_id = s.sailor_id
inner join Ships sh
on s.ship_id = sh.ship_id
cross join AverageDistance ad
where sd.Total_distance > ad.Average_distance
order by Total_distance desc;

-- Q38. Using a CTE, find each rank (Captain, Deck Officer, Engineer)
--      along with the total cargo handled by sailors of that rank.
with RankCargo as
(
    select s.rank_name,
           sum(v.cargo_handled_tons) as Total_cargo
    from Sailors s
    inner join VoyageLogs v
    on s.sailor_id = v.sailor_id
    group by s.rank_name
)
select rank_name,
       Total_cargo
from RankCargo
order by Total_cargo desc;

-- Q39. Using a CTE, find each ship's name and its youngest sailor's age.
with YoungestSailor as
(
    select ship_id,
           min(age) as Youngest_age
    from Sailors
    group by ship_id
)
select sh.ship_name,
       ys.Youngest_age
from YoungestSailor ys
inner join Ships sh
on ys.ship_id = sh.ship_id
order by Youngest_age;

-- Q40. Using a CTE, find each sailor's name, ship name, and total
--      contribution (distance_covered_nm + cargo_handled_tons).
with SailorContribution as
(
    select sailor_id,
           sum(distance_covered_nm + cargo_handled_tons) as Total_contribution
    from VoyageLogs
    group by sailor_id
)
select s.sailor_name,
       sh.ship_name,
       sc.Total_contribution
from SailorContribution sc
inner join Sailors s
on sc.sailor_id = s.sailor_id
inner join Ships sh
on s.ship_id = sh.ship_id
order by Total_contribution desc;


/* ============================================================
   SECTION E: JOINS (WITH GROUP BY / HAVING)
   ============================================================ */

-- Q41. List every sailor along with the name of the ship they work on.


SELECT s.sailor_name,
       sh.ship_name
FROM Sailors s
INNER JOIN Ships sh
ON s.ship_id = sh.ship_id;

-- Q42. Find the total number of sailors posted on each ship.



SELECT sh.ship_name,
       COUNT(s.sailor_id) AS Total_sailors
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
GROUP BY sh.ship_id, sh.ship_name;


-- Q43. Find ships that have more than 2 sailors.
SELECT sh.ship_name,
       COUNT(s.sailor_id) AS Total_sailors
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
GROUP BY sh.ship_id, sh.ship_name
HAVING COUNT(s.sailor_id) > 2;

-- Q44. Find the total distance covered by each ship (joining all three
--      tables).
SELECT sh.ship_name,
       SUM(v.distance_covered_nm) AS Total_distance
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY sh.ship_id, sh.ship_name;

-- Q45. Find ships whose total distance covered is more than 2500
--      nautical miles.
SELECT sh.ship_name,
       SUM(v.distance_covered_nm) AS Total_distance
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY sh.ship_id, sh.ship_name
HAVING SUM(v.distance_covered_nm) > 2500;

-- Q46. Find the total cargo handled by each rank across all ships.
SELECT s.rank_name,
       SUM(v.cargo_handled_tons) AS Total_cargo
FROM Sailors s
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY s.rank_name;

-- Q47. Find ranks where the average hours_on_duty is greater than 9.
SELECT s.rank_name,
       AVG(v.hours_on_duty) AS Average_hours
FROM Sailors s
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY s.rank_name
HAVING AVG(v.hours_on_duty) > 9;

-- Q48. Find the number of voyage logs recorded for each ship.
SELECT sh.ship_name,
       COUNT(v.log_id) AS Total_logs
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY sh.ship_id, sh.ship_name;

-- Q49. Find ships where the average sailor age is above 35.

SELECT sh.ship_name,
       AVG(s.age) AS Average_age
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
GROUP BY sh.ship_id, sh.ship_name
HAVING AVG(s.age) > 35;

-- Q50. Find the ship with the highest total distance covered (join all
--      three tables, group by ship, sort, and limit to top 1).

SELECT sh.ship_name,
       SUM(v.distance_covered_nm) AS Total_distance
FROM Ships sh
INNER JOIN Sailors s
ON sh.ship_id = s.ship_id
INNER JOIN VoyageLogs v
ON s.sailor_id = v.sailor_id
GROUP BY sh.ship_id, sh.ship_name
ORDER BY Total_distance DESC
LIMIT 1;


















