-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Chargement des 9 tables de faits depuis le Staging : typage (T04, T08), dates (T05, T13), dépivotage (T11),
-- exclusion des totaux (T02), Lookup vers les dimensions (T06). Toute ligne sans correspondance va dans Erreurs_ETL.
-- Chaque procédure recharge entièrement son fait (rejouable) et écrit une ligne dans Log_ETL_Execution.
USE SONEDE_DW;
GO
/* ===================== Fait_Casses ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Casses AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Casses', @id OUTPUT;
  BEGIN TRY
    SELECT s.Annee, s.Source_Fichier, t.Temps_Key,
           a1 = dbo.fn_Nombre(s.Adduction_Casses_Spontanees), a2 = dbo.fn_Nombre(s.Adduction_Casses_Provoquees),
           d1 = dbo.fn_Nombre(s.Distribution_Casses_Spontanees), d2 = dbo.fn_Nombre(s.Distribution_Casses_Provoquees)
    INTO #c FROM SA_SONEDE.dbo.stg_Casses s
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(s.Annee)), 1, 1);
    SET @lues = @@ROWCOUNT;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Casses', Source_Fichier, 'Annee', Annee, N'Date absente de Dim_Temps' FROM #c WHERE Temps_Key IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Casses;
    INSERT INTO dbo.Fait_Casses (Temps_Key, Adduction_Casses_Spontanees, Adduction_Casses_Provoquees, Distribution_Casses_Spontanees, Distribution_Casses_Provoquees, Source_Fichier)
    SELECT Temps_Key, a1, a2, d1, d2, Source_Fichier FROM #c WHERE Temps_Key IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Fuites ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Fuites AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Fuites', @id OUTPUT;
  BEGIN TRY
    SELECT s.Annee, s.Source_Fichier, t.Temps_Key, ad = dbo.fn_Nombre(s.Adduction), di = dbo.fn_Nombre(s.Distribution), br = dbo.fn_Nombre(s.Branchement)
    INTO #f FROM SA_SONEDE.dbo.stg_Fuites s
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(s.Annee)), 1, 1);
    SET @lues = @@ROWCOUNT;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Fuites', Source_Fichier, 'Annee', Annee, N'Date absente de Dim_Temps' FROM #f WHERE Temps_Key IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Fuites;
    INSERT INTO dbo.Fait_Fuites (Temps_Key, Fuites_Adduction, Fuites_Distribution, Fuites_Branchement, Source_Fichier)
    SELECT Temps_Key, ad, di, br, Source_Fichier FROM #f WHERE Temps_Key IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Qualite ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Qualite AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Qualite', @id OUTPUT;
  BEGIN TRY
    SELECT s.Designation, s.Source_Fichier, t.Temps_Key, p = dbo.fn_Nombre(s.Nb_Prelevements), c = dbo.fn_Nombre(s.Nb_Cas_Impropres)
    INTO #q FROM SA_SONEDE.dbo.stg_Analyses_Bacterio s
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(s.Designation)), 1, 1);
    SET @lues = @@ROWCOUNT;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Qualite', Source_Fichier, 'Designation', Designation,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' ELSE N'Valeur non numérique' END
    FROM #q WHERE Temps_Key IS NULL OR p IS NULL OR c IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Qualite;
    INSERT INTO dbo.Fait_Qualite (Temps_Key, Nb_Prelevements, Nb_Cas_Impropres, Source_Fichier)
    SELECT Temps_Key, p, c, Source_Fichier FROM #q WHERE Temps_Key IS NOT NULL AND p IS NOT NULL AND c IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Production ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Production AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Production', @id OUTPUT;
  BEGIN TRY
    SELECT s.Source, s.Source_Fichier, t.Temps_Key, so.Source_Key, p.Pole_Key, v = dbo.fn_Nombre(s.Volume_Produit_Mm3)
    INTO #p FROM SA_SONEDE.dbo.stg_Production_Source s
    CROSS APPLY (SELECT Typ = dbo.fn_Libelle(LEFT(s.Source, NULLIF(CHARINDEX(N'-', s.Source), 0) - 1)),
                        Site = dbo.fn_Libelle(SUBSTRING(s.Source, CHARINDEX(N'-', s.Source) + 1, 200))) x
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(s.Annee)), 1, 1)
    LEFT JOIN dbo.Dim_Source_Production so ON so.Code_Source =
         CASE WHEN x.Typ LIKE N'%trait%' THEN 'TRAITEE' WHEN x.Typ LIKE N'%souterr%' THEN 'SOUTERRAINE'
              WHEN x.Typ LIKE N'%dessal%' THEN 'DESSALEE' WHEN x.Typ LIKE N'%d_f_r%' THEN 'DEFERRISEE' END
    LEFT JOIN dbo.Dim_Pole_Production p ON p.Nom_Pole = x.Site COLLATE Latin1_General_100_CI_AI;
    SET @lues = @@ROWCOUNT;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Production', Source_Fichier, 'Source', Source,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' WHEN Source_Key IS NULL THEN N'Type de source inconnu (Dim_Source_Production)'
                WHEN Pole_Key IS NULL THEN N'Site inconnu (Dim_Pole_Production)' ELSE N'Volume non numérique' END
    FROM #p WHERE Temps_Key IS NULL OR Source_Key IS NULL OR Pole_Key IS NULL OR v IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Production;
    INSERT INTO dbo.Fait_Production (Temps_Key, Source_Key, Pole_Key, Volume_Produit_Mm3, Source_Fichier)
    SELECT Temps_Key, Source_Key, Pole_Key, v, Source_Fichier FROM #p
    WHERE Temps_Key IS NOT NULL AND Source_Key IS NOT NULL AND Pole_Key IS NOT NULL AND v IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Distribution (national mensuel + zones dépivotées) ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Distribution AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Distribution', @id OUTPUT;
  BEGIN TRY
    CREATE TABLE #d (Niveau VARCHAR(12), Zone NVARCHAR(60), Annee NVARCHAR(400), Mois TINYINT, Valeur NVARCHAR(400), Source_Fichier NVARCHAR(260),
                     Temps_Key INT NULL, Territoire_Key INT NULL, v DECIMAL(18,6) NULL);
    INSERT INTO #d (Niveau, Zone, Annee, Mois, Valeur, Source_Fichier)
    SELECT 'NATIONAL', NULL, Annee, dbo.fn_Mois(Mois), Volume_1000m3, Source_Fichier FROM SA_SONEDE.dbo.stg_Volume_Distribue_National;
    INSERT INTO #d (Niveau, Zone, Annee, Mois, Valeur, Source_Fichier)
    SELECT 'ZONE', dbo.fn_Libelle(g.Gouvernorat), g.Annee, u.m, u.val, g.Source_Fichier
    FROM SA_SONEDE.dbo.stg_Volume_Distribue_Gouvernorat g
    CROSS APPLY (VALUES (1,g.Janvier),(2,g.Fevrier),(3,g.Mars),(4,g.Avril),(5,g.Mai),(6,g.Juin),(7,g.Juillet),(8,g.Aout),
                        (9,g.Septembre),(10,g.Octobre),(11,g.Novembre),(12,g.Decembre)) u (m, val);   -- T11 : Unpivot
    SET @lues = (SELECT COUNT(*) FROM #d);
    UPDATE d SET Temps_Key = t.Temps_Key, v = dbo.fn_Nombre(d.Valeur)
    FROM #d d LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(d.Annee)), d.Mois, 1);
    UPDATE d SET Territoire_Key = te.Territoire_Key
    FROM #d d JOIN dbo.Ref_Gouvernorat_Alias a ON a.Alias_Nom = d.Zone COLLATE Latin1_General_100_CI_AI
              JOIN dbo.Dim_Territoire te ON te.Code_ISO = a.Code_ISO
    WHERE d.Niveau = 'ZONE';
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Distribution', Source_Fichier, CASE WHEN Niveau = 'ZONE' AND Territoire_Key IS NULL THEN 'Gouvernorat' ELSE 'Volume' END,
           CASE WHEN Niveau = 'ZONE' AND Territoire_Key IS NULL THEN Zone ELSE Valeur END,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' WHEN Niveau = 'ZONE' AND Territoire_Key IS NULL THEN N'Gouvernorat inconnu'
                ELSE N'Volume non numérique' END
    FROM #d WHERE Temps_Key IS NULL OR v IS NULL OR (Niveau = 'ZONE' AND Territoire_Key IS NULL);
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Distribution;
    INSERT INTO dbo.Fait_Distribution (Temps_Key, Territoire_Key, Zone_Distribution, Niveau_Geo, Volume_Distribue_1000m3, Source_Fichier)
    SELECT Temps_Key, Territoire_Key, Zone, Niveau, v, Source_Fichier FROM #d
    WHERE Temps_Key IS NOT NULL AND v IS NOT NULL AND NOT (Niveau = 'ZONE' AND Territoire_Key IS NULL);
    SET @ok = @@ROWCOUNT;
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Consommation (district x usage + facturée nationale par secteur) ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Consommation AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT, @vides INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Consommation', @id OUTPUT;
  BEGIN TRY
    CREATE TABLE #c (Type_Mesure VARCHAR(20), District NVARCHAR(60), Annee NVARCHAR(400), Code_Usage VARCHAR(25), Libelle NVARCHAR(60),
                     Valeur NVARCHAR(400), Source_Fichier NVARCHAR(260), Temps_Key INT NULL, Territoire_Key INT NULL, Usage_Key INT NULL, v DECIMAL(18,6) NULL);
    INSERT INTO #c (Type_Mesure, District, Annee, Code_Usage, Valeur, Source_Fichier)
    SELECT 'DISTRICT_USAGE', dbo.fn_Libelle(c.District), c.Annee, u.code, u.val, c.Source_Fichier
    FROM SA_SONEDE.dbo.stg_Conso_Usage c
    CROSS APPLY (VALUES ('DOMESTIQUE_BRANCHE',c.Domestique_Branche),('DOMESTIQUE_NON_BRANCHE',c.Domestique_Non_Branche),('COMMERCE',c.Commerce),
                        ('ADMINISTRATION',c.Administration),('MUNICIPAL',c.Municipal),('INDUSTRIE',c.Industrie),('TOURISME',c.Tourisme),('DIVERS',c.Divers)) u (code, val);
    INSERT INTO #c (Type_Mesure, District, Annee, Libelle, Valeur, Source_Fichier)
    SELECT 'FACTUREE_NATIONALE', NULL, Annee, REPLACE(dbo.fn_Libelle(Secteur), N'-', N' '), Volume_1000m3, Source_Fichier FROM SA_SONEDE.dbo.stg_Conso_Facturee;
    SET @lues = (SELECT COUNT(*) FROM #c);
    DELETE FROM #c WHERE dbo.fn_Libelle(Valeur) IS NULL;     -- T08 : cellule vide = pas de mesure
    SET @vides = @lues - (SELECT COUNT(*) FROM #c);
    UPDATE c SET Temps_Key = t.Temps_Key, v = dbo.fn_Nombre(c.Valeur),
                 Usage_Key = COALESCE(u1.Usage_Key, u2.Usage_Key)
    FROM #c c LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(c.Annee)), 1, 1)
              LEFT JOIN dbo.Dim_Usage u1 ON u1.Code_Usage = c.Code_Usage
              LEFT JOIN dbo.Dim_Usage u2 ON u2.Libelle_Usage COLLATE Latin1_General_100_CI_AI = c.Libelle COLLATE Latin1_General_100_CI_AI;
    UPDATE c SET Territoire_Key = te.Territoire_Key
    FROM #c c JOIN dbo.Ref_Gouvernorat_Alias a ON a.Alias_Nom = c.District COLLATE Latin1_General_100_CI_AI
              JOIN dbo.Dim_Territoire te ON te.Code_ISO = a.Code_ISO;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Consommation', Source_Fichier,
           CASE WHEN Temps_Key IS NULL THEN 'Annee' WHEN Usage_Key IS NULL THEN 'Usage' WHEN Type_Mesure = 'DISTRICT_USAGE' AND Territoire_Key IS NULL THEN 'District' ELSE Code_Usage END,
           CASE WHEN Temps_Key IS NULL THEN Annee WHEN Usage_Key IS NULL THEN Libelle WHEN Type_Mesure = 'DISTRICT_USAGE' AND Territoire_Key IS NULL THEN District ELSE Valeur END,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' WHEN Usage_Key IS NULL THEN N'Usage inconnu (Dim_Usage)'
                WHEN Type_Mesure = 'DISTRICT_USAGE' AND Territoire_Key IS NULL THEN N'District inconnu (Ref_Gouvernorat_Alias)' ELSE N'Valeur non numérique' END
    FROM #c WHERE Temps_Key IS NULL OR Usage_Key IS NULL OR v IS NULL OR (Type_Mesure = 'DISTRICT_USAGE' AND Territoire_Key IS NULL);
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Consommation;
    INSERT INTO dbo.Fait_Consommation (Temps_Key, Territoire_Key, Usage_Key, District, Type_Mesure, Volume_1000m3, Source_Fichier)
    SELECT Temps_Key, Territoire_Key, Usage_Key, District, Type_Mesure, v, Source_Fichier FROM #c
    WHERE Temps_Key IS NOT NULL AND Usage_Key IS NOT NULL AND v IS NOT NULL AND NOT (Type_Mesure = 'DISTRICT_USAGE' AND Territoire_Key IS NULL);
    SET @ok = @@ROWCOUNT;
    DECLARE @msg NVARCHAR(400) = CONCAT(@vides, N' cellules vides ignorées (T08)');
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko, @msg;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Abonnes (abonnés par district, abonnés trimestriels, branchements, ménages) ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Abonnes AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT, @tot INT, @vides INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Abonnes', @id OUTPUT;
  BEGIN TRY
    CREATE TABLE #a (Type_Mesure VARCHAR(25), District NVARCHAR(60), Dt DATE NULL, Code_Usage VARCHAR(25), Nb NVARCHAR(400), Br NVARCHAR(400),
                     M1 NVARCHAR(400), M2 NVARCHAR(400), Source_Fichier NVARCHAR(260), Temps_Key INT NULL, Territoire_Key INT NULL, Usage_Key INT NULL);
    -- 13 fichiers annuels par district (colonne Total écartée dès l'extraction : E36/E37)
    INSERT INTO #a (Type_Mesure, District, Dt, Code_Usage, Nb, Source_Fichier)
    SELECT 'ABONNES_DISTRICT_ANNUEL', dbo.fn_Libelle(s.District), DATEFROMPARTS(TRY_CONVERT(INT, s.Annee), 1, 1), u.code, u.val, s.Source_Fichier
    FROM SA_SONEDE.dbo.stg_Abonnes_Annuels s
    CROSS APPLY (VALUES ('DOMESTIQUE_BRANCHE',s.Domestique_Branche),('DOMESTIQUE_NON_BRANCHE',s.Domestique_Non_Branche),('COMMERCE',s.Commerce),
                        ('ADMINISTRATION',s.Administration),('MUNICIPAL',s.Municipal),('INDUSTRIE',s.Industrie),('TOURISME',s.Tourisme),('DIVERS',s.Divers)) u (code, val);
    -- T13 : « 2024- 2T » -> année 2024, trimestre 2 -> 1er jour du trimestre
    INSERT INTO #a (Type_Mesure, Dt, Code_Usage, Nb, Source_Fichier)
    SELECT 'ABONNES_NATIONAL_TRIM',
           DATEFROMPARTS(TRY_CONVERT(INT, LEFT(dbo.fn_Libelle(s.Annee_Trimestre), 4)),
                         3 * TRY_CONVERT(INT, SUBSTRING(REPLACE(s.Annee_Trimestre, N' ', N''), CHARINDEX(N'T', REPLACE(s.Annee_Trimestre, N' ', N'')) - 1, 1)) - 2, 1),
           u.code, u.val, s.Source_Fichier
    FROM SA_SONEDE.dbo.stg_Abonnes_Trimestre s
    CROSS APPLY (VALUES ('DOMESTIQUE_BRANCHE',s.Domestique_Branche),('DOMESTIQUE_NON_BRANCHE',s.Domestique_Non_Branche),('COMMERCE',s.Commerce),
                        ('ADMINISTRATION',s.Administration),('MUNICIPAL',s.Municipal),('INDUSTRIE',s.Industrie),('TOURISME',s.Tourisme),('DIVERS',s.Divers)) u (code, val);
    INSERT INTO #a (Type_Mesure, Dt, Br, Source_Fichier)
    SELECT 'BRANCHEMENTS_NATIONAL', DATEFROMPARTS(TRY_CONVERT(INT, Annee), 1, 1), Total, Source_Fichier FROM SA_SONEDE.dbo.stg_Branchements_Global;
    INSERT INTO #a (Type_Mesure, Dt, M1, M2, Source_Fichier)
    SELECT 'MENAGES_NATIONAL', DATEFROMPARTS(TRY_CONVERT(INT, Annee), 1, 1),
           CONVERT(NVARCHAR(40), dbo.fn_Nombre(Menages_Communal) + dbo.fn_Nombre(Menages_Non_Communal)),
           CONVERT(NVARCHAR(40), dbo.fn_Nombre(Menages_Communal_Branches) + dbo.fn_Nombre(Menages_Non_Communal_Branches)), Source_Fichier
    FROM SA_SONEDE.dbo.stg_Taux_Branchement_Global;
    SET @lues = (SELECT COUNT(*) FROM #a);
    DELETE FROM #a WHERE District COLLATE Latin1_General_100_CI_AI = N'TOTAL';   -- T02 : ligne TOTAL (E38)
    SET @tot = @lues - (SELECT COUNT(*) FROM #a);
    DELETE FROM #a WHERE COALESCE(dbo.fn_Libelle(Nb), dbo.fn_Libelle(Br), dbo.fn_Libelle(M1)) IS NULL;   -- T08
    SET @vides = @lues - @tot - (SELECT COUNT(*) FROM #a);
    UPDATE a SET Temps_Key = t.Temps_Key, Usage_Key = u.Usage_Key
    FROM #a a LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = a.Dt LEFT JOIN dbo.Dim_Usage u ON u.Code_Usage = a.Code_Usage;
    UPDATE a SET Territoire_Key = te.Territoire_Key
    FROM #a a JOIN dbo.Ref_Gouvernorat_Alias al ON al.Alias_Nom = a.District COLLATE Latin1_General_100_CI_AI
              JOIN dbo.Dim_Territoire te ON te.Code_ISO = al.Code_ISO;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Abonnes', Source_Fichier, CASE WHEN Temps_Key IS NULL THEN 'Periode' ELSE 'District' END,
           CASE WHEN Temps_Key IS NULL THEN CONVERT(NVARCHAR(30), Dt) ELSE District END,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' ELSE N'District inconnu (Ref_Gouvernorat_Alias)' END
    FROM #a WHERE Temps_Key IS NULL OR (Type_Mesure = 'ABONNES_DISTRICT_ANNUEL' AND Territoire_Key IS NULL);
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Abonnes;
    INSERT INTO dbo.Fait_Abonnes (Temps_Key, Territoire_Key, Usage_Key, District, Type_Mesure, Nb_Abonnes, Nb_Branchements, Menages_1000, Menages_Branches_1000, Source_Fichier)
    SELECT Temps_Key, Territoire_Key, Usage_Key, District, Type_Mesure, TRY_CONVERT(INT, dbo.fn_Nombre(Nb)), TRY_CONVERT(INT, dbo.fn_Nombre(Br)),
           dbo.fn_Nombre(M1), dbo.fn_Nombre(M2), Source_Fichier
    FROM #a WHERE Temps_Key IS NOT NULL AND NOT (Type_Mesure = 'ABONNES_DISTRICT_ANNUEL' AND Territoire_Key IS NULL);
    SET @ok = @@ROWCOUNT;
    DECLARE @msg NVARCHAR(400) = CONCAT(@tot, N' valeurs de lignes TOTAL écartées (T02), ', @vides, N' cellules vides (T08)');
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko, @msg;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Desserte (gouvernorats 2010-2023 + national 2000-2023) ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Desserte AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Desserte', @id OUTPUT;
  BEGIN TRY
    SET @lues = (SELECT COUNT(*) FROM SA_SONEDE.dbo.stg_Desserte_Gouvernorat) + (SELECT COUNT(*) FROM SA_SONEDE.dbo.stg_Desserte_Globale);
    -- remise au format une ligne par année et gouvernorat (5 types de population en colonnes)
    SELECT Annee = TRY_CONVERT(INT, dbo.fn_Nombre(Annee)), Gouv = dbo.fn_Libelle(Gouvernorat), Source_Fichier = MAX(Source_Fichier),
           pc  = MAX(CASE WHEN REPLACE(Type_Population, N' ', N'') LIKE N'Effectif-population-Communal' THEN dbo.fn_Nombre(Valeur_1000_hab) END),
           pnc = MAX(CASE WHEN REPLACE(Type_Population, N' ', N'') LIKE N'Effectif-population-non-Communal' THEN dbo.fn_Nombre(Valeur_1000_hab) END),
           dc  = MAX(CASE WHEN REPLACE(Type_Population, N' ', N'') LIKE N'Population-Communal-desservie%' THEN dbo.fn_Nombre(Valeur_1000_hab) END),
           dnc = MAX(CASE WHEN REPLACE(Type_Population, N' ', N'') LIKE N'Population-non-Communal-desservie-par-sonede' THEN dbo.fn_Nombre(Valeur_1000_hab) END),
           dgr = MAX(CASE WHEN REPLACE(Type_Population, N' ', N'') LIKE N'%genie%' THEN dbo.fn_Nombre(Valeur_1000_hab) END)
    INTO #g FROM SA_SONEDE.dbo.stg_Desserte_Gouvernorat GROUP BY TRY_CONVERT(INT, dbo.fn_Nombre(Annee)), dbo.fn_Libelle(Gouvernorat);
    SELECT g.*, t.Temps_Key, te.Territoire_Key INTO #g2 FROM #g g
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(g.Annee, 1, 1)
    LEFT JOIN dbo.Ref_Gouvernorat_Alias a ON a.Alias_Nom = g.Gouv COLLATE Latin1_General_100_CI_AI
    LEFT JOIN dbo.Dim_Territoire te ON te.Code_ISO = a.Code_ISO;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Desserte', Source_Fichier, CASE WHEN Temps_Key IS NULL THEN 'Annee' ELSE 'Gouvernorat' END,
           CASE WHEN Temps_Key IS NULL THEN CONVERT(NVARCHAR(10), Annee) ELSE Gouv END,
           CASE WHEN Temps_Key IS NULL THEN N'Date absente de Dim_Temps' ELSE N'Gouvernorat inconnu' END
    FROM #g2 WHERE Temps_Key IS NULL OR Territoire_Key IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Desserte;
    INSERT INTO dbo.Fait_Desserte (Temps_Key, Territoire_Key, Niveau_Geo, Pop_Communal_1000, Pop_Non_Communal_1000,
                                   Desservie_Communal_SONEDE_1000, Desservie_NonCom_SONEDE_1000, Desservie_NonCom_GR_1000, Source_Fichier)
    SELECT Temps_Key, Territoire_Key, 'GOUVERNORAT', pc, pnc, dc, dnc, dgr, Source_Fichier FROM #g2 WHERE Temps_Key IS NOT NULL AND Territoire_Key IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    INSERT INTO dbo.Fait_Desserte (Temps_Key, Territoire_Key, Niveau_Geo, Pop_Communal_1000, Pop_Non_Communal_1000,
                                   Desservie_Communal_SONEDE_1000, Desservie_NonCom_SONEDE_1000, Desservie_NonCom_GR_1000, Source_Fichier)
    SELECT t.Temps_Key, NULL, 'NATIONAL', dbo.fn_Nombre(s.Pop_Communal), dbo.fn_Nombre(s.Pop_Non_Communal), dbo.fn_Nombre(s.Desservie_Communal_SONEDE),
           dbo.fn_Nombre(s.Desservie_Non_Communal_SONEDE), dbo.fn_Nombre(s.Desservie_Non_Communal_GR), s.Source_Fichier
    FROM SA_SONEDE.dbo.stg_Desserte_Globale s JOIN dbo.Dim_Temps t ON t.Date_Complete = DATEFROMPARTS(TRY_CONVERT(INT, dbo.fn_Nombre(s.Annee)), 1, 1);
    SET @ok += @@ROWCOUNT;
    DECLARE @msg NVARCHAR(400) = N'Lignes lues = valeurs du Staging ; une ligne de fait regroupe 5 types de population';
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko, @msg;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
/* ===================== Fait_Barrages ===================== */
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Fait_Barrages AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @lues INT, @ok INT, @ko INT, @st INT;
  EXEC dbo.usp_Log_Debut 'PKG_Faits', 'Fait_Barrages', @id OUTPUT;
  BEGIN TRY
    -- T05 : la date n'existe que dans Source.Name (BARRAGES-j-m-aaaa.pdf) ; T16 : stock daté au 1er du mois
    SELECT s.Source_Name, s.Source_Fichier, Nom = UPPER(dbo.fn_Libelle(s.Nom_Barrage)),
           Dt = TRY_CONVERT(DATE, CONCAT(PARSENAME(x.p, 1), '-', RIGHT('0' + PARSENAME(x.p, 2), 2), '-', RIGHT('0' + PARSENAME(x.p, 3), 2))),
           stock = dbo.fn_Nombre(s.Stock), prec = dbo.fn_Nombre(s.Stock_Annee_Prec), taux = dbo.fn_Nombre(s.Taux_Remplissage),
           am = dbo.fn_Nombre(s.Apports_Mois), ac = dbo.fn_Nombre(s.Apports_Cumules)
    INTO #b FROM SA_SONEDE.dbo.stg_Barrages s
    CROSS APPLY (SELECT p = REPLACE(REPLACE(REPLACE(s.Source_Name, N'BARRAGES-', N''), N'.pdf', N''), N'-', N'.')) x;
    SET @lues = @@ROWCOUNT;
    DELETE FROM #b WHERE Nom LIKE N'S%/%T%';     -- T02 : sous-totaux S/T Nord, CENTRE, CAP-BON
    SET @st = @@ROWCOUNT;
    SELECT b.*, t.Temps_Key, d.Barrage_Key, d.Territoire_Key INTO #b2 FROM #b b
    LEFT JOIN dbo.Dim_Temps t ON t.Date_Complete = b.Dt
    LEFT JOIN dbo.Dim_Barrage d ON d.Code_Barrage = b.Nom COLLATE Latin1_General_100_CI_AI;
    INSERT INTO dbo.Erreurs_ETL (Execution_ID, Table_Cible, Source_Fichier, Colonne, Valeur_Rejetee, Motif)
    SELECT @id, 'Fait_Barrages', Source_Fichier, CASE WHEN Temps_Key IS NULL THEN 'Source.Name' ELSE 'Column1' END,
           CASE WHEN Temps_Key IS NULL THEN Source_Name ELSE Nom END,
           CASE WHEN Temps_Key IS NULL THEN N'Date illisible dans Source.Name' ELSE N'Barrage inconnu (Dim_Barrage)' END
    FROM #b2 WHERE Temps_Key IS NULL OR Barrage_Key IS NULL;
    SET @ko = @@ROWCOUNT;
    DELETE FROM dbo.Fait_Barrages;
    INSERT INTO dbo.Fait_Barrages (Temps_Key, Barrage_Key, Territoire_Key, Stock_Mm3, Stock_Annee_Prec_Mm3, Taux_Remplissage_Pct, Apports_Mois_Mm3, Apports_Cumules_Mm3, Source_Fichier)
    SELECT Temps_Key, Barrage_Key, Territoire_Key, stock, prec, taux, am, ac, Source_Fichier FROM #b2 WHERE Temps_Key IS NOT NULL AND Barrage_Key IS NOT NULL;
    SET @ok = @@ROWCOUNT;
    DECLARE @msg NVARCHAR(400) = CONCAT(@st, N' lignes de sous-total écartées (T02)');
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @lues, @ok, @ko, @msg;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
