
---

# Last-Minute Flight Booking Database – Bilal Ahmed

## Problem Domain
This database supports a booking site for **last-minute domestic flights in the United States**, built for travelers who need to fly within **3 days or less**. Its goal is to help passengers find the **cheapest one-way fare** and show how they can pay for it using **cash, credit card reward points** (such as Amex or Chase), **airline miles, hotel points**, or **points plus cash**. Since I work in the airline industry, I chose a problem I see often: last-minute fares are expensive, and many travelers don't realize how much their points can cover.

## Entities

| Entity | Description | Attributes |
|---|---|---|
| **PASSENGER** | A traveler who books flights on the site. | PassengerID (PK), FirstName, LastName, Email, Phone, DateOfBirth |
| **AIRLINE** | A carrier that operates flights (United, Delta, etc.). | AirlineID (PK), AirlineName, AirlineCode |
| **AIRPORT** | A U.S. airport flights depart from and arrive at. | AirportCode (PK), AirportName, City, State |
| **FLIGHT** | A scheduled one-way flight with its cash fare and miles fare. | FlightID (PK), AirlineID (FK), FlightNumber, DepartureAirport (FK), ArrivalAirport (FK), DepartureTime, ArrivalTime, CashFare, MilesFare, SeatsAvailable |
| **BOOKING** | One reservation made by a passenger, including the cash portion paid. | BookingID (PK), PassengerID (FK), BookingDate, CashPaid, Status |
| **REWARD_PROGRAM** | A points or miles program that can pay for flights (credit card, airline, or hotel). | ProgramID (PK), ProgramName, ProgramType |
| **BOOKING_FLIGHT** | **Associative entity** linking bookings and flights, since a booking can include several flights (connections) and a flight holds many bookings. | BookingID (PK, FK), FlightID (PK, FK), SeatNumber, SeatClass |
| **BOOKING_PAYMENT** | **Associative entity** linking bookings and reward programs, since a booking can be paid with points from more than one program and a program is used for many bookings. | BookingID (PK, FK), ProgramID (PK, FK), PointsUsed |

## Relationships

1. An **AIRLINE** <ins>operates</ins> zero or many **FLIGHTS**. A **FLIGHT** <ins>is operated by</ins> exactly one **AIRLINE**.
2. An **AIRPORT** <ins>is the departure point for</ins> zero or many **FLIGHTS**. A **FLIGHT** <ins>departs from</ins> exactly one **AIRPORT**.
3. An **AIRPORT** <ins>is the arrival point for</ins> zero or many **FLIGHTS**. A **FLIGHT** <ins>arrives at</ins> exactly one **AIRPORT**.
4. A **PASSENGER** <ins>makes</ins> zero or many **BOOKINGS**. A **BOOKING** <ins>is made by</ins> exactly one **PASSENGER**.
5. A **BOOKING** <ins>includes</ins> one or many **FLIGHTS**. A **FLIGHT** <ins>is included in</ins> zero or many **BOOKINGS**. (M:N, resolved by **BOOKING_FLIGHT**)
6. A **BOOKING** <ins>is paid with</ins> zero or many **REWARD_PROGRAMS**. A **REWARD_PROGRAM** <ins>pays for</ins> zero or many **BOOKINGS**. (M:N, resolved by **BOOKING_PAYMENT**)
7. A **BOOKING** <ins>has</ins> one or many **BOOKING_FLIGHTS**. A **BOOKING_FLIGHT** <ins>belongs to</ins> exactly one **BOOKING**.
8. A **FLIGHT** <ins>has</ins> zero or many **BOOKING_FLIGHTS**. A **BOOKING_FLIGHT** <ins>refers to</ins> exactly one **FLIGHT**.
9. A **BOOKING** <ins>has</ins> zero or many **BOOKING_PAYMENTS**. A **BOOKING_PAYMENT** <ins>belongs to</ins> exactly one **BOOKING**.
10. A **REWARD_PROGRAM** <ins>has</ins> zero or many **BOOKING_PAYMENTS**. A **BOOKING_PAYMENT** <ins>uses</ins> exactly one **REWARD_PROGRAM**.

## Assumptions (Questions and Answers)

