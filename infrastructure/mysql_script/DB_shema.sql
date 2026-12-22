-- ============================================================================
-- DB_schema.sql
-- Système de Gestion Intégrée (SGI) - Club ITIRC (ENSAO)
-- SGBD : MySQL 8.0+
-- ============================================================================

CREATE DATABASE IF NOT EXISTS itirc_sgi
     CHARACTER SET utf8mb4
     COLLATE utf8mb4_unicode_ci;

USE itirc_sgi;

-- ----------------------------------------------------------------------------
-- 1. MEMBRES (Pilotage, Bureau, Membres 3A / 4A / 5A)
-- ----------------------------------------------------------------------------

CREATE TABLE if NOT EXISTS membre (
    id_membre INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(80) NOT NULL,
    prenom VARCHAR(80) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    annee_etude ENUM('3A', '4A', '5A') NOT NULL,
    instance ENUM('Pilotage', 'Bureau', 'Membre') NOT NULL DEFAULT 'Membre',
    role_titre VARCHAR(50) NOT NULL DEFAULT 'Membre Actif',
    actif BOOLEAN NOT NULL DEFAULT TRUE,
    date_inscription DATE NOT NULL DEFAULT (CURRENT_DATE) -- current_date donne la date actuelle
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. CELLULES (Média, Formation, Maison de Science, Rédaction, Communication...)
-- ----------------------------------------------------------------------------  
CREATE TABLE IF NOT EXISTS  cellule (
    id_cellule INT AUTO_INCREMENT PRIMARY KEY,
    nom_cellule VARCHAR(50) NOT NULL UNIQUE,
    descprition TEXT,
    id_responsable INT NOT NULL,
    CONSTRAINT fk_cellule_responsable 
        FOREIGN KEY (id_responsable) REFERENCES membre(id_membre)
        ON DELETE SET NULL
        ON UPDATE CASCADE
) ENGINE=InnoDB;    

-- ----------------------------------------------------------------------------
-- 3. MEMBRES_CELLULES (Relation Many-to-Many : un membre peut être dans 1 ou plusieurs cellules)
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS  membre_cellule (
    id_membre INT NOT NULL,
    id_cellule INT NOT NULL,
    date_adhesion DATE NOT NULL DEFAULT (CURRENT_DATE),
    rale_dans_cellule ENUM('Responsable', 'Membre'),
    PRIMARY KEY (id_membre, id_cellule),
    CONSTRAINT fk_mc_membre
        FOREIGN KEY (id_membre) REFERENCES membre(id_membre)
        ON DELETE CASCADE
        ON UPDATE CASCADE,
    CONSTRAINT fk_mc_cellule
        FOREIGN KEY (id_cellule) REFERENCES cellule(id_cellule)
        ON DELETE CASCADE
        ON UPDATE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. COTISATIONS (Suivi mensuel de la trésorerie par membre)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cotisation (
    id_cotisation INT AUTO_INCREMENT NOT NULL,
    id_membre INT NOT NULL,
    mois TINYINT NOT NULL CHECK (mois BETWEEN 1 AND 12), -- TINYINT 1 octet : valeur entre 1 et 12
    annee SMALLINT NOT NULL CHECK (annee BETWEEN 1900 AND 2100),
    montant INT NOT NULL,
    date_paiement DATE NOT NULL DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id_cotisation),
    CONSTRAINT fk_cotisation_membre
        FOREIGN KEY (id_membre) REFERENCES membre(id_membre)
        ON UPDATE CASCADE
        ON DELETE RESTRICT, -- Bloque la suppression si le membre a déjà versé une cotisation
    CONSTRAINT unique_cotisation
        UNIQUE (id_membre, mois, annee),
    CONSTRAINT verification_montant
        CHECK (montant > 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 5. EVENEMENT (table des evenements)
-- ----------------------------------------------------------------------------

CREATE TABLE IF NOT EXISTS  evenement (
    id_evenement INT AUTO_INCREMENT NOT NULL,
    nom_evenemnt VARCHAR(150) NOT NULL, 
    date_evenement DATE NOT NULL DEFAULT (CURRENT_DATE),
    description TEXT NULL,
    lieu VARCHAR(50),
    budget_alloue INT NOT NULL DEFAULT 0,
    satut ENUM('En préparation', 'En cours', 'Clôturé', 'Annulé') NOT NULL DEFAULT 'En préparation',
    PRIMARY KEY (id_evenement),
    CONSTRAINT valide_budjet
        CHECK (budget_alloue >= 0)
) ENGINE=InnoDB;



