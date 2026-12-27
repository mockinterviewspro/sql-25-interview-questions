-- Sample tables for the 25 SQL interview questions. Made for PostgreSQL.
-- Run this file first.

CREATE TABLE employees(id INT PRIMARY KEY,name TEXT,dept TEXT,salary INT,manager_id INT);
INSERT INTO employees VALUES
  (1,'Anita','IT',90000,NULL),
  (2,'Ravi','IT',90000,1),
  (3,'Kiran','IT',75000,1),
  (4,'Meena','HR',60000,1),
  (5,'Suresh','HR',65000,4),
  (6,'Divya','Sales',50000,1),
  (7,'Arjun','Sales',48000,6);

CREATE TABLE customers(id INT PRIMARY KEY,name TEXT,email TEXT UNIQUE);
INSERT INTO customers VALUES
  (1,'Asha','asha@shop.com'),
  (2,'Bilal','bilal@shop.com'),
  (3,'Chitra',NULL),
  (4,'Dev',NULL);

CREATE TABLE orders(id INT PRIMARY KEY,customer_id INT REFERENCES customers(id),amount INT,status TEXT);
INSERT INTO orders VALUES
  (101,1,500,'paid'),
  (102,1,300,'cancelled'),
  (103,2,700,'paid'),
  (104,NULL,200,'paid');

CREATE TABLE order_items(order_id INT,product TEXT);
INSERT INTO order_items VALUES
  (101,'Pen'),
  (101,'Book'),
  (103,'Bag');

CREATE TABLE online_buyers(name TEXT);
INSERT INTO online_buyers VALUES
  ('Asha'),
  ('Bilal');

CREATE TABLE store_buyers(name TEXT);
INSERT INTO store_buyers VALUES
  ('Bilal'),
  ('Dev');

CREATE TABLE contacts(id INT,email TEXT);
INSERT INTO contacts VALUES
  (1,'asha@shop.com'),
  (2,'bilal@shop.com'),
  (3,'asha@shop.com'),
  (4,'dev@shop.com'),
  (5,'asha@shop.com');

CREATE TABLE daily_sales(day_no INT,amount INT);
INSERT INTO daily_sales VALUES
  (1,100),
  (2,200),
  (3,150),
  (4,50),
  (5,300);

CREATE TABLE monthly_sales(month_no INT,amount INT);
INSERT INTO monthly_sales VALUES
  (1,200),
  (2,250),
  (3,200);

CREATE TABLE city_sales(city TEXT,month TEXT,amount INT);
INSERT INTO city_sales VALUES
  ('Pune','Jan',100),
  ('Pune','Feb',150),
  ('Delhi','Jan',80),
  ('Delhi','Feb',120);

CREATE TABLE logins(user_name TEXT,day_no INT);
INSERT INTO logins VALUES
  ('Asha',1),
  ('Asha',2),
  ('Asha',3),
  ('Asha',5),
  ('Asha',6);

CREATE TABLE accounts(name TEXT PRIMARY KEY,balance INT CHECK (balance >= 0));
INSERT INTO accounts VALUES
  ('Asha',1000),
  ('Bilal',200);
