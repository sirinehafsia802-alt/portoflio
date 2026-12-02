-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Chargement des dimensions et du référentiel Territoire (MERGE : clés substituées stables, script rejouable).
USE SONEDE_DW;
GO
/* Dim_Temps : une ligne par jour, du 01/01/2000 au 31/12/2026 */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dim_Temps
AS
BEGIN
    SET NOCOUNT ON; SET DATEFIRST 1;
    DECLARE @id INT, @avant INT = (SELECT COUNT(*) FROM dbo.Dim_Temps);
    EXEC dbo.usp_Log_Debut 'PKG_Dimensions', 'Dim_Temps', @id OUTPUT;
    ;WITH n AS (SELECT TOP (DATEDIFF(DAY, '2000-01-01', '2026-12-31') + 1)
                       ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS i
                FROM sys.all_objects a CROSS JOIN sys.all_objects b),
          d AS (SELECT DATEADD(DAY, i, CAST('2000-01-01' AS DATE)) AS dt FROM n)
    INSERT INTO dbo.Dim_Temps (Date_Complete, Annee, Trimestre, Annee_Trimestre, Mois, Nom_Mois, Annee_Mois, Jour,
                               Jour_Semaine_Num, Jour_Semaine_Nom, Est_Debut_Mois, Est_Fin_Mois, Saison)
    SELECT dt, YEAR(dt), DATEPART(QUARTER, dt), CONCAT(YEAR(dt), '-T', DATEPART(QUARTER, dt)), MONTH(dt),
           CHOOSE(MONTH(dt), 'Janvier','Février','Mars','Avril','Mai','Juin','Juillet','Août','Septembre','Octobre','Novembre','Décembre'),
           CONVERT(CHAR(7), dt, 126), DAY(dt), DATEPART(WEEKDAY, dt),
           CHOOSE(DATEPART(WEEKDAY, dt), 'Lundi','Mardi','Mercredi','Jeudi','Vendredi','Samedi','Dimanche'),
           CASE WHEN DAY(dt) = 1 THEN 1 ELSE 0 END, CASE WHEN dt = EOMONTH(dt) THEN 1 ELSE 0 END,
           CASE WHEN MONTH(dt) BETWEEN 6 AND 9 THEN 'Été' ELSE 'Hors été' END
    FROM d WHERE NOT EXISTS (SELECT 1 FROM dbo.Dim_Temps t WHERE t.Date_Complete = d.dt);
    DECLARE @apres INT = (SELECT COUNT(*) FROM dbo.Dim_Temps);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', 9862, @apres, 0, N'Calendrier 2000-2026';
