-- ============================================================================
-- Db_fonction.sql
-- Fonctions SQL utiles pour le SGI du Club ITIRC (ENSAO)
-- SGBD : MySQL 8.0+
-- ============================================================================

USE itirc_sgi;
DELIMITER |

-- 1. Somme totale des cotisations payées par un membre sur une année
DROP FUNCTION IF EXISTS fn_total_cotisations_membre|
CREATE FUNCTION fn_total_cotisations_membre(
    p_id_membre INT,
    p_annee SMALLINT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_total INT DEFAULT 0;

    -- IFNULL évite de renvoyer NULL si le membre n'a encore rien payé
    SELECT IFNULL(SUM(montant), 0)
    INTO v_total
    FROM cotisation
    WHERE id_membre = p_id_membre
      AND annee = p_annee;

    RETURN v_total;
END|

-- 2. Nombre de mois distincts payés par un membre sur une année
DROP FUNCTION IF EXISTS fn_nb_mois_cotises|
CREATE FUNCTION fn_nb_mois_cotises(
    p_id_membre INT,
    p_annee SMALLINT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_nb_mois INT DEFAULT 0;

    -- DISTINCT évite de compter deux fois le même mois
    SELECT COUNT(DISTINCT mois)
    INTO v_nb_mois
    FROM cotisation
    WHERE id_membre = p_id_membre
      AND annee = p_annee;

    RETURN v_nb_mois;
END|

-- 3. Vérifie si un membre est à jour pour un mois et une année donnés (1 ou 0)
DROP FUNCTION IF EXISTS fn_membre_a_jour_cotisation|
CREATE FUNCTION fn_membre_a_jour_cotisation(
    p_id_membre INT,
    p_mois SMALLINT,
    p_annee SMALLINT
)
RETURNS TINYINT(1)
READS SQL DATA
BEGIN
    DECLARE v_a_jour TINYINT(1) DEFAULT 0;

    SELECT EXISTS(
        SELECT 1
        FROM cotisation
        WHERE id_membre = p_id_membre
          AND mois = p_mois
          AND annee = p_annee
    )
    INTO v_a_jour;

    RETURN v_a_jour;
END|

-- 4. Nombre de membres actifs rattachés à une cellule
DROP FUNCTION IF EXISTS fn_effectif_cellule_actif|
CREATE FUNCTION fn_effectif_cellule_actif(
    p_id_cellule INT
)
RETURNS INT
READS SQL DATA
BEGIN
    DECLARE v_nb_actif INT DEFAULT 0;

    -- On croise avec membre pour ne garder que les comptes actifs
    SELECT COUNT(mc.id_membre)
    INTO v_nb_actif
    FROM membre_cellule AS mc
    INNER JOIN membre AS m
        ON mc.id_membre = m.id_membre
    WHERE mc.id_cellule = p_id_cellule
      AND m.actif = TRUE;

    RETURN v_nb_actif;
END|

-- 5. Pourcentage de tâches terminées pour un événement donné
DROP FUNCTION IF EXISTS fn_taux_avancement_evenement|
CREATE FUNCTION fn_taux_avancement_evenement(
    p_id_evenement INT
)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_total_taches INT DEFAULT 0;
    DECLARE v_taches_terminees INT DEFAULT 0;

    SELECT COUNT(*)
    INTO v_total_taches
    FROM tache_preparation
    WHERE id_evenement = p_id_evenement;

    -- Évite une division par zéro s'il n'y a pas encore de tâches
    IF v_total_taches = 0 THEN
        RETURN 0.00;
    END IF;

    SELECT COUNT(*)
    INTO v_taches_terminees
    FROM tache_preparation
    WHERE id_evenement = p_id_evenement
      AND statut_tache = 'termine';

    RETURN ROUND((v_taches_terminees * 100.0) / v_total_taches, 2);
END|

DELIMITER ;





