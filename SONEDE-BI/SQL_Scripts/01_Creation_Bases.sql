-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Création des deux bases : SA_SONEDE (Staging) et SONEDE_DW (entrepôt). Ré-exécutable.
USE master;
GO
IF DB_ID(N'SA_SONEDE') IS NULL CREATE DATABASE SA_SONEDE;
GO
IF DB_ID(N'SONEDE_DW') IS NULL CREATE DATABASE SONEDE_DW;
GO
SELECT name AS Base, create_date AS Date_Creation, collation_name AS Collation
FROM sys.databases WHERE name IN (N'SA_SONEDE', N'SONEDE_DW');
GO
