-- ============================================================================
-- Db_triggers.sql
-- Journalisation automatique (Audit Trail) - SGI Club ITIRC (ENSAO)
-- SGBD : MySQL 8.0+
-- ============================================================================

USE itirc_sgi;
DELIMITER |

-- ============================================================================
-- 1. TRIGGERS SUR LA TABLE : membre
-- ============================================================================

DROP TRIGGER IF EXISTS trg_membre_after_insert|
CREATE TRIGGER trg_membre_after_insert
AFTER INSERT ON membre
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre',
        'INSERT',
        CAST(NEW.id_membre AS CHAR), -- contient le id de l evenement dans ca table transfromer en chaine de caractere pour les tables du primary key compose
        CONCAT('ajout membre :', NEW.prenom, ' ', NEW.nom, ' (', NEW.annee_etude, ' - ', NEW.instance, ' / ', NEW.role_titre, ')')
    );
END|

DROP TRIGGER IF EXISTS trg_membre_after_delete|
CREATE TRIGGER trg_membre_after_delete
AFTER DELETE ON membre
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre',
        'DELETE',
        CAST(OLD.id_membre AS CHAR),
        CONCAT('suprime membre :', OLD.prenom, ' ', OLD.nom, ' (', OLD.annee_etude, ' - ', OLD.instance, ' / ', OLD.role_titre, ')')
    );
END|

DROP TRIGGER IF EXISTS trg_membre_after_update|
CREATE TRIGGER trg_membre_after_update
AFTER UPDATE ON membre
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre',
        'UPDATE',
        CAST(NEW.id_membre AS CHAR),
        CONCAT(
            'Modification membre ', NEW.prenom, ' ', NEW.nom,
            ' | Instance: ', OLD.instance, ' -> ', NEW.instance,
            ' | Rôle: ', OLD.role_titre, ' -> ', NEW.role_titre,
            ' | Actif: ', OLD.actif, ' -> ', NEW.actif
        )
    );
END|

-- ============================================================================
-- 2. TRIGGERS SUR LA TABLE : cellule
-- ============================================================================

DROP TRIGGER IF EXISTS trg_cellule_after_insert|
CREATE TRIGGER trg_cellule_after_insert
AFTER INSERT ON cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cellule',
        'INSERT',
        CAST(NEW.id_cellule AS CHAR),
        CONCAT('Création cellule : ', NEW.nom_cellule, ' (Responsable ID: ', IFNULL(CAST(NEW.id_responsable AS CHAR), 'Aucun'), ')')
    );
END|

DROP TRIGGER IF EXISTS trg_cellule_after_update|
CREATE TRIGGER trg_cellule_after_update
AFTER UPDATE ON cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cellule',
        'UPDATE',
        CAST(NEW.id_cellule AS CHAR),
        CONCAT(
            'Modification cellule ', NEW.nom_cellule,
            ' | Responsable ID: ', IFNULL(CAST(OLD.id_responsable AS CHAR), 'Aucun'),
            ' -> ', IFNULL(CAST(NEW.id_responsable AS CHAR), 'Aucun')
        )
    );
END|

DROP TRIGGER IF EXISTS trg_cellule_after_delete|
CREATE TRIGGER trg_cellule_after_delete
AFTER DELETE ON cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cellule',
        'DELETE',
        CAST(OLD.id_cellule AS CHAR),
        CONCAT('Suppression cellule : ', OLD.nom_cellule)
    );
END|

-- ============================================================================
-- 3. TRIGGERS SUR LA TABLE : membre_cellule (Clé primaire composite)
-- ============================================================================

DROP TRIGGER IF EXISTS trg_membre_cellule_after_insert|
CREATE TRIGGER trg_membre_cellule_after_insert
AFTER INSERT ON membre_cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre_cellule',
        'INSERT',
        CONCAT('M:', NEW.id_membre, '-C:', NEW.id_cellule),
        CONCAT('Affectation membre ID ', NEW.id_membre, ' dans cellule ID ', NEW.id_cellule, ' (Rôle: ', IFNULL(NEW.rale_dans_cellule, 'Non défini'), ')')
    );
END|

DROP TRIGGER IF EXISTS trg_membre_cellule_after_update|
CREATE TRIGGER trg_membre_cellule_after_update
AFTER UPDATE ON membre_cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre_cellule',
        'UPDATE',
        CONCAT('M:', NEW.id_membre, '-C:', NEW.id_cellule),
        CONCAT(
            'Mise à jour affectation membre ID ', NEW.id_membre, ' / cellule ID ', NEW.id_cellule,
            ' | Rôle: ', IFNULL(OLD.rale_dans_cellule, 'Aucun'), ' -> ', IFNULL(NEW.rale_dans_cellule, 'Aucun')
        )
    );
END|

DROP TRIGGER IF EXISTS trg_membre_cellule_after_delete|
CREATE TRIGGER trg_membre_cellule_after_delete
AFTER DELETE ON membre_cellule
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'membre_cellule',
        'DELETE',
        CONCAT('M:', OLD.id_membre, '-C:', OLD.id_cellule),
        CONCAT('Suppression membre cellule', OLD.id_membre, 'de la cellule ', OLD.id_cellule)
    );
END|

-- ============================================================================
-- 4. TRIGGERS SUR LA TABLE : cotisation
-- ============================================================================

DROP TRIGGER IF EXISTS trg_cotisation_after_insert|
CREATE TRIGGER trg_cotisation_after_insert
AFTER INSERT ON cotisation
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cotisation',
        'INSERT',
        CAST(NEW.id_cotisation AS CHAR),
        CONCAT('Paiement cotisation : Membre ID ', NEW.id_membre, ' | Période ', NEW.mois, '/', NEW.annee, ' | Montant: ', NEW.montant, ' DH')
    );
END|

DROP TRIGGER IF EXISTS trg_cotisation_after_update|
CREATE TRIGGER trg_cotisation_after_update
AFTER UPDATE ON cotisation
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cotisation',
        'UPDATE',
        CAST(NEW.id_cotisation AS CHAR),
        CONCAT(
            'Modification cotisation ID ', NEW.id_cotisation, ' (Membre ID ', NEW.id_membre, ')',
            ' | Montant: ', OLD.montant, ' -> ', NEW.montant, ' DH',
            ' | Période: ', OLD.mois, '/', OLD.annee, ' -> ', NEW.mois, '/', NEW.annee
        )
    );
END|

DROP TRIGGER IF EXISTS trg_cotisation_after_delete|
CREATE TRIGGER trg_cotisation_after_delete
AFTER DELETE ON cotisation
FOR EACH ROW
BEGIN
    INSERT INTO logs_audit (table_concernee, type_action, id_enregistrement, details)
    VALUES (
        'cotisation',
        'DELETE',
        CAST(OLD.id_cotisation AS CHAR),
        CONCAT('Suppression cotisation ID ', OLD.id_cotisation, ' : Membre ID ', OLD.id_membre, ' (', OLD.mois, '/', OLD.annee, ' - ', OLD.montant, ' DH)')
    );
END|

