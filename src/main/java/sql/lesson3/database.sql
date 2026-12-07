DROP
DATABASE IF EXISTS taxi_agg;
CREATE
DATABASE taxi_agg;
-- \c taxi_agg
CREATE TABLE drivers
(
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    car       VARCHAR(50)  NOT NULL,
    city      VARCHAR(50)  NOT NULL
);
CREATE TABLE rides
(
    id          SERIAL PRIMARY KEY,
    driver_id   INTEGER       NOT NULL REFERENCES drivers (id),
    distance_km NUMERIC(5, 1) NOT NULL,
    price       INTEGER       NOT NULL,
    payment     VARCHAR(10)   NOT NULL CHECK (payment IN ('naqd', 'karta')),
    rating      INTEGER CHECK (rating BETWEEN 1 AND 5),
    ride_date   DATE          NOT NULL
);
INSERT INTO drivers (full_name, car, city)
VALUES ('Rustam Ergashev', 'Cobalt', 'Toshkent'),
       ('Laziz Hamidov', 'Gentra', 'Toshkent'),
       ('Nodir Sobirov', 'Nexia 3', 'Samarqand'),
       ('Ulug‘bek Rahimov', 'Cobalt', 'Samarqand'),
       ('Komil Abdullayev', 'Malibu', 'Toshkent');
INSERT INTO rides (driver_id, distance_km, price, payment, rating, ride_date)
VALUES (1, 5.2, 18000, 'karta', 5, '2026-11-30'),
       (1, 12.0, 35000, 'naqd', 4, '2026-11-30'),
       (1, 3.1, 12000, 'karta', NULL, '2026-12-01'),
       (2, 8.4, 26000, 'karta', 5, '2026-11-30'),
       (2, 20.5, 58000, 'karta', 3, '2026-12-01'),
       (2, 6.0, 20000, 'naqd', NULL, '2026-12-02'),
       (2, 4.3, 15000, 'karta', 4, '2026-12-02'),
       (3, 7.7, 21000, 'naqd', 5, '2026-11-30'),
       (3, 2.5, 10000, 'naqd', 2, '2026-12-01'),
       (3, 15.0, 40000, 'karta', 4, '2026-12-02'),
       (4, 9.9, 27000, 'naqd', 5, '2026-12-01'),
       (4, 11.3, 31000, 'karta', 5, '2026-12-02'),
       (1, 6.6, 22000, 'naqd', 3, '2026-12-02'),
       (2, 30.0, 85000, 'karta', 5, '2026-12-02');

SELECT count(*)
FROM rides;

SELECT COUNT(*) AS safarlar,
       COUNT(*)    FILTER (WHERE rating IS NOT NULL) AS baholangan, COUNT(*) FILTER (WHERE rating IS NULL) AS baholanmagan
FROM rides;

SELECT COUNT(DISTINCT driver_id) AS faol_haydovchilar,
       COUNT(DISTINCT ride_date) AS kunlar
FROM rides
WHERE driver_id IS NOT NULL;

SELECT ROUND(SUM(r.price))          as tushum,
       ROUND(SUM(r.distance_km), 1) as jami_km,
       ROUND(AVG(r.price))          as ortacha_narx
FROM rides r;

SELECT MIN(r.distance_km) as eng_qisqa,
       MAX(r.distance_km) as eng_uzoq,
       MIN(r.ride_date)   as birinchi_kun,
       MAX(r.ride_date)   as ohrgi_kun
from rides r;

SELECT ROUND(AVG(r.rating)::numeric, 2)              as faqat_baholanganlar,
       ROUND(AVG(COALESCE(r.rating, 0))::numeric, 2) as nolsiz_emas
from rides r;

select r.payment as payment, count(r.id) as safarlar, sum(r.price) as tushum
from rides r
group by r.payment
order by r.payment asc;

select r.ride_date, count(r.id) as safarlar, sum(r.price) as tushumlar
from rides r
group by r.ride_date
order by r.ride_date;

select r.ride_date, sum(r.price) as tushumlar
from rides r
group by r.ride_date
order by tushumlar desc limit 1;

select d.full_name, count(r.id) as safarlar, sum(r.price) as tushum
from drivers d
         left join rides r on d.id = r.driver_id
group by d.id, d.full_name
having sum(r.price) is not null
order by tushum desc
;

select d.full_name, count(r.id) as safarlar, sum(coalesce(r.price)) as tushum
from drivers d
         left join rides r on d.id = r.driver_id
group by d.id, d.full_name
order by tushum desc nulls last
;