END;
GO
/* Référentiel Territoire : 24 gouvernorats, alias d'écriture, Dim_Territoire */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Referentiel_Territoire
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT; EXEC dbo.usp_Log_Debut 'PKG_Dimensions', 'Ref_Gouvernorat + Dim_Territoire', @id OUTPUT;
    MERGE dbo.Ref_Gouvernorat AS c
    USING (VALUES
      ('TN-11',N'Tunis',N'Grand Tunis',N'Nord'),('TN-12',N'Ariana',N'Grand Tunis',N'Nord'),('TN-13',N'Ben Arous',N'Grand Tunis',N'Nord'),
      ('TN-14',N'La Manouba',N'Grand Tunis',N'Nord'),('TN-21',N'Nabeul',N'Nord Est',N'Nord'),('TN-22',N'Zaghouan',N'Nord Est',N'Nord'),
      ('TN-23',N'Bizerte',N'Nord Est',N'Nord'),('TN-31',N'Béja',N'Nord Ouest',N'Nord'),('TN-32',N'Jendouba',N'Nord Ouest',N'Nord'),
      ('TN-33',N'Le Kef',N'Nord Ouest',N'Nord'),('TN-34',N'Siliana',N'Nord Ouest',N'Nord'),('TN-41',N'Kairouan',N'Centre Ouest',N'Centre'),
      ('TN-42',N'Kasserine',N'Centre Ouest',N'Centre'),('TN-43',N'Sidi Bouzid',N'Centre Ouest',N'Centre'),('TN-51',N'Sousse',N'Centre Est',N'Centre'),
      ('TN-52',N'Monastir',N'Centre Est',N'Centre'),('TN-53',N'Mahdia',N'Centre Est',N'Centre'),('TN-61',N'Sfax',N'Centre Est',N'Centre'),
      ('TN-71',N'Gafsa',N'Sud Ouest',N'Sud'),('TN-72',N'Tozeur',N'Sud Ouest',N'Sud'),('TN-73',N'Kébili',N'Sud Ouest',N'Sud'),
      ('TN-81',N'Gabès',N'Sud Est',N'Sud'),('TN-82',N'Médenine',N'Sud Est',N'Sud'),('TN-83',N'Tataouine',N'Sud Est',N'Sud')
    ) AS s (Code_ISO, Nom, Region, Zone) ON c.Code_ISO = s.Code_ISO
    WHEN MATCHED THEN UPDATE SET Nom_Gouvernorat = s.Nom, Region = s.Region, Zone = s.Zone
    WHEN NOT MATCHED THEN INSERT VALUES (s.Code_ISO, s.Nom, s.Region, s.Zone);

    -- Alias : nom officiel (la collation CI_AI couvre casse et accents), variantes, districts et zones SONEDE
    MERGE dbo.Ref_Gouvernorat_Alias AS c
    USING (
      SELECT Nom_Gouvernorat, Code_ISO, 'OFFICIEL' FROM dbo.Ref_Gouvernorat
      UNION ALL SELECT * FROM (VALUES
        (N'Manouba','TN-14','VARIANTE'),(N'Kebeli','TN-73','VARIANTE'),(N'Djerba','TN-82','VARIANTE'),
        (N'La Marsa','TN-11','DISTRICT'),(N'Bardo','TN-11','DISTRICT'),(N'Tunis Sud','TN-11','DISTRICT'),(N'El Manar','TN-11','DISTRICT'),
        (N'El Omrane Supérieur','TN-11','DISTRICT'),(N'Ezzahra','TN-13','DISTRICT'),(N'M. Bourguiba','TN-23','DISTRICT'),
        (N'Ml Bourguiba','TN-23','DISTRICT'),(N'M_ Bourguiba','TN-23','DISTRICT'),(N'Menzel Bourguiba','TN-23','DISTRICT'),
        (N'manzel bourguiba','TN-23','VARIANTE'),(N'M. Temime','TN-21','DISTRICT'),(N'Ml Temime','TN-21','DISTRICT'),
        (N'Grombalia','TN-21','DISTRICT'),(N'H. Sousse','TN-51','DISTRICT'),(N'Grand Sousse','TN-51','ZONE'),
        (N'Moknine','TN-52','DISTRICT'),(N'M''saken','TN-51','DISTRICT'),(N'Sfax Nord','TN-61','DISTRICT'),(N'Sfax Sud','TN-61','DISTRICT'),
        (N'Grand Sfax','TN-61','ZONE'),(N'Jerba','TN-82','DISTRICT')
      ) v (a, c, t)
    ) AS s (Alias_Nom, Code_ISO, Type_Alias) ON c.Alias_Nom = s.Alias_Nom COLLATE Latin1_General_100_CI_AI
    WHEN MATCHED THEN UPDATE SET Code_ISO = s.Code_ISO, Type_Alias = s.Type_Alias
    WHEN NOT MATCHED THEN INSERT VALUES (s.Alias_Nom, s.Code_ISO, s.Type_Alias);

    MERGE dbo.Dim_Territoire AS c
    USING (SELECT g.Code_ISO, g.Nom_Gouvernorat, g.Region, g.Zone, TRY_CONVERT(INT, p.Population_2024) AS Pop
           FROM dbo.Ref_Gouvernorat g
           LEFT JOIN SA_SONEDE.dbo.stg_Population_INS p ON p.Code_ISO COLLATE DATABASE_DEFAULT = g.Code_ISO) AS s
      ON c.Code_ISO = s.Code_ISO
    WHEN MATCHED THEN UPDATE SET Nom_Gouvernorat = s.Nom_Gouvernorat, Region = s.Region, Zone = s.Zone, Population_2024 = s.Pop
    WHEN NOT MATCHED THEN INSERT (Code_ISO, Nom_Gouvernorat, Region, Zone, District, Population_2024)
         VALUES (s.Code_ISO, s.Nom_Gouvernorat, s.Region, s.Zone, NULL, s.Pop);
    DECLARE @n INT = (SELECT COUNT(*) FROM dbo.Dim_Territoire), @a INT = (SELECT COUNT(*) FROM dbo.Ref_Gouvernorat_Alias);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', 24, @n, 0, N'24 gouvernorats, alias chargés';
