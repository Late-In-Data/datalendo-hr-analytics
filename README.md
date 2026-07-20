# HR Analytics — DataLendo

SQL and Python analysis of workforce, turnover and performance data for a 1,500-employee organization, answering 15 business questions raised by an HR department and delivering a full reporting package (data model, queries, EDA notebook, dashboards, executive report).

*(Version française plus bas — [French version below](#analyse-rh--datalendo))*

---

## Overview

DataLendo is a mid-size company (fictional, synthetic dataset) whose HR department needed answers to 15 concrete business questions: current headcount, turnover by department, compensation benchmarks, tenure, performance trends, hiring volumes, retention by cohort, and employee segmentation. This project delivers:

- A relational data model built from 4 raw CSV sources, loaded into SQLite.
- 15 documented, production-style SQL queries answering each business question.
- A Python/pandas notebook that independently reproduces the core findings, adds a statistical significance test, and a simple attrition-profiling model (scikit-learn).
- Chart generation script (matplotlib) producing the visuals used in the reporting deliverables.
- A written insights report with recommendations, and executive-ready Word/PowerPoint deliverables.

## Repository structure

```
├── data/                     Raw source tables + enriched employee dataset
│   ├── employes.csv          1,500 employees: role, department, hire/departure dates, salary
│   ├── departements.csv      10 departments: manager, budget
│   ├── performances.csv      18,000 quarterly performance reviews (2022-01 to 2024-10)
│   ├── turnover.csv          200 departures: type (voluntary/involuntary), tenure at exit
│   └── employes_enrichi.csv  Employee table enriched with tenure, cohort, avg score, status
├── db/hr_analytics.db        SQLite database built from the 4 raw tables
├── sql/business_questions.sql   15 commented SQL queries, one per business question
├── results/                  Query outputs (Q1.csv – Q15.csv), raw export
├── notebooks/eda_hr_analytics.ipynb   Python/pandas EDA, ANOVA test, attrition profiling model
├── scripts/generate_charts.py   Chart generation (matplotlib) from query results
├── charts/                   PNG charts used in the reporting deliverables
├── reports/                  Executive deliverables (Word insights report, PowerPoint deck)
├── INSIGHTS.md                Full written synthesis of findings and HR recommendations
└── requirements.txt
```

## Business questions answered

Active headcount and recent departures · turnover rate by department · average salary by department · employees with 5+ years of tenure · department ranking by performance · top/bottom performers · retention rate by hire cohort · recruiting volume by department · voluntary vs. involuntary departures · tenure distribution by role · missing performance reviews · performance segmentation (tertiles) · full department × cohort KPI matrix.

The exact wording of each question and its SQL answer are in [`sql/business_questions.sql`](sql/business_questions.sql).

## Methodology & key assumptions

- **Reference date:** 2026-07-20, used for all tenure and rolling-window calculations (documented in the SQL file header).
- **Turnover rate** = departures / total historical headcount of a department (active + departed), not just current headcount — avoids underestimating churn in departments that turned over heavily.
- **Performance segmentation:** scores are tightly clustered (mean 74.5, std 4.2 on a 0–100 scale); absolute thresholds would classify 84% of employees as "high performers", which isn't actionable. The project uses **tertiles** instead, giving three equally-sized, directly actionable groups.
- **Average salary** is computed on currently active employees only, to reflect current payroll rather than a mix including exit salaries.

Full methodology, data-quality notes, and all 15 detailed answers are documented in [`INSIGHTS.md`](INSIGHTS.md).

## Key findings

- **1,300 active employees** out of 1,500 historical hires (200 departures, 13.3% cumulative attrition since 2019); 24 departures in the last 12 months, below the ~40/year historical average — no volume alarm.
- **Turnover ranges from 10.1% (Sales) to 17.7% (Executive Management)** — nearly 2x gap, worth investigating at the management level specifically.
- **Performance is remarkably homogeneous across departments** (74.9 to 73.8, a 1.1-point spread) — confirmed not statistically significant by a one-way ANOVA in the notebook.
- **Retention is stable across hire cohorts** (85–89%), with no degradation in recent years.
- **Departures split almost exactly 50/50 voluntary vs. involuntary** — a "normal" turnover profile, neither a talent-flight signal nor a restructuring wave.
- A simple attrition-profiling model (Random Forest, see notebook §7) finds no single dominant driver (salary, tenure, performance) behind departures, consistent with the descriptive findings above.

Full recommendations for HR are in [`INSIGHTS.md`](INSIGHTS.md#recommandations-rh).

## Tech stack

SQL (SQLite) · Python (pandas, matplotlib, seaborn, scikit-learn, scipy) · Jupyter.

## Reproducing the analysis

```bash
pip install -r requirements.txt

# Rebuild the SQLite database from the raw CSVs
python -c "
import sqlite3, pandas as pd
conn = sqlite3.connect('db/hr_analytics.db')
for t in ['employes', 'departements', 'performances', 'turnover']:
    pd.read_csv(f'data/{t}.csv').to_sql(t, conn, if_exists='replace', index=False)
"

# Run the 15 SQL queries
sqlite3 db/hr_analytics.db < sql/business_questions.sql

# Regenerate charts
cd scripts && python generate_charts.py

# Run the Python/pandas EDA notebook
jupyter notebook notebooks/eda_hr_analytics.ipynb
```

---

# Analyse RH — DataLendo

Analyse SQL et Python des effectifs, du turnover et de la performance d'une organisation de 1 500 employés, répondant à 15 questions business posées par un service RH, avec un livrable complet (modèle de données, requêtes, notebook d'exploration, visualisations, rapport de synthèse).

## Aperçu

DataLendo est une entreprise fictive (jeu de données synthétique) dont le service RH avait besoin de réponses à 15 questions business concrètes : effectifs actuels, turnover par département, salaires, ancienneté, performance, volume de recrutement, rétention par cohorte, segmentation des employés. Ce projet livre :

- Un modèle de données relationnel construit à partir de 4 sources CSV brutes, chargé dans SQLite.
- 15 requêtes SQL documentées répondant chacune à une question business.
- Un notebook Python/pandas qui reproduit les résultats clés de façon indépendante, ajoute un test de significativité statistique et un modèle simple de profilage du turnover (scikit-learn).
- Un script de génération de graphiques (matplotlib) pour les visuels utilisés dans les livrables.
- Un rapport de synthèse avec recommandations, et des livrables Word/PowerPoint prêts pour la direction.

## Structure du dépôt

Voir la structure détaillée dans la section anglaise ci-dessus — l'organisation des dossiers (`data/`, `sql/`, `results/`, `notebooks/`, `scripts/`, `charts/`, `reports/`) est identique.

## Questions business traitées

Effectifs actifs et départs récents · taux de turnover par département · salaire moyen par département · employés de plus de 5 ans d'ancienneté · classement des départements par performance · meilleurs/moins bons employés · rétention par cohorte d'embauche · volume de recrutement par département · départs volontaires vs. involontaires · ancienneté par poste · évaluations manquantes · segmentation de performance (tertiles) · matrice complète de KPIs département × cohorte.

Le détail de chaque question et sa réponse SQL sont dans [`sql/business_questions.sql`](sql/business_questions.sql).

## Méthodologie et hypothèses clés

- **Date de référence :** 2026-07-20, utilisée pour tous les calculs d'ancienneté et de fenêtres glissantes (documentée en en-tête du fichier SQL).
- **Taux de turnover** = départs / effectif historique total du département (actifs + partis), pas seulement l'effectif actuel — évite de sous-estimer le taux des départements ayant beaucoup renouvelé leur personnel.
- **Segmentation de performance :** les scores sont très resserrés (moyenne 74,5, écart-type 4,2 sur une échelle 0-100) ; des seuils absolus classeraient 84 % des employés en "élevé", ce qui n'est pas actionnable. Le projet utilise des **tertiles**, garantissant trois groupes de taille égale et directement exploitables.
- **Salaire moyen** calculé uniquement sur les employés actuellement actifs, pour refléter la masse salariale en cours plutôt qu'un historique mêlant salaires de sortie.

La méthodologie complète, les notes sur la qualité des données et le détail des 15 réponses sont dans [`INSIGHTS.md`](INSIGHTS.md).

## Principaux résultats

- **1 300 employés actifs** sur 1 500 embauches historiques (200 départs, taux de départ cumulé de 13,3 % depuis 2019) ; 24 départs sur les 12 derniers mois, en dessous de la moyenne historique d'environ 40/an — pas de signal d'alerte sur le volume.
- **Le turnover va de 10,1 % (Ventes) à 17,7 % (Direction Générale)** — un écart de près de 2x, à investiguer en priorité au niveau des postes de direction.
- **La performance est remarquablement homogène entre départements** (74,9 à 73,8, écart de 1,1 point) — confirmé non significatif statistiquement par un test ANOVA dans le notebook.
- **La rétention est stable dans le temps** entre cohortes d'embauche (85–89 %), sans dégradation récente.
- **Les départs se répartissent presque exactement 50/50** entre volontaires et involontaires — un profil de turnover "normal", ni fuite de talents ni vague de restructuration.
- Un modèle simple de profilage du turnover (Random Forest, voir notebook §7) ne trouve aucun facteur dominant (salaire, ancienneté, performance) derrière les départs, cohérent avec les constats descriptifs ci-dessus.

Les recommandations RH complètes sont dans [`INSIGHTS.md`](INSIGHTS.md#recommandations-rh).

## Stack technique

SQL (SQLite) · Python (pandas, matplotlib, seaborn, scikit-learn, scipy) · Jupyter.

## Reproduire l'analyse

Voir la section anglaise ci-dessus — les commandes sont identiques.
