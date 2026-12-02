CREATE DATABASE IF NOT EXISTS "school";

CREATE TABLE IF NOT EXISTS groups
(
    id     SERIAL PRIMARY KEY,
    name   VARCHAR(20) NOT NULL UNIQUE,
    course INT CHECK ( course >= 1 AND course <= 4)
);

CREATE TABLE IF NOT EXISTS students
(
    id          SERIAL PRIMARY KEY,
    first_name  VARCHAR(50) NOT NULL,
    last_name   VARCHAR(50) NOT NULL,
    birth_date  DATE        NULL,
    city        VARCHAR(50)    DEFAULT 'Tashkent',
    scholarship DECIMAL(10, 2) DEFAULT 0 CHECK ( scholarship >= 0 ),
    group_id    INT REFERENCES groups (id)
);

INSERT INTO groups(name, course)
VALUES ('J-11', 1),
       ('J-21', 2),
       ('K-31', 3),
       ('D-41', 4);

INSERT INTO students (first_name, last_name, birth_date, city, scholarship, group_id)
VALUES ('Sardor', 'Aliyev', '2007-03-12', 'Toshkent', 500000, 1),
       ('Madina', 'Karimova', '2006-11-05', 'Samarqand', 650000, 2),
       ('Javohir', 'Tursunov', '2007-07-21', 'Toshkent', 500000, 1),
       ('Shahnoza', 'Rahimova', '2005-01-30', 'Buxoro', 800000, 3),
       ('Bekzod', 'Nazarov', '2006-04-18', 'Toshkent', 650000, 2),
       ('Sevara', 'Islomova', '2007-09-02', 'Andijon', 500000, 1),
       ('Diyor', 'Ergashev', '2005-12-25', 'Samarqand', 500000, 3),
       ('Nilufar', 'Yusupova', '2006-06-14', 'Toshkent', 700000, 2),
       ('Otabek', 'Saidov', '2007-02-08', 'Namangan', 500000, 1),
       ('Kamola', 'Abdullayeva', '2005-08-17', 'Toshkent', 900000, 3);

SELECT s.first_name, s.last_name
FROM students s
WHERE s.city = 'Toshkent'
ORDER BY s.last_name ASC;

SELECT s.first_name, s.last_name, s.birth_date
FROM students s
WHERE s.birth_date >= '2007-01-01'
ORDER BY s.birth_date ASC;

SELECT s.first_name, s.last_name
FROM students s
WHERE s.first_name LIKE 'S%'
ORDER BY s.first_name ASC;


SELECT s.first_name, s.last_name, s.scholarship
FROM students s
ORDER BY s.scholarship DESC
LIMIT 3
;

SELECT s.first_name, s.last_name
FROM students s
WHERE s.scholarship = 0
   OR s.city != 'Toshkent'
ORDER BY s.id ASC
;

UPDATE students s
SET scholarship = s.scholarship * 1.1
FROM groups g
WHERE s.group_id = g.id
  AND g.course = 1
RETURNING s.scholarship
;