1. Can a **FLIGHT** be operated by more than one **AIRLINE**? **No.** Codeshares are not tracked; each flight has one operating airline.
2. Can a **FLIGHT** depart from or arrive at more than one **AIRPORT**? **No.** Each flight is one leg with one departure and one arrival airport.
3. Can a **BOOKING** belong to more than one **PASSENGER**? **No.** Each booking is for one passenger.
4. Can a **BOOKING** include more than one **FLIGHT**? **Yes.** Connections are booked as one booking with several flights.
5. Can a **BOOKING** be paid with more than one **REWARD_PROGRAM**? **Yes.** For example, Amex points and Chase points on the same ticket.
6. Can a **BOOKING** be paid with cash only? **Yes.** It would have no BOOKING_PAYMENT rows, and CashPaid holds the amount.
7. Is every flight bookable with miles? **No.** MilesFare is NULL when a flight can't be booked with miles.
8. Must a seat number be assigned at booking? **No.** SeatNumber is NULL until a seat is assigned.
9. Is a phone number required for a passenger? **No.** Email is required; phone is optional.
10. If a **BOOKING** is deleted, are its BOOKING_FLIGHT and BOOKING_PAYMENT rows deleted too? **Yes.** The associative (weak) entities use ON DELETE CASCADE.
11. Are all entities strong except the associative ones? **Yes.** BOOKING_FLIGHT and BOOKING_PAYMENT are weak (identifying, solid lines); all other relationships are non-identifying (dotted lines).
12. Does the database only cover domestic U.S. flights? **Yes.** International airports are not included.

## ER Diagram

![ER Diagram](erd.png)

## Database Queries
All commands (CREATE, INSERT, and queries) are in **assignment2.sql**. Each table has 5+ records, and each table is queried three ways.

### Query 1: List all passengers and all of their information
```sql
SELECT * FROM PASSENGER;
```
![Query 1 output](q1.png)

### Query 2: List passenger names and emails sorted by last name
```sql
SELECT FirstName, LastName, Email
FROM PASSENGER
ORDER BY LastName;
```
![Query 2 output](q2.png)

### Query 3: List passengers who did not provide a phone number
```sql
SELECT FirstName, LastName, Email
FROM PASSENGER
WHERE Phone IS NULL;
```
![Query 3 output](q3.png)

### Query 4: List all airlines
```sql
SELECT * FROM AIRLINE;
```
![Query 4 output](q4.png)

### Query 5: List the airlines with codes UA or AA
```sql
SELECT AirlineName, AirlineCode
FROM AIRLINE
WHERE AirlineCode IN ('UA', 'AA');
```
![Query 5 output](q5.png)

### Query 6 (JOIN + HAVING): Airlines operating 2 or more flights
```sql
SELECT A.AirlineName, COUNT(F.FlightID) AS NumberOfFlights
FROM AIRLINE A
INNER JOIN FLIGHT F ON A.AirlineID = F.AirlineID
GROUP BY A.AirlineName
HAVING COUNT(F.FlightID) >= 2;
```
![Query 6 output](q6.png)

### Query 7: List all airports
```sql
SELECT * FROM AIRPORT;
```
![Query 7 output](q7.png)

### Query 8: List airports in California or Texas
```sql
SELECT AirportCode, AirportName, City, State
FROM AIRPORT
WHERE State IN ('CA', 'TX');
```
![Query 8 output](q8.png)

### Query 9 (LEFT JOIN): Number of departing flights from each airport
```sql
SELECT AP.AirportCode, AP.City, COUNT(F.FlightID) AS DepartingFlights
FROM AIRPORT AP
LEFT JOIN FLIGHT F ON AP.AirportCode = F.DepartureAirport
GROUP BY AP.AirportCode, AP.City
ORDER BY DepartingFlights DESC;
```
![Query 9 output](q9.png)

### Query 10: List all flights
```sql
SELECT * FROM FLIGHT;
```
![Query 10 output](q10.png)

### Query 11: Cheapest flights under $200, lowest fare first
```sql
SELECT FlightNumber, DepartureAirport, ArrivalAirport, DepartureTime, CashFare
FROM FLIGHT
WHERE CashFare < 200
ORDER BY CashFare ASC;
```
![Query 11 output](q11.png)

### Query 12 (JOIN): Each flight with its airline and departure/arrival cities
```sql
SELECT F.FlightNumber, A.AirlineName,
       D.City AS FromCity, R.City AS ToCity,
       F.DepartureTime, F.CashFare, F.MilesFare
FROM FLIGHT F
INNER JOIN AIRLINE A ON F.AirlineID = A.AirlineID
INNER JOIN AIRPORT D ON F.DepartureAirport = D.AirportCode
INNER JOIN AIRPORT R ON F.ArrivalAirport = R.AirportCode
ORDER BY F.CashFare;
```
![Query 12 output](q12.png)

