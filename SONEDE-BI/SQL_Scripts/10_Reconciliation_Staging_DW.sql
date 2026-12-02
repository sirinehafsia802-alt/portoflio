-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Réconciliation Staging / DW : nombres de lignes (COUNT) et sommes des volumes (SUM).
USE SONEDE_DW;
GO
-- 1) Lignes lues, chargées, rejetées pour chaque fait (dernière exécution)
WITH d AS (SELECT Etape, Lignes_Lues, Lignes_Chargees, Lignes_Erreur, Message,
                  ROW_NUMBER() OVER (PARTITION BY Etape ORDER BY Execution_ID DESC) AS rn
           FROM dbo.Log_ETL_Execution WHERE Nom_Package = 'PKG_Faits')
SELECT Etape AS Fait, Lignes_Lues, Lignes_Chargees, Lignes_Erreur, Message FROM d WHERE rn = 1 ORDER BY Etape;

-- 2) Volume distribué national 2024 (1000 m3) : Staging vs DW
SELECT 'Volume distribué 2024' AS Controle,
       (SELECT SUM(dbo.fn_Nombre(Volume_1000m3)) FROM SA_SONEDE.dbo.stg_Volume_Distribue_National WHERE Annee = N'2024') AS Staging,
       (SELECT SUM(f.Volume_Distribue_1000m3) FROM dbo.Fait_Distribution f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
        WHERE f.Niveau_Geo = 'NATIONAL' AND t.Annee = 2024) AS DW
UNION ALL
SELECT 'Consommation facturée 2024',
       (SELECT SUM(dbo.fn_Nombre(Volume_1000m3)) FROM SA_SONEDE.dbo.stg_Conso_Facturee WHERE Annee = N'2024'),
       (SELECT SUM(f.Volume_1000m3) FROM dbo.Fait_Consommation f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
        WHERE f.Type_Mesure = 'FACTUREE_NATIONALE' AND t.Annee = 2024)
UNION ALL
SELECT 'Production 2024 (Mm3)',
       (SELECT SUM(dbo.fn_Nombre(Volume_Produit_Mm3)) FROM SA_SONEDE.dbo.stg_Production_Source WHERE Annee = N'2024'),
       (SELECT SUM(f.Volume_Produit_Mm3) FROM dbo.Fait_Production f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Annee = 2024)
UNION ALL
SELECT 'Casses réparées 2020',
       (SELECT dbo.fn_Nombre(Adduction_Casses_Spontanees) + dbo.fn_Nombre(Adduction_Casses_Provoquees) + dbo.fn_Nombre(Distribution_Casses_Spontanees)
               + dbo.fn_Nombre(Distribution_Casses_Provoquees) FROM SA_SONEDE.dbo.stg_Casses WHERE Annee = N'2020'),
       (SELECT f.Total_Casses FROM dbo.Fait_Casses f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Annee = 2020)
UNION ALL
SELECT 'Fuites réparées 2020',
       (SELECT dbo.fn_Nombre(Adduction) + dbo.fn_Nombre(Distribution) + dbo.fn_Nombre(Branchement) FROM SA_SONEDE.dbo.stg_Fuites WHERE Annee = N'2020'),
       (SELECT f.Total_Fuites FROM dbo.Fait_Fuites f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Annee = 2020)
UNION ALL
SELECT 'Stock total des barrages au 01/01/2025 (Mm3)',
       (SELECT dbo.fn_Nombre(Stock) FROM SA_SONEDE.dbo.stg_Barrages WHERE Nom_Barrage = N'TOTAL' AND Source_Name = N'BARRAGES-1-1-2025.pdf'),
       (SELECT f.Stock_Mm3 FROM dbo.Fait_Barrages f JOIN dbo.Dim_Barrage b ON b.Barrage_Key = f.Barrage_Key JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
        WHERE b.Est_Total = 1 AND t.Date_Complete = '2025-01-01');

-- 3) Mix de production 2024 par type de source
SELECT s.Libelle_Source, CAST(SUM(f.Volume_Produit_Mm3) AS DECIMAL(10,3)) AS Volume_Mm3,
       CAST(100.0 * SUM(f.Volume_Produit_Mm3) / SUM(SUM(f.Volume_Produit_Mm3)) OVER () AS DECIMAL(5,1)) AS Part_Pct
FROM dbo.Fait_Production f JOIN dbo.Dim_Source_Production s ON s.Source_Key = f.Source_Key
JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key WHERE t.Annee = 2024 GROUP BY s.Libelle_Source ORDER BY Volume_Mm3 DESC;

-- 4) Rendement 2024 (K05) recalculé dans le DW
SELECT CAST(100.0 * (SELECT SUM(f.Volume_1000m3) FROM dbo.Fait_Consommation f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
                     WHERE f.Type_Mesure = 'FACTUREE_NATIONALE' AND t.Annee = 2024)
            / (SELECT SUM(f.Volume_Distribue_1000m3) FROM dbo.Fait_Distribution f JOIN dbo.Dim_Temps t ON t.Temps_Key = f.Temps_Key
               WHERE f.Niveau_Geo = 'NATIONAL' AND t.Annee = 2024) AS DECIMAL(5,1)) AS Rendement_2024_Pct;
GO
