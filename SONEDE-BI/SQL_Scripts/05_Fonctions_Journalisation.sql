-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Fonctions de nettoyage (règles T03, T04, T08) et procédures de journalisation ETL.
USE SONEDE_DW;
GO
-- T04 + T08 : texte -> nombre (virgule décimale, espaces, %, marqueurs de vide)
CREATE OR ALTER FUNCTION dbo.fn_Nombre (@v NVARCHAR(400))
RETURNS DECIMAL(18,6)
AS
BEGIN
    DECLARE @t NVARCHAR(400) = LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(@v, NCHAR(160), N''), N' ', N''), N'%', N'')));
    IF @t IS NULL OR @t IN (N'', N'-') RETURN NULL;
    RETURN TRY_CONVERT(DECIMAL(18,6), TRY_CONVERT(FLOAT, REPLACE(@t, N',', N'.')));
END;
GO
-- T03 : nettoyage d'un libellé (espaces, marques Unicode de direction)
CREATE OR ALTER FUNCTION dbo.fn_Libelle (@v NVARCHAR(400))
RETURNS NVARCHAR(400)
AS
BEGIN
    RETURN NULLIF(LTRIM(RTRIM(REPLACE(REPLACE(REPLACE(REPLACE(@v, NCHAR(8235), N''), NCHAR(8236), N''), NCHAR(8207), N''), NCHAR(160), N' '))), N'');
END;
GO
-- T05 / T13 : numéro de mois à partir du nom français
CREATE OR ALTER FUNCTION dbo.fn_Mois (@m NVARCHAR(40))
RETURNS TINYINT
AS
BEGIN
    DECLARE @x NVARCHAR(40) = LOWER(LTRIM(RTRIM(@m))) COLLATE Latin1_General_100_CI_AI;
    RETURN CASE @x WHEN N'janvier' THEN 1 WHEN N'fevrier' THEN 2 WHEN N'mars' THEN 3 WHEN N'avril' THEN 4
                   WHEN N'mai' THEN 5 WHEN N'juin' THEN 6 WHEN N'juillet' THEN 7 WHEN N'aout' THEN 8
                   WHEN N'septembre' THEN 9 WHEN N'octobre' THEN 10 WHEN N'novembre' THEN 11 WHEN N'decembre' THEN 12 END;
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Log_Debut
    @Nom_Package VARCHAR(100), @Etape VARCHAR(100), @Execution_ID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO dbo.Log_ETL_Execution (Nom_Package, Etape) VALUES (@Nom_Package, @Etape);
    SET @Execution_ID = SCOPE_IDENTITY();
END;
GO
CREATE OR ALTER PROCEDURE dbo.usp_Log_Fin
    @Execution_ID INT, @Statut VARCHAR(10), @Lues INT = NULL, @Chargees INT = NULL, @Erreurs INT = NULL, @Message NVARCHAR(4000) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE dbo.Log_ETL_Execution
       SET Date_Fin = SYSDATETIME(), Statut = @Statut, Lignes_Lues = @Lues,
           Lignes_Chargees = @Chargees, Lignes_Erreur = @Erreurs, Message = @Message
     WHERE Execution_ID = @Execution_ID;
END;
GO
