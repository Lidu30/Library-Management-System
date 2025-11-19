📚 Library Database Management System

A relational database project for the DD1368 Database Technology course.

📌 Overview

This project implements a small Library Database Management System in PostgreSQL.
It includes tables for books, users, borrowing records, fines, and related data.
The sample dataset was provided by the course.
A short Python script is included to demonstrate how the database can be used from an application.

🗂 Project Structure
schemas.sql          – table definitions  
update_tables.sql    – foreign keys and validation rules  
insert_data.psql     – sample data (course-provided)  
queries.sql          – example SQL queries  
connect.py           – simple Python integration

💡 What the project covers

Relational database design

Constraints for data integrity

Example analytical and business queries

Connecting Python to PostgreSQL using psycopg2

🔧 Technologies

PostgreSQL

Python (psycopg2)

SQL