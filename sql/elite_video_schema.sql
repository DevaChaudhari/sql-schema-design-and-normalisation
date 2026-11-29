/*
  EliteVideo: DVD kiosk rental database
  Physical schema (DDL) plus a set of data changes and schema alterations.
  Written for MySQL 8.0.16+ (CHECK constraints are enforced from that version).
*/

DROP TABLE IF EXISTS detailrental;

DROP TABLE IF EXISTS rental;

DROP TABLE IF EXISTS membership;

DROP TABLE IF EXISTS video;

DROP TABLE IF EXISTS movie;

DROP TABLE IF EXISTS price;


-- 1. Create the tables from the ERD (PRICE, MOVIE, VIDEO, MEMBERSHIP, RENTAL, DETAILRENTAL)
--    with primary and foreign keys. Business rules: rent fee and daily late fee can't be
--    negative, and no movie older than 1900 is stored.
CREATE TABLE price (
  price_code INT NOT NULL,
  price_description VARCHAR(20) NOT NULL,
  price_rentfee DECIMAL(5, 2) NOT NULL,
  price_dailylatefee DECIMAL(5, 2) NOT NULL,
  CONSTRAINT pk_price PRIMARY KEY (price_code),
  CONSTRAINT chk_price_rentfee CHECK (price_rentfee >= 0),
  CONSTRAINT chk_price_dailylatefee CHECK (price_dailylatefee >= 0)
);

-- price_code is left nullable since a movie doesn't have to have a price yet (optional in the ERD)
CREATE TABLE movie (
  movie_num INT NOT NULL,
  movie_title VARCHAR(75) NOT NULL,
  movie_year INT,
  movie_cost DECIMAL(5, 2),
  movie_genre VARCHAR(50),
  price_code INT,
  CONSTRAINT pk_movie PRIMARY KEY (movie_num),
  CONSTRAINT chk_movie_year CHECK (movie_year >= 1900),
  CONSTRAINT fk_movie_price FOREIGN KEY (price_code) REFERENCES price (price_code)
);

-- every copy has to belong to a movie
CREATE TABLE video (
  vid_num INT NOT NULL,
  vid_indate DATE,
  movie_num INT NOT NULL,
  CONSTRAINT pk_video PRIMARY KEY (vid_num),
  CONSTRAINT fk_video_movie FOREIGN KEY (movie_num) REFERENCES movie (movie_num)
);

CREATE TABLE membership (
  mem_num INT NOT NULL,
  mem_fname VARCHAR(30) NOT NULL,
  mem_lname VARCHAR(30) NOT NULL,
  mem_street VARCHAR(120),
  mem_city VARCHAR(50),
  mem_state CHAR(2),
  mem_zip CHAR(5),
  mem_balance DECIMAL(10, 2) DEFAULT 0,
  CONSTRAINT pk_membership PRIMARY KEY (mem_num)
);

-- a rental always belongs to one member
CREATE TABLE rental (
  rent_num INT NOT NULL,
  rent_date DATE NOT NULL,
  mem_num INT NOT NULL,
  CONSTRAINT pk_rental PRIMARY KEY (rent_num),
  CONSTRAINT fk_rental_membership FOREIGN KEY (mem_num) REFERENCES membership (mem_num)
);

-- bridge table between rental and video, so the key is both columns together
CREATE TABLE detailrental (
  rent_num INT NOT NULL,
  vid_num INT NOT NULL,
  detail_fee DECIMAL(5, 2),
  detail_duedate DATE,
  detail_returndate DATE,
  detail_dailylatefee DECIMAL(5, 2),
  CONSTRAINT pk_detailrental PRIMARY KEY (rent_num, vid_num),
  CONSTRAINT fk_detailrental_rental FOREIGN KEY (rent_num) REFERENCES rental (rent_num),
  CONSTRAINT fk_detailrental_video FOREIGN KEY (vid_num) REFERENCES video (vid_num)
);


-- 2. Change the movie year for movie 1245 to 2014
UPDATE
  movie
SET
  movie_year = 2014
WHERE
  movie_num = 1245;


-- 3. Move every action movie to price code 3
UPDATE
  movie
SET
  price_code = 3
WHERE
  UPPER(movie_genre) = 'ACTION';


-- 4. Raise every rental fee in PRICE by $0.50 in one statement
UPDATE
  price
SET
  price_rentfee = price_rentfee + 0.50;


-- 5. Add a derived, nullable DETAIL_DAYSLATE column (up to three digits) to DETAILRENTAL
ALTER TABLE detailrental
  ADD detail_dayslate DECIMAL(3, 0) NULL;


-- 6. Add VID_STATUS to VIDEO: up to four characters, limited to IN / OUT / LOST, default IN
ALTER TABLE video
  ADD vid_status CHAR(4) NOT NULL DEFAULT 'IN',
  ADD CONSTRAINT chk_vid_status CHECK (vid_status IN ('IN', 'OUT', 'LOST'));


-- 7. Use a subquery to mark every video that hasn't been returned yet
--    (null DETAIL_RETURNDATE) as OUT
UPDATE
  video
SET
  vid_status = 'OUT'
WHERE
  vid_num IN (
    SELECT
      vid_num
    FROM
      detailrental
    WHERE
      detail_returndate IS NULL
  );


-- 8. Add PRICE_RENTDAYS to PRICE: up to two digits, not null, default 3
ALTER TABLE price
  ADD price_rentdays DECIMAL(2, 0) NOT NULL DEFAULT 3;


-- 9. Set the rent days per price code (1 -> 5, 2 -> 3, 3 -> 5, 4 -> 7)
UPDATE
  price
SET
  price_rentdays = 5
WHERE
  price_code = 1;

UPDATE
  price
SET
  price_rentdays = 3
WHERE
  price_code = 2;

UPDATE
  price
SET
  price_rentdays = 5
WHERE
  price_code = 3;

UPDATE
  price
SET
  price_rentdays = 7
WHERE
  price_code = 4;
