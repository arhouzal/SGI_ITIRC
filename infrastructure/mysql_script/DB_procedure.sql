-- ============================================================================
-- DB_procedures.sql
-- Procédures stockées métier - SGI Club ITIRC (ENSAO)
-- SGBD : MySQL 8.0+
-- Dépendance : exécuter après 01_schema.sql et Db_fonction.sql
-- ============================================================================

USE itirc_sgi;
DELIMITER |

-- 1. Inscription atomique d'un membre et de son compte d'accès
DROP PROCEDURE IF EXISTS sp_inscrire_membre_et_compte|
CREATE PROCEDURE sp_inscrire_membre_et_compte(
    IN  p_nom               VARCHAR(100),
    IN  p_prenom            VARCHAR(100),
    IN  p_email             VARCHAR(150),
    IN  p_annee_etude       VARCHAR(50),
    IN  p_instance          ENUM('Pilotage', 'Bureau', 'Membre'),
    IN  p_role_titre        VARCHAR(100),
    IN  p_login             VARCHAR(100),
    IN  p_mot_de_passe_hash VARCHAR(255),
    OUT p_id_membre         INT
)
BEGIN
    -- Annule les deux insertions en cas d'erreur (ex: login ou email déjà utilisé)
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    INSERT INTO membre (nom, prenom, email, annee_etude, instance, role_titre, actif)
    VALUES (p_nom, p_prenom, p_email, p_annee_etude, p_instance, p_role_titre, TRUE);

    SET p_id_membre = LAST_INSERT_ID();

    INSERT INTO compte_utilisateur (id_membre, login, mot_de_passe_hash, est_actif)
    VALUES (p_id_membre, p_login, p_mot_de_passe_hash, TRUE);

    COMMIT;
END|

-- 2. Affecter un membre actif à une cellule (ou mettre à jour son rôle)
DROP PROCEDURE IF EXISTS sp_affecter_membre_cellule|
CREATE PROCEDURE sp_affecter_membre_cellule(
    IN p_id_membre       INT,
    IN p_id_cellule      INT,
    IN p_role_dans_cellule VARCHAR(100)
)
BEGIN
    DECLARE v_actif TINYINT(1);
    DECLARE v_cellule_existe INT DEFAULT 0;

    -- Vérifier que le membre existe et qu'il est actif
    SELECT actif INTO v_actif
    FROM membre
    WHERE id_membre = p_id_membre;

    IF v_actif IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Membre introuvable.';
    END IF;

    IF v_actif = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Impossible d''affecter un membre inactif à une cellule.';
    END IF;

    -- Vérifier que la cellule existe
    SELECT COUNT(*) INTO v_cellule_existe
    FROM cellule
    WHERE id_cellule = p_id_cellule;

    IF v_cellule_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cellule introuvable.';
    END IF;

    -- Insérer ou mettre à jour le rôle si le membre est déjà dans la cellule
    INSERT INTO membre_cellule (id_membre, id_cellule, role_dans_cellule)
    VALUES (p_id_membre, p_id_cellule, p_role_dans_cellule)
    ON DUPLICATE KEY UPDATE role_dans_cellule = VALUES(role_dans_cellule);
END|

-- 3. Enregistrer une cotisation mensuelle avec contrôles métier
DROP PROCEDURE IF EXISTS sp_enregistrer_cotisation|
CREATE PROCEDURE sp_enregistrer_cotisation(
    IN p_id_membre INT,
    IN p_mois      SMALLINT,
    IN p_annee     SMALLINT,
    IN p_montant   INT
)
BEGIN
    IF p_montant <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Le montant de la cotisation doit être strictement positif.';
    END IF;

    IF p_mois < 1 OR p_mois > 12 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Le mois doit être compris entre 1 et 12.';
    END IF;

    -- Réutilisation de la fonction SQL existante pour bloquer les doublons
    IF fn_membre_a_jour_cotisation(p_id_membre, p_mois, p_annee) = 1 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Ce membre a déjà payé la cotisation pour ce mois et cette année.';
    END IF;

    INSERT INTO cotisation (id_membre, mois, annee, montant)
    VALUES (p_id_membre, p_mois, p_annee, p_montant);
END|

-- 4. Clôturer un événement uniquement si toutes ses tâches sont terminées
DROP PROCEDURE IF EXISTS sp_cloturer_evenement|
CREATE PROCEDURE sp_cloturer_evenement(
    IN p_id_evenement INT
)
BEGIN
    DECLARE v_existe INT DEFAULT 0;
    DECLARE v_taux DECIMAL(5,2) DEFAULT 0.00;

    SELECT COUNT(*) INTO v_existe
    FROM evenement
    WHERE id_evenement = p_id_evenement;

    IF v_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Événement introuvable.';
    END IF;

    SET v_taux = fn_taux_avancement_evenement(p_id_evenement);

    IF v_taux < 100.00 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Impossible de clôturer : toutes les tâches ne sont pas terminées.';
    END IF;

    UPDATE evenement
    SET statut = 'Clôturé'
    WHERE id_evenement = p_id_evenement;
END|

DELIMITER ;