# SONEDE BI – Système décisionnel pour le pilotage de la performance

## Le projet

Projet de Business Intelligence réalisé sur les données de la **SONEDE**
(Société Nationale d'Exploitation et de Distribution des Eaux, Tunisie).

La SONEDE fournit l'eau potable à toute la Tunisie, mais ses données sont dispersées
dans de nombreux fichiers Excel. Ce projet centralise ces données dans un entrepôt de
données et propose un tableau de bord interactif pour aider la direction à piloter la
performance : ressources en eau (barrages, nappes, dessalement), production,
consommation, facturation, fuites et casses du réseau, qualité de l'eau.

**Chaîne décisionnelle :**
Sources Excel → SSIS (ETL) → Entrepôt SQL Server (SONEDE_DW) → SSAS Tabulaire (DAX) → Power BI

## Les livrables

| Livrable | Contenu |
|----------|---------|
| `Rapport_Final_SONEDE_BI.pdf` | Rapport technique : contexte, sources, KPI, ETL, modélisation, SSAS, Power BI |
| `SQL_Scripts/` | Scripts de création du staging, de l'entrepôt de données et des index |
| `SSIS_ETL-...zip` | Projet SSIS : packages de chargement des données |
| `SSAS_Tabulaire-...zip` | Modèle tabulaire et mesures DAX |
| `PowerBI_Reports/` | Tableau de bord Power BI (`SONEDE_BI.pbix`, 5 pages) |

## L'équipe

Projet réalisé en groupe de 10. Chaque membre a participé à toutes les
phases du projet : analyse métier, ETL, entrepôt de données, modèle analytique et
tableau de bord.


## Outils

SQL Server · SSIS · SSAS Tabulaire · DAX · Power BI Desktop · Excel