END;
GO
/* Dim_Usage et Dim_Source_Production : listes de valeurs fixes */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dim_Usage_Source
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT; EXEC dbo.usp_Log_Debut 'PKG_Dimensions', 'Dim_Usage + Dim_Source_Production', @id OUTPUT;
    MERGE dbo.Dim_Usage AS c
    USING (VALUES ('DOMESTIQUE_BRANCHE',N'Domestique branché',N'Domestique',1),('DOMESTIQUE_NON_BRANCHE',N'Domestique non branché',N'Domestique',2),
                  ('COMMERCE',N'Commerce',N'Non domestique',3),('ADMINISTRATION',N'Administration',N'Non domestique',4),
                  ('MUNICIPAL',N'Municipal',N'Non domestique',5),('INDUSTRIE',N'Industrie',N'Non domestique',6),
                  ('TOURISME',N'Tourisme',N'Non domestique',7),('DIVERS',N'Divers',N'Non domestique',8)) s (c, l, g, o)
      ON c.Code_Usage = s.c
    WHEN MATCHED THEN UPDATE SET Libelle_Usage = s.l, Groupe_Usage = s.g, Ordre_Tri = s.o
    WHEN NOT MATCHED THEN INSERT VALUES (s.c, s.l, s.g, s.o);
    MERGE dbo.Dim_Source_Production AS c
    USING (VALUES ('TRAITEE',N'Eaux de surface traitées',N'Conventionnelle'),('SOUTERRAINE',N'Eaux souterraines',N'Conventionnelle'),
                  ('DESSALEE',N'Eaux dessalées',N'Non conventionnelle'),('DEFERRISEE',N'Eaux déferrisées',N'Non conventionnelle')) s (c, l, t)
      ON c.Code_Source = s.c
    WHEN MATCHED THEN UPDATE SET Libelle_Source = s.l, Type_Ressource = s.t
    WHEN NOT MATCHED THEN INSERT VALUES (s.c, s.l, s.t);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', 12, 12, 0, N'8 usages, 4 sources';
END;
GO
/* Dim_Pole_Production : sites de production lus dans le Staging (texte après le premier tiret) */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dim_Pole_Production
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT; EXEC dbo.usp_Log_Debut 'PKG_Dimensions', 'Dim_Pole_Production', @id OUTPUT;
    INSERT INTO dbo.Dim_Pole_Production (Nom_Pole)
    SELECT DISTINCT dbo.fn_Libelle(SUBSTRING(Source, CHARINDEX(N'-', Source) + 1, 200))
    FROM SA_SONEDE.dbo.stg_Production_Source s
    WHERE CHARINDEX(N'-', Source) > 0
      AND NOT EXISTS (SELECT 1 FROM dbo.Dim_Pole_Production p
                      WHERE p.Nom_Pole = dbo.fn_Libelle(SUBSTRING(s.Source, CHARINDEX(N'-', s.Source) + 1, 200)) COLLATE Latin1_General_100_CI_AI);
    DECLARE @n INT = (SELECT COUNT(*) FROM dbo.Dim_Pole_Production);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @n, @n, 0, NULL;
