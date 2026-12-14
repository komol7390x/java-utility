DROP
    DATABASE IF EXISTS delivery_cte;
CREATE
    DATABASE delivery_cte;
-- \c delivery_cte

CREATE TABLE regions
(
    id        SERIAL PRIMARY KEY,
    name      VARCHAR(50) NOT NULL,
    parent_id INTEGER REFERENCES regions (id)
);

CREATE TABLE couriers
(
    id        SERIAL PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    transport VARCHAR(20)  NOT NULL
);

CREATE TABLE deliveries
(
    id           SERIAL PRIMARY KEY,
    courier_id   INTEGER     NOT NULL REFERENCES couriers (id),
    region_id    INTEGER     NOT NULL REFERENCES regions (id),
    price        INTEGER     NOT NULL,
    status       VARCHAR(20) NOT NULL,
    delivered_on DATE        NOT NULL
);

INSERT INTO regions (name, parent_id)
VALUES ('O‘zbekiston', NULL),
       ('Toshkent shahri', 1),
       ('Samarqand viloyati', 1),
       ('Chilonzor', 2),
       ('Yunusobod', 2),
       ('Mirzo Ulug‘bek', 2),
       ('Samarqand shahri', 3),
       ('Urgut', 3);

INSERT
INTO couriers (full_name, transport)
VALUES ('Aziz Qodirov', 'skuter'),
       ('Bekzod Hamidov', 'mashina'),
       ('Dilshod Sobirov', 'velosiped'),
       ('Erkin Toshev', 'mashina');

INSERT INTO deliveries (courier_id, region_id, price, status, delivered_on)
VALUES (1, 4, 25000, 'yetkazildi', '2026-12-07'),
       (1, 5, 30000, 'yetkazildi', '2026-12-07'),
       (1, 4, 20000, 'bekor', '2026-12-08'),
       (2, 6, 45000, 'yetkazildi', '2026-12-07'),
       (2, 7, 60000, 'yetkazildi', '2026-12-08'),
       (2, 8, 80000, 'yetkazildi', '2026-12-09'),
       (2, 5, 35000, 'yetkazildi', '2026-12-09'),
       (3, 4, 15000, 'yetkazildi', '2026-12-08'),
       (3, 6, 18000, 'bekor', '2026-12-09'),
       (3, 5, 22000, 'yetkazildi', '2026-12-09'),
       (1, 6, 28000, 'yetkazildi', '2026-12-09'),
       (2, 7, 55000, 'yetkazildi', '2026-12-10');

-- 2
with delivered as (select count(d.id) as soni, sum(d.price) from deliveries d where status = 'yetkazildi')
select *
from delivered;
-- 3
with courier_stats as (select c.full_name as full_name, count(d.id) as soni, sum(d.price) as tushum
                       from deliveries d
                                left join couriers c on c.id = d.courier_id
                       WHERE status = 'yetkazildi'
                       group by c.id)
select *
from courier_stats
where courier_stats.tushum > 100_000;

-- 4
with best_day as (select d.delivered_on, sum(d.price) as tushum
                  from deliveries d
                  where d.status = 'yetkazildi'
                  group by d.delivered_on)
select *
from best_day
where tushum = (select max(tushum) from best_day);

with recursive region_state as (select id, name, parent_id, 1 as daraja
                                from regions
                                where parent_id is null
                                union all
                                select r.id, r.name, r.parent_id, rt.daraja + 1 as daraja
                                from regions r
                                         inner join region_state rt on r.parent_id = rt.id)
select daraja, name
from region_state
order by daraja, name;

with recursive toshkent_regions as (select id
                                    from regions
                                    where name = 'Samarqand viloyati'
                                    union all
                                    select r.id
                                    from regions r
                                             inner join toshkent_regions tr on r.parent_id = tr.id),
toshkent_state as (select count(d.id) as soni, sum(d.price)
                        from deliveries d
                                 left join regions r on r.id = d.region_id
                        where d.region_id in (select id from toshkent_regions)
                          and d.status = 'yetkazildi')
select *
from toshkent_state;

