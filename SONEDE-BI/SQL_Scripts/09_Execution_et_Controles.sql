-- Projet SONEDE BI (DS1) : système décisionnel SONEDE
-- Exécution de la chaîne complète puis contrôle du journal.
USE SONEDE_DW;
GO
EXEC dbo.usp_Master_ETL;
GO
SELECT Execution_ID, Nom_Package, Etape, Statut, Lignes_Lues, Lignes_Chargees, Lignes_Erreur, Message,
       DATEDIFF(MILLISECOND, Date_Debut, Date_Fin) AS Duree_ms
FROM dbo.Log_ETL_Execution
WHERE Execution_ID >= (SELECT MAX(Execution_ID) FROM dbo.Log_ETL_Execution WHERE Nom_Package = 'Master_Package')
ORDER BY Execution_ID;
SELECT Table_Cible, Motif, COUNT(*) AS Nb_Lignes, MIN(Valeur_Rejetee) AS Exemple
FROM dbo.Erreurs_ETL
WHERE Execution_ID >= (SELECT MAX(Execution_ID) FROM dbo.Log_ETL_Execution WHERE Nom_Package = 'Master_Package')
GROUP BY Table_Cible, Motif ORDER BY Table_Cible;
GO