END;
GO
/* Dim_Barrage : barrages du bulletin ONAGRI, complétés par la fiche ONAGRI C3 (capacité, région, gouvernorat) */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dim_Barrage
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @id INT; EXEC dbo.usp_Log_Debut 'PKG_Dimensions', 'Dim_Barrage', @id OUTPUT;
    -- correspondance nom du bulletin -> nom de la fiche ONAGRI C3
    DECLARE @map TABLE (Code VARCHAR(30) COLLATE Latin1_General_100_CI_AI, Nom_Fiche NVARCHAR(60), Region NVARCHAR(20), Gouv NVARCHAR(50));
    INSERT INTO @map VALUES
     ('ABID',N'El Abid',NULL,NULL),('BARBARA',N'Barbara',NULL,NULL),('BEN METIR',N'Beni M''Tir',NULL,NULL),('BEZIRK',N'Bezirk',NULL,NULL),
     ('BIR M''CHERGA',N'Bir M''Cherga',NULL,NULL),('BOU-HEURTMA',N'Bou Heurtma',NULL,NULL),('CHIBA',N'Chiba',NULL,NULL),('EL BREK',N'El Brek',NULL,NULL),
     ('EL HAOUAREB',N'El Haouareb',N'Centre',N'Kairouan'),('GHEZALA',N'Ghezala',NULL,NULL),('GAMGOUM',N'Gamgoum',NULL,NULL),('HMA',N'Hma (Hammam ?)',NULL,NULL),
     ('HARKA',N'El Harka',NULL,NULL),('JOUMINE',N'Joumine',NULL,NULL),('KASSEB',N'Kasseb',NULL,NULL),('KEBIR',N'El Kebir (Jendouba)',NULL,NULL),
     ('LAKHMESS',N'Lakhmess',NULL,NULL),('LEBNA',N'Lebna',NULL,NULL),('MASRI',N'El Masri',NULL,NULL),('MELAH',N'El Melah',NULL,NULL),
     ('MELLEGUE',N'Mellègue',NULL,NULL),('MOULA',N'Moula',NULL,NULL),('NEBHANA',N'Nebhana',NULL,NULL),('RMEL',N'Rmel (Centre)',NULL,NULL),
     ('RMIL',N'Rmil',NULL,NULL),('S. EL BARRAK',N'Sidi El Barrak',NULL,NULL),('SARRAT',N'Sarrat',NULL,NULL),('SEJNANE',N'Sejnane',NULL,NULL),
     ('SIDI AÏCH',N'Sidi Aïch',N'Centre',N'Gafsa'),('SIDI SAAD',N'Sidi Saad',NULL,NULL),('SIDI SALEM',N'Sidi Salem',NULL,NULL),
     ('SILIANA',N'Siliana',NULL,NULL),('SFICIFA',N'Sficifa',NULL,NULL),('TINE',N'Tine',NULL,NULL),('ZARGA',N'Zarga',NULL,NULL),('ZIATINE',N'Ziatine',NULL,NULL);
    ;WITH b AS (SELECT DISTINCT UPPER(dbo.fn_Libelle(Nom_Barrage)) COLLATE Latin1_General_100_CI_AI AS Code
                FROM SA_SONEDE.dbo.stg_Barrages
                WHERE dbo.fn_Libelle(Nom_Barrage) NOT LIKE N'S%/%T%' AND UPPER(dbo.fn_Libelle(Nom_Barrage)) <> N'TOTAL'),
          a AS (SELECT Code, Nom_Arabe = MAX(Nom_Arabe)
                FROM (SELECT UPPER(dbo.fn_Libelle(Nom_Barrage)) COLLATE Latin1_General_100_CI_AI AS Code, dbo.fn_Libelle(Nom_Arabe) AS Nom_Arabe
                      FROM SA_SONEDE.dbo.stg_Barrages) x GROUP BY Code),
          s AS (SELECT b.Code, COALESCE(m.Nom_Fiche, b.Code) AS Nom, a.Nom_Arabe,
                       COALESCE(o.Region_ONAGRI COLLATE DATABASE_DEFAULT, m.Region) AS Region,
                       dbo.fn_Nombre(o.Capacite_Mm3) AS Capacite,
                       t.Territoire_Key
                FROM b JOIN a ON a.Code = b.Code
                LEFT JOIN @map m ON m.Code = b.Code
                LEFT JOIN SA_SONEDE.dbo.stg_Barrages_ONAGRI o ON o.Barrage COLLATE Latin1_General_100_CI_AI = m.Nom_Fiche
                LEFT JOIN dbo.Ref_Gouvernorat_Alias al ON al.Alias_Nom = COALESCE(o.Gouvernorat COLLATE DATABASE_DEFAULT, m.Gouv) COLLATE Latin1_General_100_CI_AI
                LEFT JOIN dbo.Dim_Territoire t ON t.Code_ISO = al.Code_ISO
                UNION ALL
                SELECT 'TOTAL', N'TOTAL (ensemble des barrages)', NULL, NULL, NULL, NULL)
    MERGE dbo.Dim_Barrage AS c USING s ON c.Code_Barrage = s.Code
    WHEN MATCHED THEN UPDATE SET Nom_Barrage = s.Nom, Nom_Arabe = s.Nom_Arabe, Region_Barrage = s.Region, Capacite_Mm3 = s.Capacite,
                                 Territoire_Key = s.Territoire_Key, Est_Total = CASE WHEN s.Code = 'TOTAL' THEN 1 ELSE 0 END
    WHEN NOT MATCHED THEN INSERT (Code_Barrage, Nom_Barrage, Nom_Arabe, Region_Barrage, Capacite_Mm3, Territoire_Key, Est_Total)
         VALUES (s.Code, s.Nom, s.Nom_Arabe, s.Region, s.Capacite, s.Territoire_Key, CASE WHEN s.Code = 'TOTAL' THEN 1 ELSE 0 END);
    DECLARE @n INT = (SELECT COUNT(*) FROM dbo.Dim_Barrage);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @n, @n, 0, N'Barrages du bulletin + membre TOTAL';
END;
GO
