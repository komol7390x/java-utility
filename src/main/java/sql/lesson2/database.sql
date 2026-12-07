DROP
DATABASE IF EXISTS school_join;
CREATE
DATABASE school_join;
-- \c school_join

CREATE TABLE groups
(
    id   SERIAL PRIMARY KEY,
    name VARCHAR(20) NOT NULL UNIQUE
);
CREATE TABLE teachers
(
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL
);
CREATE TABLE subjects
(
    id         SERIAL PRIMARY KEY,
    name       VARCHAR(50) NOT NULL UNIQUE,
    teacher_id INTEGER REFERENCES teachers (id)
);
CREATE TABLE students
(
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    group_id  INTEGER REFERENCES groups (id),
    mentor_id INTEGER REFERENCES students (id)
);

CREATE TABLE grades
(
    id         SERIAL PRIMARY KEY,
    student_id INTEGER NOT NULL REFERENCES students (id),
    subject_id INTEGER NOT NULL REFERENCES subjects (id),
    score      INTEGER CHECK (score BETWEEN 0 AND 100)
);
INSERT INTO groups (name)
VALUES ('J-11'),
       ('J-12'),
       ('P-21');

INSERT INTO teachers (full_name)
VALUES ('Rustam Qodirov'),
       ('Dilnoza Ahmedova'),
       ('Bahodir Tojiyev');

INSERT INTO subjects (name, teacher_id)
VALUES ('Java', 1),
       ('SQL', 2),
       ('Algoritmlar', 1),
       ('Ingliz tili', NULL);

INSERT INTO students (full_name, group_id, mentor_id)
VALUES ('Sardor Aliyev', 1, NULL),
       ('Madina Karimova', 1, 1),
       ('Javohir Tursunov', 1, 1),
       ('Shahnoza Rahimova', 2, NULL),
       ('Bekzod Nazarov', 2, 4),
       ('Sevara Islomova', NULL, NULL),
       ('Otabek Saidov', 2, 4);

INSERT INTO grades (student_id, subject_id, score)
VALUES (1, 1, 92),
       (1, 2, 85),
       (1, 3, 78),
       (2, 1, 74),
       (2, 2, 95),
       (3, 1, 58),
       (4, 1, 867),
       (7, 1, 81),
       (7, 3, 70);

SELECT s.full_name as talabalar, g.name as guruh
FROM students s
         INNER JOIN groups g
                    ON s.group_id = g.id
ORDER BY g.name, s.full_name;

SELECT s.full_name as talabalar, g.name as guruh
FROM students s
         LEFT JOIN groups g
                   ON s.group_id = g.id
ORDER BY s.id;

SELECT g.name
FROM groups g
         LEFT JOIN students s
                   ON g.id = s.group_id
WHERE s.group_id IS NULL
;

SELECT s.name as fan, t.full_name as ustoz
FROM subjects s
         LEFT JOIN teachers t
                   ON s.teacher_id = t.id;

SELECT s.full_name, su.name as fan, g.score
FROM grades g
         LEFT JOIN students s on g.student_id = s.id
         LEFT JOIN subjects su on g.subject_id = su.id
WHERE su.name = 'SQL'
ORDER BY g.score DESC;

SELECT s.full_name, gr.name as guruh, su.name as fan, t.full_name as ustoz, g.score as score
FROM grades g
         LEFT JOIN students s on g.student_id = s.id
         JOIN groups gr ON s.group_id = gr.id
         LEFT JOIN subjects su on g.subject_id = su.id
         JOIN teachers t ON su.teacher_id = t.id
WHERE g.score >= 90
ORDER BY g.score DESC;

SELECT s.full_name
FROM students s
         LEFT JOIN grades g
                   ON s.id = g.student_id
WHERE g.score is NULL
;

SELECT s.full_name as mentor, s2.full_name as talaba
FROM students s
         LEFT JOIN students s2
                   ON s.id = s2.mentor_id
WHERE s2 is not null;

SELECT s.full_name  AS mentor,
       COUNT(s2.id) AS shogirdlar
FROM students s
         INNER JOIN students s2
                    ON s.id = s2.mentor_id
GROUP BY s.id, s.full_name
HAVING COUNT(s2.id) > 0
ORDER BY shogirdlar DESC;

SELECT s.full_name as full_name, count(s.id) as baholar, round(avg(g.score), 1) as ortacha
FROM grades g
         FULL JOIN students s on g.student_id = s.id
GROUP BY s.id
ORDER BY avg(g.score) DESC NULLS LAST
;

SELECT g.name as name, ROUND(AVG(gr.score), 1) as ortacha
FROM grades gr
         LEFT JOIN students s
                   on gr.student_id = s.id
         JOIN groups g on g.id = s.group_id
GROUP BY g.id, g.name
HAVING AVG(gr.score) > 81
;

SELECT
    *
FROM students s
FULL JOIN grades g
ON s.id = g.student_id
JOIN subjects s2 on g.subject_id = s2.id
;