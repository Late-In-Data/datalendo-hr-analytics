-- ============================================================================
-- Projet RH Analytics - DataLendo
-- Scripts SQL complets - Reponses aux 15 questions business du service RH
-- SGBD cible : SQLite (portable vers PostgreSQL/MySQL avec adaptations mineures
-- sur les fonctions de dates : strftime -> EXTRACT/DATE_TRUNC selon le moteur)
--
-- Hypothese globale : date de reference "aujourd'hui" = 2026-07-20
-- (date d'analyse). Les calculs d'anciennete, de "12 derniers mois", etc.
-- utilisent cette date pivot, sauf mention contraire dans le commentaire
-- de la requete.
-- ============================================================================


-- ----------------------------------------------------------------------------
-- Q1. Combien d'employes sont actuellement actifs ?
-- Actif = pas de date_depart renseignee
-- ----------------------------------------------------------------------------
SELECT COUNT(*) AS nb_employes_actifs
FROM employes
WHERE date_depart IS NULL;


-- ----------------------------------------------------------------------------
-- Q2. Combien de departs avons-nous eu sur les 12 derniers mois ?
-- Fenetre glissante : [aujourd'hui - 12 mois ; aujourd'hui]
-- ----------------------------------------------------------------------------
SELECT COUNT(*) AS nb_departs_12_derniers_mois
FROM turnover
WHERE date_depart BETWEEN date('2026-07-20', '-12 months') AND date('2026-07-20');


-- ----------------------------------------------------------------------------
-- Q3. Quels departements ont le turnover le plus eleve ?
-- Taux de turnover = nb departs / nb employes ayant appartenu au departement
-- (actifs + partis), exprime en %
-- ----------------------------------------------------------------------------
SELECT
    d.nom_departement,
    COUNT(DISTINCT e.id_employe)                                   AS effectif_total_historique,
    COUNT(DISTINCT t.id_employe)                                   AS nb_departs,
    ROUND(100.0 * COUNT(DISTINCT t.id_employe) / COUNT(DISTINCT e.id_employe), 1) AS taux_turnover_pct
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
LEFT JOIN turnover t ON t.id_employe = e.id_employe
GROUP BY d.nom_departement
ORDER BY taux_turnover_pct DESC;


-- ----------------------------------------------------------------------------
-- Q4. Quel est le salaire moyen par departement ?
-- Perimetre : employes actuellement actifs (masse salariale en cours)
-- ----------------------------------------------------------------------------
SELECT
    d.nom_departement,
    COUNT(e.id_employe)          AS nb_employes_actifs,
    ROUND(AVG(e.salaire), 0)     AS salaire_moyen
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
WHERE e.date_depart IS NULL
GROUP BY d.nom_departement
ORDER BY salaire_moyen DESC;


-- ----------------------------------------------------------------------------
-- Q5. Quels employes ont plus de 5 ans d'anciennete ?
-- Perimetre : employes actifs, anciennete = aujourd'hui - date_embauche
-- ----------------------------------------------------------------------------
SELECT
    e.id_employe,
    e.nom,
    e.prenom,
    d.nom_departement,
    e.date_embauche,
    CAST((julianday('2026-07-20') - julianday(e.date_embauche)) / 365.25 AS INTEGER) AS anciennete_annees
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
WHERE e.date_depart IS NULL
  AND (julianday('2026-07-20') - julianday(e.date_embauche)) / 365.25 > 5
ORDER BY anciennete_annees DESC;


-- ----------------------------------------------------------------------------
-- Q6. Classez les departements par performance moyenne trimestrielle.
-- Moyenne de l'ensemble des scores d'evaluation (releves trimestriels)
-- ----------------------------------------------------------------------------
SELECT
    d.nom_departement,
    COUNT(p.id_performance)      AS nb_evaluations,
    ROUND(AVG(p.score), 1)       AS score_moyen
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY d.nom_departement
ORDER BY score_moyen DESC;


-- ----------------------------------------------------------------------------
-- Q7. Identifier les 10 meilleurs employes sur les 3 derniers trimestres.
-- Les 3 derniers trimestres = les 3 dates d'evaluation les plus recentes
-- presentes dans les donnees (2024-04-01, 2024-07-01, 2024-10-01)
-- ----------------------------------------------------------------------------
WITH derniers_trimestres AS (
    SELECT DISTINCT date_evaluation
    FROM performances
    ORDER BY date_evaluation DESC
    LIMIT 3
)
SELECT
    e.id_employe,
    e.nom,
    e.prenom,
    d.nom_departement,
    COUNT(p.id_performance)   AS nb_evaluations,
    ROUND(AVG(p.score), 1)    AS score_moyen_3_trimestres
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
WHERE p.date_evaluation IN (SELECT date_evaluation FROM derniers_trimestres)
GROUP BY e.id_employe, e.nom, e.prenom, d.nom_departement
ORDER BY score_moyen_3_trimestres DESC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- Q8. Identifier les employes les moins performants et leur departement.
-- Score moyen (toutes evaluations confondues) le plus bas - top 10
-- ----------------------------------------------------------------------------
SELECT
    e.id_employe,
    e.nom,
    e.prenom,
    d.nom_departement,
    COUNT(p.id_performance)  AS nb_evaluations,
    ROUND(AVG(p.score), 1)   AS score_moyen
FROM performances p
JOIN employes e ON e.id_employe = p.id_employe
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY e.id_employe, e.nom, e.prenom, d.nom_departement
ORDER BY score_moyen ASC
LIMIT 10;


-- ----------------------------------------------------------------------------
-- Q9. Calculer la retention moyenne par cohorte d'embauche.
-- Cohorte = annee d'embauche ; retention = % toujours actifs parmi les embauches
-- de cette cohorte
-- ----------------------------------------------------------------------------
SELECT
    strftime('%Y', e.date_embauche)                                       AS cohorte_embauche,
    COUNT(*)                                                               AS nb_embauches,
    SUM(CASE WHEN e.date_depart IS NULL THEN 1 ELSE 0 END)                 AS nb_toujours_actifs,
    ROUND(100.0 * SUM(CASE WHEN e.date_depart IS NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS taux_retention_pct
FROM employes e
GROUP BY cohorte_embauche
ORDER BY cohorte_embauche;


-- ----------------------------------------------------------------------------
-- Q10. Quels departements recrutent le plus souvent ?
-- Nombre total d'embauches historiques par departement
-- ----------------------------------------------------------------------------
SELECT
    d.nom_departement,
    COUNT(e.id_employe) AS nb_embauches_total
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
GROUP BY d.nom_departement
ORDER BY nb_embauches_total DESC;


-- ----------------------------------------------------------------------------
-- Q11. Quelle proportion des departs est volontaire vs involontaire ?
-- ----------------------------------------------------------------------------
SELECT
    type_depart,
    COUNT(*)                                             AS nb_departs,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM turnover), 1) AS proportion_pct
FROM turnover
GROUP BY type_depart
ORDER BY nb_departs DESC;


-- ----------------------------------------------------------------------------
-- Q12. Quelle est la distribution des postes par anciennete ?
-- Anciennete moyenne / min / max par poste, sur les employes actifs
-- ----------------------------------------------------------------------------
SELECT
    e.poste,
    COUNT(*)                                                                              AS nb_employes,
    ROUND(AVG((julianday('2026-07-20') - julianday(e.date_embauche)) / 365.25), 1)         AS anciennete_moyenne_annees,
    ROUND(MIN((julianday('2026-07-20') - julianday(e.date_embauche)) / 365.25), 1)         AS anciennete_min_annees,
    ROUND(MAX((julianday('2026-07-20') - julianday(e.date_embauche)) / 365.25), 1)         AS anciennete_max_annees
FROM employes e
WHERE e.date_depart IS NULL
GROUP BY e.poste
ORDER BY anciennete_moyenne_annees DESC;


-- ----------------------------------------------------------------------------
-- Q13. Quels employes n'ont pas encore recu de feedback cette annee ?
-- Note : les evaluations couvrent 2022-01-01 a 2024-10-01. "Cette annee" est
-- donc interprete comme la derniere annee complete disponible dans les
-- donnees (2024), afin de produire un resultat exploitable.
-- ----------------------------------------------------------------------------
SELECT
    e.id_employe,
    e.nom,
    e.prenom,
    d.nom_departement
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
WHERE e.date_depart IS NULL
  AND e.id_employe NOT IN (
        SELECT id_employe FROM performances
        WHERE strftime('%Y', date_evaluation) = '2024'
  )
ORDER BY d.nom_departement, e.nom;


-- ----------------------------------------------------------------------------
-- Q14. Segmentez les employes par niveau de performance : faible / moyen / eleve.
-- Les scores moyens sont tres resserres (moyenne 74.5, ecart-type 4.2, sur
-- une echelle 0-100) : des seuils absolus (ex. <55 / 55-70 / >70) classent
-- 84% des employes en "eleve" et ne discriminent rien. On segmente donc par
-- tertiles (NTILE(3)) : chaque niveau regroupe ~1/3 des employes, ce qui
-- est plus exploitable par le RH pour prioriser des actions.
-- ----------------------------------------------------------------------------
WITH score_par_employe AS (
    SELECT id_employe, AVG(score) AS score_moyen
    FROM performances
    GROUP BY id_employe
),
tertiles AS (
    SELECT id_employe, score_moyen, NTILE(3) OVER (ORDER BY score_moyen) AS tertile
    FROM score_par_employe
)
SELECT
    CASE tertile
        WHEN 1 THEN 'Faible'
        WHEN 2 THEN 'Moyen'
        WHEN 3 THEN 'Eleve'
    END                                          AS niveau_performance,
    COUNT(*)                                     AS nb_employes,
    ROUND(MIN(score_moyen), 1)                   AS score_min,
    ROUND(MAX(score_moyen), 1)                   AS score_max,
    ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM score_par_employe), 1) AS proportion_pct
