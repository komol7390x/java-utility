DROP
DATABASE IF EXISTS cinema_acid;
CREATE
DATABASE cinema_acid;
-- \c cinema_acid
CREATE TABLE wallets
(
    id      SERIAL PRIMARY KEY,
    owner   VARCHAR(100) NOT NULL,
    balance INTEGER      NOT NULL CHECK (balance >= 0)
);
CREATE TABLE seats
(
    id      SERIAL PRIMARY KEY,
    row_no  INTEGER NOT NULL,
    seat_no INTEGER NOT NULL,
    price   INTEGER NOT NULL
);
CREATE TABLE bookings
(
    id        SERIAL PRIMARY KEY,
    seat_id   INTEGER NOT NULL UNIQUE REFERENCES seats (id),
    wallet_id INTEGER NOT NULL REFERENCES wallets (id)
);
INSERT INTO wallets (owner, balance)
VALUES ('Jasur', 200000),
       ('Kamola', 150000),
       ('Bekzod', 30000);
-- 2
begin;
update wallets
set balance=balance - 50000
where owner = 'Jasur';
select owner, balance
from wallets;
savepoint owner rollback to savepoint owner;
select owner, balance
from wallets;
commit;

-- 3
begin;
update wallets
set balance = balance - (select price
                         from seats
                         where row_no = 2
                           and seat_no = 2)
where owner = 'Jasur';
insert into bookings (seat_id, wallet_id)
select s.id,
       w.id
from seats s
         cross join wallets w
where s.row_no = 2
  and s.seat_no = 2
  and w.owner = 'Jasur';
commit;

-- 4
begin;
update wallets
set balance=balance - (select s.price from seats s where s.id = 7)
where owner = 'Kamola';
insert into bookings(seat_id, wallet_id)
select s.id, w.id
from seats s
         cross join wallets w
where s.id = 7
  and w.owner = 'Kamola';
commit;

-- 5
begin;
update wallets
set balance = balance - (select price
                         from seats
                         where row_no = 5
                           and seat_no = 1)
where owner = 'Bekzod';
insert into bookings (seat_id, wallet_id)
select s.id,
       w.id
from seats s
         cross join wallets w
where s.row_no = 5
  and s.seat_no = 1
  and w.owner = 'Bekzod';
commit;

-- 6
begin;
update wallets
set balance = balance - (select price
                         from seats
                         where row_no = 2
                           and seat_no = 2)
where owner = 'Kamola';
insert into bookings (seat_id, wallet_id)
select s.id,
       w.id
from seats s
         cross join wallets w
where s.row_no = 2
  and s.seat_no = 2
  and w.owner = 'Kamola';
commit;

-- 7
begin;
update wallets
set balance = balance - (select price
                         from seats
                         where row_no = 2
                           and seat_no = 3)
where owner = 'Kamola';
insert into bookings (seat_id, wallet_id)
select s.id,
       w.id
from seats s
         cross join wallets w
where s.row_no = 2
  and s.seat_no = 3
  and w.owner = 'Kamola';

SAVEPOINT first_seat;

update wallets
set balance = balance - (select price
                         from seats
                         where row_no = 2
                           and seat_no = 2)
where owner = 'Kamola';
insert into bookings (seat_id, wallet_id)
select s.id,
       w.id
from seats s
         cross join wallets w
where s.row_no = 2
  and s.seat_no = 2
  and w.owner = 'Kamola';
rollback to savepoint first_seat;
commit;
