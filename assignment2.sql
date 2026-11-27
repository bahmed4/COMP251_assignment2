-- =========================================================
-- COMP 251 Assignment 2 - Last-Minute Flight Booking Database
-- Bilal Ahmed
-- Purpose: help travelers find the cheapest one-way domestic
-- flights within 3 days and pay with cash, reward points,
-- airline miles, or points + cash.
-- =========================================================

-- ---------------------------------------------------------
-- Create the database
-- ---------------------------------------------------------
DROP DATABASE IF EXISTS flight_booking;
CREATE DATABASE flight_booking;
USE flight_booking;

-- ---------------------------------------------------------
-- Create tables (strong entities first)
-- ---------------------------------------------------------

-- PASSENGER: people who book flights
CREATE TABLE PASSENGER (
  PassengerID INT NOT NULL AUTO_INCREMENT,
  FirstName VARCHAR(45) NOT NULL,
  LastName VARCHAR(45) NOT NULL,
  Email VARCHAR(100) NOT NULL,
  Phone VARCHAR(20) NULL,
  DateOfBirth DATE NOT NULL,
  PRIMARY KEY (PassengerID),
  UNIQUE (Email)
);

-- AIRLINE: carriers that operate flights
CREATE TABLE AIRLINE (
  AirlineID INT NOT NULL AUTO_INCREMENT,
  AirlineName VARCHAR(60) NOT NULL,
  AirlineCode CHAR(2) NOT NULL,
  PRIMARY KEY (AirlineID),
  UNIQUE (AirlineCode)
);

-- AIRPORT: U.S. airports flights depart from and arrive at
CREATE TABLE AIRPORT (
  AirportCode CHAR(3) NOT NULL,
  AirportName VARCHAR(100) NOT NULL,
  City VARCHAR(60) NOT NULL,
  State CHAR(2) NOT NULL,
  PRIMARY KEY (AirportCode)
);

-- REWARD_PROGRAM: credit card, airline, and hotel points programs
CREATE TABLE REWARD_PROGRAM (
  ProgramID INT NOT NULL AUTO_INCREMENT,
  ProgramName VARCHAR(60) NOT NULL,
  ProgramType VARCHAR(20) NOT NULL,
  PRIMARY KEY (ProgramID),
  CHECK (ProgramType IN ('Credit Card', 'Airline', 'Hotel'))
);

-- FLIGHT: a scheduled one-way flight (links to AIRPORT twice)
CREATE TABLE FLIGHT (
  FlightID INT NOT NULL AUTO_INCREMENT,
  AirlineID INT NOT NULL,
  FlightNumber VARCHAR(10) NOT NULL,
  DepartureAirport CHAR(3) NOT NULL,
  ArrivalAirport CHAR(3) NOT NULL,
  DepartureTime DATETIME NOT NULL,
  ArrivalTime DATETIME NOT NULL,
  CashFare DECIMAL(8, 2) NOT NULL,
  MilesFare INT NULL,
  SeatsAvailable INT NOT NULL,
  PRIMARY KEY (FlightID),
  FOREIGN KEY (AirlineID) REFERENCES AIRLINE(AirlineID),
  FOREIGN KEY (DepartureAirport) REFERENCES AIRPORT(AirportCode),
  FOREIGN KEY (ArrivalAirport) REFERENCES AIRPORT(AirportCode)
);

-- BOOKING: one reservation made by a passenger
CREATE TABLE BOOKING (
  BookingID INT NOT NULL AUTO_INCREMENT,
  PassengerID INT NOT NULL,
  BookingDate DATETIME NOT NULL,
  CashPaid DECIMAL(8, 2) NOT NULL,
  Status VARCHAR(20) NOT NULL,
  PRIMARY KEY (BookingID),
  FOREIGN KEY (PassengerID) REFERENCES PASSENGER(PassengerID)
);

-- ---------------------------------------------------------
-- Associative (weak) entities - cascade on delete
-- ---------------------------------------------------------