### Query 13: List all reward programs
```sql
SELECT * FROM REWARD_PROGRAM;
```
![Query 13 output](q13.png)

### Query 14: List only credit card reward programs
```sql
SELECT ProgramName
FROM REWARD_PROGRAM
WHERE ProgramType = 'Credit Card';
```
![Query 14 output](q14.png)

### Query 15 (JOIN): Total points redeemed through each program
```sql
SELECT RP.ProgramName, RP.ProgramType, SUM(BP.PointsUsed) AS TotalPointsUsed
FROM REWARD_PROGRAM RP
INNER JOIN BOOKING_PAYMENT BP ON RP.ProgramID = BP.ProgramID
GROUP BY RP.ProgramName, RP.ProgramType
ORDER BY TotalPointsUsed DESC;
```
![Query 15 output](q15.png)

### Query 16: List all bookings
```sql
SELECT * FROM BOOKING;
```
![Query 16 output](q16.png)

### Query 17 (JOIN): Confirmed bookings with the passenger's name
```sql
SELECT B.BookingID, P.FirstName, P.LastName, B.BookingDate, B.CashPaid
FROM BOOKING B
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
WHERE B.Status = 'Confirmed';
```
![Query 17 output](q17.png)

### Query 18 (JOIN): Last-minute bookings - first flight departs within 3 days of booking
```sql
SELECT B.BookingID, P.FirstName, P.LastName, B.BookingDate,
       MIN(F.DepartureTime) AS FirstDeparture,
       DATEDIFF(MIN(F.DepartureTime), B.BookingDate) AS DaysBeforeFlight
FROM BOOKING B
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN BOOKING_FLIGHT BF ON B.BookingID = BF.BookingID
INNER JOIN FLIGHT F ON BF.FlightID = F.FlightID
GROUP BY B.BookingID, P.FirstName, P.LastName, B.BookingDate
HAVING DATEDIFF(MIN(F.DepartureTime), B.BookingDate) <= 3;
```
![Query 18 output](q18.png)

### Query 19: List all booking/flight records
```sql
SELECT * FROM BOOKING_FLIGHT;
```
![Query 19 output](q19.png)

### Query 20 (HAVING): Bookings that include more than one flight (connections)
```sql
SELECT BookingID, COUNT(FlightID) AS NumberOfFlights
FROM BOOKING_FLIGHT
GROUP BY BookingID
HAVING COUNT(FlightID) > 1;
```
![Query 20 output](q20.png)

### Query 21 (JOIN): Full itinerary for each passenger
```sql
SELECT P.FirstName, P.LastName, F.FlightNumber,
       F.DepartureAirport, F.ArrivalAirport, F.DepartureTime,
       BF.SeatClass, BF.SeatNumber
FROM BOOKING_FLIGHT BF
INNER JOIN BOOKING B ON BF.BookingID = B.BookingID
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN FLIGHT F ON BF.FlightID = F.FlightID
ORDER BY P.LastName, F.DepartureTime;
```
![Query 21 output](q21.png)

### Query 22: List all booking payment records
```sql
SELECT * FROM BOOKING_PAYMENT;
```
![Query 22 output](q22.png)

### Query 23 (HAVING): Bookings paid with more than one reward program
```sql
SELECT BookingID, COUNT(ProgramID) AS ProgramsUsed, SUM(PointsUsed) AS TotalPoints
FROM BOOKING_PAYMENT
GROUP BY BookingID
HAVING COUNT(ProgramID) > 1;
```
![Query 23 output](q23.png)

### Query 24 (JOIN): Points + cash breakdown for each booking
```sql
SELECT B.BookingID, P.FirstName, P.LastName,
       RP.ProgramName, BP.PointsUsed, B.CashPaid
FROM BOOKING_PAYMENT BP
INNER JOIN BOOKING B ON BP.BookingID = B.BookingID
INNER JOIN PASSENGER P ON B.PassengerID = P.PassengerID
INNER JOIN REWARD_PROGRAM RP ON BP.ProgramID = RP.ProgramID
ORDER BY B.BookingID;
```
![Query 24 output](q24.png)

