-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Procédure maîtresse : même séquence que le Master Package SSIS
-- (journal -> vidage du Staging -> extraction -> dimensions -> faits -> clôture du journal).
USE SONEDE_DW;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Vider_Staging AS
BEGIN
  SET NOCOUNT ON;
  DECLARE @sql NVARCHAR(MAX) = N'';
  SELECT @sql += N'TRUNCATE TABLE SA_SONEDE.dbo.' + QUOTENAME(name) + N';' FROM SA_SONEDE.sys.tables WHERE name LIKE N'stg[_]%';
  EXEC sys.sp_executesql @sql;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Extraire_Staging AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT, @n INT;
  EXEC dbo.usp_Log_Debut 'PKG_Chargement_Staging', 'Extraction des 19 sources vers SA_SONEDE', @id OUTPUT;
  BEGIN TRY
    DECLARE @p SYSNAME, @sql NVARCHAR(400);
    DECLARE c CURSOR LOCAL FAST_FORWARD FOR
      SELECT name FROM SA_SONEDE.sys.procedures WHERE name LIKE N'usp[_]Extraire[_]%' ORDER BY name;
    OPEN c; FETCH NEXT FROM c INTO @p;
    WHILE @@FETCH_STATUS = 0
    BEGIN
      SET @sql = N'EXEC SA_SONEDE.dbo.' + QUOTENAME(@p) + N';';
      EXEC sys.sp_executesql @sql;
      FETCH NEXT FROM c INTO @p;
    END;
    CLOSE c; DEALLOCATE c;
    SELECT @n = SUM(p.rows) FROM SA_SONEDE.sys.tables t JOIN SA_SONEDE.sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0,1)
    WHERE t.name LIKE N'stg[_]%';
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', @n, @n, 0;
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Dimensions AS
BEGIN
  SET NOCOUNT ON;
  EXEC dbo.usp_Charger_Dim_Temps;
  EXEC dbo.usp_Charger_Referentiel_Territoire;
  EXEC dbo.usp_Charger_Dim_Usage_Source;
  EXEC dbo.usp_Charger_Dim_Pole_Production;
  EXEC dbo.usp_Charger_Dim_Barrage;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Charger_Faits AS
BEGIN
  SET NOCOUNT ON;
  EXEC dbo.usp_Charger_Fait_Barrages;
  EXEC dbo.usp_Charger_Fait_Production;
  EXEC dbo.usp_Charger_Fait_Distribution;
  EXEC dbo.usp_Charger_Fait_Consommation;
  EXEC dbo.usp_Charger_Fait_Abonnes;
  EXEC dbo.usp_Charger_Fait_Desserte;
  EXEC dbo.usp_Charger_Fait_Casses;
  EXEC dbo.usp_Charger_Fait_Fuites;
  EXEC dbo.usp_Charger_Fait_Qualite;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Master_ETL AS
BEGIN
  SET NOCOUNT ON; DECLARE @id INT;
  EXEC dbo.usp_Log_Debut 'Master_Package', 'Chaîne complète', @id OUTPUT;
  BEGIN TRY
    EXEC dbo.usp_Vider_Staging;
    EXEC dbo.usp_Extraire_Staging;
    EXEC dbo.usp_Charger_Dimensions;
    EXEC dbo.usp_Charger_Faits;
    DECLARE @e INT = (SELECT COUNT(*) FROM dbo.Erreurs_ETL e JOIN dbo.Log_ETL_Execution l ON l.Execution_ID = e.Execution_ID WHERE l.Execution_ID > @id);
    EXEC dbo.usp_Log_Fin @id, 'SUCCES', NULL, NULL, @e, N'Staging, dimensions et faits chargés';
  END TRY
  BEGIN CATCH DECLARE @m NVARCHAR(4000) = ERROR_MESSAGE(); EXEC dbo.usp_Log_Fin @id, 'ECHEC', NULL, NULL, NULL, @m; THROW; END CATCH
END;
GO