-- BOOKING_FLIGHT: which flights are in each booking (M:N)
CREATE TABLE BOOKING_FLIGHT (
  BookingID INT NOT NULL,
  FlightID INT NOT NULL,
  SeatNumber VARCHAR(4) NULL,
  SeatClass VARCHAR(20) NOT NULL,
  PRIMARY KEY (BookingID, FlightID),
  FOREIGN KEY (BookingID) REFERENCES BOOKING(BookingID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (FlightID) REFERENCES FLIGHT(FlightID)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- BOOKING_PAYMENT: which reward programs paid for each booking (M:N)
CREATE TABLE BOOKING_PAYMENT (
  BookingID INT NOT NULL,
  ProgramID INT NOT NULL,
  PointsUsed INT NOT NULL,
  PRIMARY KEY (BookingID, ProgramID),
  FOREIGN KEY (BookingID) REFERENCES BOOKING(BookingID)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (ProgramID) REFERENCES REWARD_PROGRAM(ProgramID)
    ON DELETE CASCADE ON UPDATE CASCADE
);

-- ---------------------------------------------------------
-- Insert data (5+ rows per table)
-- ---------------------------------------------------------

INSERT INTO PASSENGER (FirstName, LastName, Email, Phone, DateOfBirth) VALUES
  ('Maya', 'Patel', 'maya.patel@example.com', '312-555-0141', '1990-04-12'),
  ('Jordan', 'Reyes', 'jordan.reyes@example.com', '773-555-0198', '1985-09-03'),
  ('Aisha', 'Khan', 'aisha.khan@example.com', NULL, '1998-01-27'),
  ('Tom', 'Becker', 'tom.becker@example.com', '214-555-0117', '1979-11-30'),
  ('Lena', 'Novak', 'lena.novak@example.com', '415-555-0162', '2001-06-18'),
  ('Chris', 'Owens', 'chris.owens@example.com', NULL, '1993-02-09');

INSERT INTO AIRLINE (AirlineName, AirlineCode) VALUES
  ('United Airlines', 'UA'),
  ('American Airlines', 'AA'),
  ('Delta Air Lines', 'DL'),
  ('Southwest Airlines', 'WN'),
  ('Alaska Airlines', 'AS');

INSERT INTO AIRPORT (AirportCode, AirportName, City, State) VALUES
  ('ORD', 'O''Hare International Airport', 'Chicago', 'IL'),
  ('DFW', 'Dallas/Fort Worth International Airport', 'Dallas', 'TX'),
  ('LAX', 'Los Angeles International Airport', 'Los Angeles', 'CA'),
  ('JFK', 'John F. Kennedy International Airport', 'New York', 'NY'),
  ('ATL', 'Hartsfield-Jackson Atlanta International Airport', 'Atlanta', 'GA'),
  ('SFO', 'San Francisco International Airport', 'San Francisco', 'CA'),
  ('DEN', 'Denver International Airport', 'Denver', 'CO');

INSERT INTO REWARD_PROGRAM (ProgramName, ProgramType) VALUES
  ('Amex Membership Rewards', 'Credit Card'),
  ('Chase Ultimate Rewards', 'Credit Card'),
  ('Capital One Miles', 'Credit Card'),
  ('United MileagePlus', 'Airline'),
  ('Delta SkyMiles', 'Airline'),
  ('Marriott Bonvoy', 'Hotel');

INSERT INTO FLIGHT (AirlineID, FlightNumber, DepartureAirport, ArrivalAirport, DepartureTime, ArrivalTime, CashFare, MilesFare, SeatsAvailable) VALUES
  (1, 'UA1102', 'ORD', 'LAX', '2026-12-02 08:00:00', '2026-12-02 10:35:00', 289.00, 15000, 12),
  (2, 'AA2210', 'DFW', 'ORD', '2026-12-01 14:15:00', '2026-12-01 16:40:00', 179.00, 12500, 8),
  (3, 'DL0455', 'ATL', 'JFK', '2026-12-03 07:30:00', '2026-12-03 09:45:00', 149.00, 10000, 20),
  (4, 'WN1876', 'DEN', 'LAX', '2026-12-02 11:20:00', '2026-12-02 12:55:00', 119.00, NULL, 30),
  (5, 'AS0310', 'SFO', 'DEN', '2026-12-01 06:45:00', '2026-12-01 10:05:00', 139.00, 7500, 15),
  (1, 'UA0789', 'ORD', 'DEN', '2026-12-01 09:10:00', '2026-12-01 10:45:00', 199.00, 12500, 5),
  (2, 'AA1450', 'ORD', 'DFW', '2026-12-03 18:00:00', '2026-12-03 20:30:00', 165.00, 10000, 18),
  (3, 'DL1290', 'JFK', 'ATL', '2026-12-02 13:00:00', '2026-12-02 15:20:00', 159.00, 11000, 9);

INSERT INTO BOOKING (PassengerID, BookingDate, CashPaid, Status) VALUES
  (1, '2026-11-29 10:15:00', 0.00, 'Confirmed'),
  (2, '2026-11-30 08:40:00', 79.00, 'Confirmed'),
  (3, '2026-11-29 21:05:00', 199.00, 'Confirmed'),
  (4, '2026-11-30 12:30:00', 0.00, 'Confirmed'),
  (5, '2026-11-28 19:50:00', 40.00, 'Cancelled'),
  (6, '2026-11-25 07:10:00', 165.00, 'Confirmed');

INSERT INTO BOOKING_FLIGHT (BookingID, FlightID, SeatNumber, SeatClass) VALUES
  (1, 1, '14C', 'Economy'),
  (2, 2, NULL, 'Economy'),
  (3, 6, '3A', 'First'),
  (3, 4, '22F', 'Economy'),
  (4, 3, '10B', 'Economy'),
  (4, 8, '11B', 'Economy'),
  (5, 5, NULL, 'Economy'),
  (6, 7, '7D', 'Premium Economy');

INSERT INTO BOOKING_PAYMENT (BookingID, ProgramID, PointsUsed) VALUES
  (1, 4, 15000),
  (2, 1, 5000),
  (2, 2, 5000),
  (4, 2, 12000),
  (4, 5, 9000),
  (5, 3, 7500);

-- =========================================================
-- QUERIES (3 per table)
-- =========================================================

-- ---------- PASSENGER ----------

-- Query 1: List all passengers and all of their information
SELECT * FROM PASSENGER;

-- Query 2: List passenger names and emails sorted by last name
SELECT FirstName, LastName, Email
FROM PASSENGER
ORDER BY LastName;

-- Query 3: List passengers who did not provide a phone number
SELECT FirstName, LastName, Email
FROM PASSENGER
WHERE Phone IS NULL;

-- ---------- AIRLINE ----------

-- Query 4: List all airlines
SELECT * FROM AIRLINE;

-- Query 5: List the airlines with codes UA or AA
SELECT AirlineName, AirlineCode
FROM AIRLINE
WHERE AirlineCode IN ('UA', 'AA');

-- Query 6 (JOIN + HAVING): Airlines operating 2 or more flights
SELECT A.AirlineName, COUNT(F.FlightID) AS NumberOfFlights
FROM AIRLINE A
INNER JOIN FLIGHT F ON A.AirlineID = F.AirlineID
GROUP BY A.AirlineName
HAVING COUNT(F.FlightID) >= 2;

-- ---------- AIRPORT ----------

-- Query 7: List all airports
SELECT * FROM AIRPORT;

-- Query 8: List airports in California or Texas
SELECT AirportCode, AirportName, City, State
FROM AIRPORT
WHERE State IN ('CA', 'TX');

-- Query 9 (LEFT JOIN): Number of departing flights from each airport
SELECT AP.AirportCode, AP.City, COUNT(F.FlightID) AS DepartingFlights
FROM AIRPORT AP
LEFT JOIN FLIGHT F ON AP.AirportCode = F.DepartureAirport
GROUP BY AP.AirportCode, AP.City
ORDER BY DepartingFlights DESC;

-- ---------- FLIGHT ----------

-- Query 10: List all flights
SELECT * FROM FLIGHT;

-- Query 11: Cheapest flights under $200, lowest fare first
SELECT FlightNumber, DepartureAirport, ArrivalAirport, DepartureTime, CashFare
FROM FLIGHT
WHERE CashFare < 200
ORDER BY CashFare ASC;

-- Query 12 (JOIN): Each flight with its airline and departure/arrival cities
SELECT F.FlightNumber, A.AirlineName,
       D.City AS FromCity, R.City AS ToCity,
       F.DepartureTime, F.CashFare, F.MilesFare
FROM FLIGHT F
INNER JOIN AIRLINE A ON F.AirlineID = A.AirlineID
INNER JOIN AIRPORT D ON F.DepartureAirport = D.AirportCode
INNER JOIN AIRPORT R ON F.ArrivalAirport = R.AirportCode
ORDER BY F.CashFare;

-- ---------- REWARD_PROGRAM ----------

-- Query 13: List all reward programs
SELECT * FROM REWARD_PROGRAM;

-- Query 14: List only credit card reward programs
SELECT ProgramName
FROM REWARD_PROGRAM
WHERE ProgramType = 'Credit Card';

-- Query 15 (JOIN): Total points redeemed through each program
SELECT RP.ProgramName, RP.ProgramType, SUM(BP.PointsUsed) AS TotalPointsUsed
FROM REWARD_PROGRAM RP
INNER JOIN BOOKING_PAYMENT BP ON RP.ProgramID = BP.ProgramID
GROUP BY RP.ProgramName, RP.ProgramType
ORDER BY TotalPointsUsed DESC;

-- ---------- BOOKING ----------

-- Query 16: List all bookings
SELECT * FROM BOOKING;

-- Query 17 (JOIN): Confirmed bookings with the passenger's name
SELECT B.BookingID, P.FirstName, P.LastName, B.BookingDate, B.CashPaid
FROM BOOKING B
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
WHERE B.Status = 'Confirmed';

-- Query 18 (JOIN): Last-minute bookings - first flight departs within 3 days of booking
SELECT B.BookingID, P.FirstName, P.LastName, B.BookingDate,
       MIN(F.DepartureTime) AS FirstDeparture,
       DATEDIFF(MIN(F.DepartureTime), B.BookingDate) AS DaysBeforeFlight
FROM BOOKING B
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN BOOKING_FLIGHT BF ON B.BookingID = BF.BookingID
INNER JOIN FLIGHT F ON BF.FlightID = F.FlightID
GROUP BY B.BookingID, P.FirstName, P.LastName, B.BookingDate
HAVING DATEDIFF(MIN(F.DepartureTime), B.BookingDate) <= 3;

-- ---------- BOOKING_FLIGHT ----------

-- Query 19: List all booking/flight records
SELECT * FROM BOOKING_FLIGHT;

-- Query 20 (HAVING): Bookings that include more than one flight (connections)
SELECT BookingID, COUNT(FlightID) AS NumberOfFlights
FROM BOOKING_FLIGHT
GROUP BY BookingID
HAVING COUNT(FlightID) > 1;

-- Query 21 (JOIN): Full itinerary for each passenger
SELECT P.FirstName, P.LastName, F.FlightNumber,
       F.DepartureAirport, F.ArrivalAirport, F.DepartureTime,
       BF.SeatClass, BF.SeatNumber
FROM BOOKING_FLIGHT BF
INNER JOIN BOOKING B ON BF.BookingID = B.BookingID
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN FLIGHT F ON BF.FlightID = F.FlightID
ORDER BY P.LastName, F.DepartureTime;

-- ---------- BOOKING_PAYMENT ----------

-- Query 22: List all booking payment records
SELECT * FROM BOOKING_PAYMENT;

-- Query 23 (HAVING): Bookings paid with more than one reward program
SELECT BookingID, COUNT(ProgramID) AS ProgramsUsed, SUM(PointsUsed) AS TotalPoints
FROM BOOKING_PAYMENT
GROUP BY BookingID
HAVING COUNT(ProgramID) > 1;

-- Query 24 (JOIN): Points + cash breakdown for each booking
SELECT B.BookingID, P.FirstName, P.LastName,
       RP.ProgramName, BP.PointsUsed, B.CashPaid
FROM BOOKING_PAYMENT BP
INNER JOIN BOOKING B ON BP.BookingID = B.BookingID
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN REWARD_PROGRAM RP ON BP.ProgramID = RP.ProgramID
ORDER BY B.BookingID;
