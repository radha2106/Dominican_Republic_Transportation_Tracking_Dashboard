DROP DATABASE IF EXISTS drtransporte;
CREATE DATABASE drtransporte;
USE drtransporte;

-- Create the calendar table
CREATE TABLE calendar (
	idx INT AUTO_INCREMENT NOT NULL PRIMARY KEY,
	dates DATE NOT NULL UNIQUE,
	years INT NOT NULL,
	months INT NOT NULL,
	months_name VARCHAR(3) NOT NULL,
	days INT NOT NULL,
	days_week INT NOT NULL,
    days_name VARCHAR(3) NOT NULL,
    months_ends DATE NOT NULL,
    quarters INT NOT NULL,
    week_start DATE NOT NULL,
    week_end DATE NOT NULL,
    weeks VARCHAR(7) NOT NULL,
    week_year INT NOT NULL,
    month_year VARCHAR(6) NOT NULL,
    ini_month VARCHAR(4) NOT NULL,
    max_year_val INT NOT NULL,
    max_month_val INT NOT NULL,
    max_week_val DATE NOT NULL,
    week_offset INT NOT NULL
);
CREATE INDEX srch_calendar
ON calendar (months,months_name);
------------------------------------
CREATE TABLE metodos (
	idx INT AUTO_INCREMENT PRIMARY KEY NOT NULL,
	vias VARCHAR(10) NOT NULL UNIQUE,
    precios INT NOT NULL
    );
------------------------------------
CREATE TABLE provincias (
	idx INT NOT NULL AUTO_INCREMENT PRIMARY KEY,
	prov_code VARCHAR(6) NOT NULL,
	provincia_name VARCHAR(26) NOT NULL,
	region VARCHAR(6) NOT NULL
    );
------------------------------------
CREATE TABLE fullinfo(
	id_date INT NOT NULL,
	id_province INT NOT NULL,
	id_transp INT NOT NULL,
	passangers INT NOT NULL,
    revenue INT NOT NULL,
		FOREIGN KEY(id_province) REFERENCES provincias(idx)
		ON UPDATE CASCADE
		ON DELETE RESTRICT,
		FOREIGN KEY(id_date) REFERENCES calendar(idx)
		ON UPDATE CASCADE
		ON DELETE RESTRICT,
		FOREIGN KEY(id_transp) REFERENCES metodos(idx)
		ON UPDATE CASCADE
		ON DELETE RESTRICT);
------------------------------
LOAD DATA LOCAL INFILE '' -- file path
INTO TABLE --table name
FIELDS TERMINATED BY ',' 
ENCLOSED BY '"' 
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(col1,col2..colN)