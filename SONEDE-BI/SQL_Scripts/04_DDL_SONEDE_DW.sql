-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Structure de l'entrepôt SONEDE_DW : schéma en constellation (6 dimensions, 9 faits),
-- référentiel territoire, tables techniques ETL, clés IDENTITY, clés étrangères et index.
USE SONEDE_DW;
GO
-- Suppression dans l'ordre inverse des dépendances (script ré-exécutable)
DROP TABLE IF EXISTS dbo.Erreurs_ETL, dbo.Log_ETL_Execution;
DROP TABLE IF EXISTS dbo.Fait_Barrages, dbo.Fait_Production, dbo.Fait_Distribution, dbo.Fait_Consommation,
                     dbo.Fait_Abonnes, dbo.Fait_Desserte, dbo.Fait_Casses, dbo.Fait_Fuites, dbo.Fait_Qualite;
DROP TABLE IF EXISTS dbo.Dim_Barrage, dbo.Dim_Territoire, dbo.Dim_Usage, dbo.Dim_Source_Production,
                     dbo.Dim_Pole_Production, dbo.Dim_Temps, dbo.Ref_Gouvernorat_Alias, dbo.Ref_Gouvernorat;
GO
/* ---------- Tables techniques ETL ---------- */
CREATE TABLE dbo.Log_ETL_Execution (
    Execution_ID     INT IDENTITY(1,1) CONSTRAINT PK_Log_ETL PRIMARY KEY,
    Nom_Package      VARCHAR(100) NOT NULL,
    Etape            VARCHAR(100) NULL,
    Date_Debut       DATETIME2(0) NOT NULL DEFAULT SYSDATETIME(),
    Date_Fin         DATETIME2(0) NULL,
    Statut           VARCHAR(10)  NOT NULL DEFAULT 'EN_COURS'
                     CONSTRAINT CK_Log_Statut CHECK (Statut IN ('EN_COURS','SUCCES','ECHEC')),
    Lignes_Lues      INT NULL,
    Lignes_Chargees  INT NULL,
    Lignes_Erreur    INT NULL,
    Message          NVARCHAR(4000) NULL
);
CREATE TABLE dbo.Erreurs_ETL (
    Erreur_ID        BIGINT IDENTITY(1,1) CONSTRAINT PK_Erreurs_ETL PRIMARY KEY,
    Execution_ID     INT NULL CONSTRAINT FK_Erreurs_Log REFERENCES dbo.Log_ETL_Execution(Execution_ID),
    Table_Cible      VARCHAR(100) NOT NULL,
    Source_Fichier   NVARCHAR(260) NULL,
    Colonne          NVARCHAR(128) NULL,
    Valeur_Rejetee   NVARCHAR(400) NULL,
    Motif            NVARCHAR(400) NOT NULL,
    Date_Erreur      DATETIME2(0) NOT NULL DEFAULT SYSDATETIME()
);
CREATE INDEX IX_Log_Package_Debut ON dbo.Log_ETL_Execution(Nom_Package, Date_Debut);
CREATE INDEX IX_Erreurs_Execution ON dbo.Erreurs_ETL(Execution_ID);
CREATE INDEX IX_Erreurs_Table_Motif ON dbo.Erreurs_ETL(Table_Cible, Motif);
GO
/* ---------- Référentiel territoire ---------- */
CREATE TABLE dbo.Ref_Gouvernorat (
    Code_ISO          CHAR(5)      NOT NULL CONSTRAINT PK_Ref_Gouvernorat PRIMARY KEY,
    Nom_Gouvernorat   NVARCHAR(50) NOT NULL,
    Region            NVARCHAR(30) NOT NULL,
    Zone              NVARCHAR(10) NOT NULL
);
CREATE TABLE dbo.Ref_Gouvernorat_Alias (
    Alias_Nom   NVARCHAR(60) COLLATE Latin1_General_100_CI_AI NOT NULL CONSTRAINT PK_Ref_Alias PRIMARY KEY,
    Code_ISO    CHAR(5) NOT NULL CONSTRAINT FK_Alias_Gouvernorat REFERENCES dbo.Ref_Gouvernorat(Code_ISO),
    Type_Alias  VARCHAR(10) NOT NULL CONSTRAINT CK_Alias_Type CHECK (Type_Alias IN ('OFFICIEL','VARIANTE','DISTRICT','ZONE'))
);
GO
/* ---------- Dimensions ---------- */
CREATE TABLE dbo.Dim_Temps (
    Temps_Key         INT IDENTITY(1,1) CONSTRAINT PK_Dim_Temps PRIMARY KEY,
    Date_Complete     DATE        NOT NULL CONSTRAINT UQ_Dim_Temps_Date UNIQUE,
    Annee             SMALLINT    NOT NULL,
    Trimestre         TINYINT     NOT NULL,
    Annee_Trimestre   CHAR(7)     NOT NULL,
    Mois              TINYINT     NOT NULL,
    Nom_Mois          VARCHAR(10) NOT NULL,
    Annee_Mois        CHAR(7)     NOT NULL,
    Jour              TINYINT     NOT NULL,
    Jour_Semaine_Num  TINYINT     NOT NULL,
    Jour_Semaine_Nom  VARCHAR(10) NOT NULL,
    Est_Debut_Mois    BIT         NOT NULL,
    Est_Fin_Mois      BIT         NOT NULL,
    Saison            VARCHAR(10) NOT NULL
);
CREATE INDEX IX_Dim_Temps_Annee_Mois ON dbo.Dim_Temps(Annee, Mois);