FROM tertiles
GROUP BY tertile
ORDER BY tertile;


-- ----------------------------------------------------------------------------
-- Q15. Generer un tableau resume avec KPIs par departement et par cohorte.
-- KPIs : effectif, embauches, salaire moyen, score moyen, departs, taux retention
-- ----------------------------------------------------------------------------
WITH score_par_employe AS (
    SELECT id_employe, AVG(score) AS score_moyen
    FROM performances
    GROUP BY id_employe
)
SELECT
    d.nom_departement,
    strftime('%Y', e.date_embauche)                                        AS cohorte_embauche,
    COUNT(e.id_employe)                                                    AS nb_embauches,
    SUM(CASE WHEN e.date_depart IS NULL THEN 1 ELSE 0 END)                  AS nb_actifs,
    SUM(CASE WHEN e.date_depart IS NOT NULL THEN 1 ELSE 0 END)              AS nb_departs,
    ROUND(100.0 * SUM(CASE WHEN e.date_depart IS NULL THEN 1 ELSE 0 END) / COUNT(e.id_employe), 1) AS taux_retention_pct,
    ROUND(AVG(e.salaire), 0)                                                AS salaire_moyen,
    ROUND(AVG(s.score_moyen), 1)                                            AS score_moyen_performance
FROM employes e
JOIN departements d ON d.id_departement = e.departement_id
LEFT JOIN score_par_employe s ON s.id_employe = e.id_employe
GROUP BY d.nom_departement, cohorte_embauche
ORDER BY d.nom_departement, cohorte_embauche;
