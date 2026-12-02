-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Tables de Staging : copie fidèle des fichiers sources, toutes les colonnes en NVARCHAR.
USE SA_SONEDE;
GO
DROP TABLE IF EXISTS dbo.stg_Barrages;
CREATE TABLE dbo.stg_Barrages (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Feuille] NVARCHAR(400) NULL,
    [Source_Name] NVARCHAR(400) NULL,
    [Nom_Barrage] NVARCHAR(400) NULL,
    [Apports_Jour] NVARCHAR(400) NULL,
    [Apports_Mois] NVARCHAR(400) NULL,
    [Apports_Cumules] NVARCHAR(400) NULL,
    [Taux_Remplissage] NVARCHAR(400) NULL,
    [Stock] NVARCHAR(400) NULL,
    [Stock_Annee_Prec] NVARCHAR(400) NULL,
    [Nom_Arabe] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Production_Source;
CREATE TABLE dbo.stg_Production_Source (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Source] NVARCHAR(400) NULL,
    [Volume_Produit_Mm3] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Production_Pole;
CREATE TABLE dbo.stg_Production_Pole (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Pole] NVARCHAR(400) NULL,
    [Production_Mm3] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Volume_Distribue_National;
CREATE TABLE dbo.stg_Volume_Distribue_National (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Mois] NVARCHAR(400) NULL,
    [Volume_1000m3] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Volume_Distribue_Gouvernorat;
CREATE TABLE dbo.stg_Volume_Distribue_Gouvernorat (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Gouvernorat] NVARCHAR(400) NULL,
    [Janvier] NVARCHAR(400) NULL,
    [Fevrier] NVARCHAR(400) NULL,
    [Mars] NVARCHAR(400) NULL,
    [Avril] NVARCHAR(400) NULL,
    [Mai] NVARCHAR(400) NULL,
    [Juin] NVARCHAR(400) NULL,
    [Juillet] NVARCHAR(400) NULL,
    [Aout] NVARCHAR(400) NULL,
    [Septembre] NVARCHAR(400) NULL,
    [Octobre] NVARCHAR(400) NULL,
    [Novembre] NVARCHAR(400) NULL,
    [Decembre] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Conso_Usage;
CREATE TABLE dbo.stg_Conso_Usage (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [District] NVARCHAR(400) NULL,
    [Code_District] NVARCHAR(400) NULL,
    [Domestique_Branche] NVARCHAR(400) NULL,
    [Domestique_Non_Branche] NVARCHAR(400) NULL,
    [Commerce] NVARCHAR(400) NULL,
    [Administration] NVARCHAR(400) NULL,
    [Municipal] NVARCHAR(400) NULL,
    [Industrie] NVARCHAR(400) NULL,
    [Tourisme] NVARCHAR(400) NULL,
    [Divers] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Conso_Facturee;
CREATE TABLE dbo.stg_Conso_Facturee (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Secteur] NVARCHAR(400) NULL,
    [Volume_1000m3] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Casses;
CREATE TABLE dbo.stg_Casses (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Adduction_Casses_Spontanees] NVARCHAR(400) NULL,
    [Adduction_Casses_Provoquees] NVARCHAR(400) NULL,
    [Distribution_Casses_Spontanees] NVARCHAR(400) NULL,
    [Distribution_Casses_Provoquees] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Fuites;
CREATE TABLE dbo.stg_Fuites (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Adduction] NVARCHAR(400) NULL,
    [Distribution] NVARCHAR(400) NULL,
    [Branchement] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Analyses_Bacterio;
CREATE TABLE dbo.stg_Analyses_Bacterio (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Designation] NVARCHAR(400) NULL,
    [Nb_Prelevements] NVARCHAR(400) NULL,
    [Nb_Cas_Impropres] NVARCHAR(400) NULL,
    [Pct_Cas_Impropres] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Abonnes_Annuels;
CREATE TABLE dbo.stg_Abonnes_Annuels (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [District] NVARCHAR(400) NULL,
    [Domestique_Branche] NVARCHAR(400) NULL,
    [Domestique_Non_Branche] NVARCHAR(400) NULL,
    [Commerce] NVARCHAR(400) NULL,
    [Administration] NVARCHAR(400) NULL,
    [Municipal] NVARCHAR(400) NULL,
    [Industrie] NVARCHAR(400) NULL,
    [Tourisme] NVARCHAR(400) NULL,
    [Divers] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Abonnes_Trimestre;
CREATE TABLE dbo.stg_Abonnes_Trimestre (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee_Trimestre] NVARCHAR(400) NULL,
    [Domestique_Branche] NVARCHAR(400) NULL,
    [Domestique_Non_Branche] NVARCHAR(400) NULL,
    [Commerce] NVARCHAR(400) NULL,
    [Administration] NVARCHAR(400) NULL,
    [Municipal] NVARCHAR(400) NULL,
    [Industrie] NVARCHAR(400) NULL,
    [Tourisme] NVARCHAR(400) NULL,
    [Divers] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Desserte_Gouvernorat;
CREATE TABLE dbo.stg_Desserte_Gouvernorat (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Gouvernorat] NVARCHAR(400) NULL,
    [Type_Population] NVARCHAR(400) NULL,
    [Valeur_1000_hab] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Desserte_Globale;
CREATE TABLE dbo.stg_Desserte_Globale (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Pop_Communal] NVARCHAR(400) NULL,
    [Pop_Non_Communal] NVARCHAR(400) NULL,
    [Desservie_Communal_SONEDE] NVARCHAR(400) NULL,
    [Desservie_Non_Communal_SONEDE] NVARCHAR(400) NULL,
    [Desservie_Non_Communal_GR] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Branchements_Global;
CREATE TABLE dbo.stg_Branchements_Global (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Entreprises] NVARCHAR(400) NULL,
    [Sonede] NVARCHAR(400) NULL,
    [Total] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Taux_Branchement_Global;
CREATE TABLE dbo.stg_Taux_Branchement_Global (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Menages_Communal] NVARCHAR(400) NULL,
    [Menages_Non_Communal] NVARCHAR(400) NULL,
    [Menages_Communal_Branches] NVARCHAR(400) NULL,
    [Menages_Non_Communal_Branches] NVARCHAR(400) NULL,
    [Taux_Communal] NVARCHAR(400) NULL,
    [Taux_Non_Communal] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Tarifs;
CREATE TABLE dbo.stg_Tarifs (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Annee] NVARCHAR(400) NULL,
    [Tranche] NVARCHAR(400) NULL,
    [Tarif_Millimes] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Barrages_ONAGRI;
CREATE TABLE dbo.stg_Barrages_ONAGRI (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Barrage] NVARCHAR(400) NULL,
    [Region_ONAGRI] NVARCHAR(400) NULL,
    [Gouvernorat] NVARCHAR(400) NULL,
    [Capacite_Mm3] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
DROP TABLE IF EXISTS dbo.stg_Population_INS;
CREATE TABLE dbo.stg_Population_INS (
    Stg_ID INT IDENTITY(1,1) PRIMARY KEY,
    [Gouvernorat] NVARCHAR(400) NULL,
    [Code_ISO] NVARCHAR(400) NULL,
    [Population_2024] NVARCHAR(400) NULL,
    Source_Fichier NVARCHAR(260) NOT NULL,
    Date_Chargement DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
GO
SELECT t.name AS Table_Staging, COUNT(c.column_id) AS Nb_Colonnes
FROM sys.tables t JOIN sys.columns c ON c.object_id = t.object_id
WHERE t.name LIKE 'stg[_]%' GROUP BY t.name ORDER BY t.name;
GO