CREATE TABLE dbo.Dim_Territoire (
    Territoire_Key    INT IDENTITY(1,1) CONSTRAINT PK_Dim_Territoire PRIMARY KEY,
    Code_ISO          CHAR(5)      NOT NULL CONSTRAINT UQ_Dim_Territoire_ISO UNIQUE,
    Nom_Gouvernorat   NVARCHAR(50) NOT NULL,
    Region            NVARCHAR(30) NOT NULL,
    Zone              NVARCHAR(10) NOT NULL,
    District          NVARCHAR(60) NULL,
    Population_2024   INT NULL
);
CREATE TABLE dbo.Dim_Usage (
    Usage_Key         INT IDENTITY(1,1) CONSTRAINT PK_Dim_Usage PRIMARY KEY,
    Code_Usage        VARCHAR(25)  NOT NULL CONSTRAINT UQ_Dim_Usage_Code UNIQUE,
    Libelle_Usage     NVARCHAR(40) NOT NULL,
    Groupe_Usage      NVARCHAR(20) NOT NULL,
    Ordre_Tri         TINYINT      NOT NULL
);
CREATE TABLE dbo.Dim_Barrage (
    Barrage_Key       INT IDENTITY(1,1) CONSTRAINT PK_Dim_Barrage PRIMARY KEY,
    Code_Barrage      VARCHAR(30)  NOT NULL CONSTRAINT UQ_Dim_Barrage_Code UNIQUE,
    Nom_Barrage       NVARCHAR(60) NOT NULL,
    Nom_Arabe         NVARCHAR(60) NULL,
    Region_Barrage    NVARCHAR(20) NULL,
    Capacite_Mm3      DECIMAL(18,3) NULL,
    Territoire_Key    INT NULL CONSTRAINT FK_Barrage_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Est_Total         BIT NOT NULL DEFAULT 0
);
CREATE TABLE dbo.Dim_Source_Production (
    Source_Key        INT IDENTITY(1,1) CONSTRAINT PK_Dim_Source PRIMARY KEY,
    Code_Source       VARCHAR(20)  NOT NULL CONSTRAINT UQ_Dim_Source_Code UNIQUE,
    Libelle_Source    NVARCHAR(40) NOT NULL,
    Type_Ressource    NVARCHAR(30) NOT NULL
);
CREATE TABLE dbo.Dim_Pole_Production (
    Pole_Key          INT IDENTITY(1,1) CONSTRAINT PK_Dim_Pole PRIMARY KEY,
    Nom_Pole          NVARCHAR(60) COLLATE Latin1_General_100_CI_AI NOT NULL CONSTRAINT UQ_Dim_Pole_Nom UNIQUE
);
GO
/* ---------- Faits ---------- */
CREATE TABLE dbo.Fait_Barrages (
    Fait_Barrages_ID     BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Barrages PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FBar_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Barrage_Key          INT NOT NULL CONSTRAINT FK_FBar_Barrage REFERENCES dbo.Dim_Barrage(Barrage_Key),
    Territoire_Key       INT NULL CONSTRAINT FK_FBar_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Stock_Mm3            DECIMAL(18,3) NULL,
    Stock_Annee_Prec_Mm3 DECIMAL(18,3) NULL,
    Taux_Remplissage_Pct DECIMAL(9,2)  NULL,
    Apports_Mois_Mm3     DECIMAL(18,3) NULL,
    Apports_Cumules_Mm3  DECIMAL(18,3) NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL,
    CONSTRAINT UQ_Fait_Barrages UNIQUE (Temps_Key, Barrage_Key)
);
CREATE TABLE dbo.Fait_Production (
    Fait_Production_ID   BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Production PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FProd_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Source_Key           INT NOT NULL CONSTRAINT FK_FProd_Source REFERENCES dbo.Dim_Source_Production(Source_Key),
    Pole_Key             INT NOT NULL CONSTRAINT FK_FProd_Pole REFERENCES dbo.Dim_Pole_Production(Pole_Key),
    Volume_Produit_Mm3   DECIMAL(18,3) NOT NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Distribution (
    Fait_Distribution_ID BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Distribution PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FDist_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Territoire_Key       INT NULL CONSTRAINT FK_FDist_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Zone_Distribution    NVARCHAR(60) NULL,
    Niveau_Geo           VARCHAR(12) NOT NULL CONSTRAINT CK_FDist_Niveau CHECK (Niveau_Geo IN ('NATIONAL','ZONE')),
    Volume_Distribue_1000m3 DECIMAL(18,3) NOT NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Consommation (
    Fait_Consommation_ID BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Consommation PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FConso_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Territoire_Key       INT NULL CONSTRAINT FK_FConso_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Usage_Key            INT NOT NULL CONSTRAINT FK_FConso_Usage REFERENCES dbo.Dim_Usage(Usage_Key),
    District             NVARCHAR(60) NULL,
    Type_Mesure          VARCHAR(20) NOT NULL CONSTRAINT CK_FConso_Type CHECK (Type_Mesure IN ('DISTRICT_USAGE','FACTUREE_NATIONALE')),
    Volume_1000m3        DECIMAL(18,3) NOT NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Abonnes (
    Fait_Abonnes_ID      BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Abonnes PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FAbo_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Territoire_Key       INT NULL CONSTRAINT FK_FAbo_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Usage_Key            INT NULL CONSTRAINT FK_FAbo_Usage REFERENCES dbo.Dim_Usage(Usage_Key),
    District             NVARCHAR(60) NULL,
    Type_Mesure          VARCHAR(25) NOT NULL CONSTRAINT CK_FAbo_Type CHECK (Type_Mesure IN ('ABONNES_DISTRICT_ANNUEL','ABONNES_NATIONAL_TRIM','BRANCHEMENTS_NATIONAL','MENAGES_NATIONAL')),
    Nb_Abonnes           INT NULL,
    Nb_Branchements      INT NULL,
    Menages_1000         DECIMAL(18,3) NULL,
    Menages_Branches_1000 DECIMAL(18,3) NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Desserte (
    Fait_Desserte_ID     BIGINT IDENTITY(1,1) CONSTRAINT PK_Fait_Desserte PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FDes_Temps REFERENCES dbo.Dim_Temps(Temps_Key),
    Territoire_Key       INT NULL CONSTRAINT FK_FDes_Territoire REFERENCES dbo.Dim_Territoire(Territoire_Key),
    Niveau_Geo           VARCHAR(12) NOT NULL CONSTRAINT CK_FDes_Niveau CHECK (Niveau_Geo IN ('NATIONAL','GOUVERNORAT')),
    Pop_Communal_1000    DECIMAL(18,3) NULL,
    Pop_Non_Communal_1000 DECIMAL(18,3) NULL,
    Desservie_Communal_SONEDE_1000 DECIMAL(18,3) NULL,
    Desservie_NonCom_SONEDE_1000   DECIMAL(18,3) NULL,
    Desservie_NonCom_GR_1000       DECIMAL(18,3) NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Casses (
    Fait_Casses_ID       INT IDENTITY(1,1) CONSTRAINT PK_Fait_Casses PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FCas_Temps REFERENCES dbo.Dim_Temps(Temps_Key) CONSTRAINT UQ_Fait_Casses UNIQUE,
    Adduction_Casses_Spontanees    INT NULL,
    Adduction_Casses_Provoquees    INT NULL,
    Distribution_Casses_Spontanees INT NULL,
    Distribution_Casses_Provoquees INT NULL,
    Total_Casses AS (ISNULL(Adduction_Casses_Spontanees,0)+ISNULL(Adduction_Casses_Provoquees,0)+ISNULL(Distribution_Casses_Spontanees,0)+ISNULL(Distribution_Casses_Provoquees,0)) PERSISTED,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Fuites (
    Fait_Fuites_ID       INT IDENTITY(1,1) CONSTRAINT PK_Fait_Fuites PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FFui_Temps REFERENCES dbo.Dim_Temps(Temps_Key) CONSTRAINT UQ_Fait_Fuites UNIQUE,
    Fuites_Adduction     INT NULL,
    Fuites_Distribution  INT NULL,
    Fuites_Branchement   INT NULL,
    Total_Fuites AS (ISNULL(Fuites_Adduction,0)+ISNULL(Fuites_Distribution,0)+ISNULL(Fuites_Branchement,0)) PERSISTED,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
CREATE TABLE dbo.Fait_Qualite (
    Fait_Qualite_ID      INT IDENTITY(1,1) CONSTRAINT PK_Fait_Qualite PRIMARY KEY,
    Temps_Key            INT NOT NULL CONSTRAINT FK_FQua_Temps REFERENCES dbo.Dim_Temps(Temps_Key) CONSTRAINT UQ_Fait_Qualite UNIQUE,
    Nb_Prelevements      INT NOT NULL,
    Nb_Cas_Impropres     INT NOT NULL,
    Source_Fichier       NVARCHAR(260) NOT NULL
);
GO
/* ---------- Index sur les clés étrangères des faits ---------- */
CREATE INDEX IX_FBar_Barrage ON dbo.Fait_Barrages(Barrage_Key);
CREATE INDEX IX_FBar_Territoire ON dbo.Fait_Barrages(Territoire_Key);
CREATE INDEX IX_FProd_Temps ON dbo.Fait_Production(Temps_Key) INCLUDE (Volume_Produit_Mm3);
CREATE INDEX IX_FProd_Source ON dbo.Fait_Production(Source_Key);
CREATE INDEX IX_FProd_Pole ON dbo.Fait_Production(Pole_Key);
CREATE INDEX IX_FDist_Temps ON dbo.Fait_Distribution(Temps_Key) INCLUDE (Volume_Distribue_1000m3);
CREATE INDEX IX_FDist_Territoire ON dbo.Fait_Distribution(Territoire_Key);
CREATE INDEX IX_FConso_Temps ON dbo.Fait_Consommation(Temps_Key) INCLUDE (Volume_1000m3);
CREATE INDEX IX_FConso_Territoire ON dbo.Fait_Consommation(Territoire_Key);
CREATE INDEX IX_FConso_Usage ON dbo.Fait_Consommation(Usage_Key);
CREATE INDEX IX_FAbo_Temps ON dbo.Fait_Abonnes(Temps_Key);
CREATE INDEX IX_FAbo_Territoire ON dbo.Fait_Abonnes(Territoire_Key);
CREATE INDEX IX_FAbo_Usage ON dbo.Fait_Abonnes(Usage_Key);
CREATE INDEX IX_FDes_Temps ON dbo.Fait_Desserte(Temps_Key);
CREATE INDEX IX_FDes_Territoire ON dbo.Fait_Desserte(Territoire_Key);
GO
SELECT t.name AS Table_DW,
       CASE WHEN t.name LIKE 'Fait[_]%' THEN 'Fait' WHEN t.name LIKE 'Dim[_]%' THEN 'Dimension'
            WHEN t.name LIKE 'Ref[_]%' THEN 'Référentiel' ELSE 'Technique ETL' END AS Type_Table,
       (SELECT COUNT(*) FROM sys.foreign_keys fk WHERE fk.parent_object_id = t.object_id) AS Nb_Cles_Etrangeres,
       (SELECT COUNT(*) FROM sys.indexes i WHERE i.object_id = t.object_id AND i.index_id > 0) AS Nb_Index
FROM sys.tables t ORDER BY Type_Table, t.name;
GO
