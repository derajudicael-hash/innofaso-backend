-- ═══════════════════════════════════════════
--  INNOFASO — Base de données
--  Importer ce fichier dans phpMyAdmin
-- ═══════════════════════════════════════════

CREATE DATABASE IF NOT EXISTS innofaso
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE innofaso;

-- ─────────────────────────────────────────
--  TABLE: zones
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS zones (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  label         VARCHAR(100)  NOT NULL,
  status        ENUM('critical','warning','ok') NOT NULL DEFAULT 'ok',
  ufc           DECIMAL(8,2)  NOT NULL DEFAULT 0,
  seuil         DECIMAL(8,2)  NOT NULL DEFAULT 50,
  responsible   VARCHAR(100)  NOT NULL DEFAULT '',
  last_check    VARCHAR(50)   NOT NULL DEFAULT '',
  next_check    VARCHAR(50)   NOT NULL DEFAULT '',
  alert_cls     VARCHAR(10)   NOT NULL DEFAULT 'good',
  alert_title   VARCHAR(100)  NOT NULL DEFAULT 'Zone conforme',
  alert_desc    TEXT,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────
--  TABLE: zone_history  (graphique tendance)
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS zone_history (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  zone_id    INT NOT NULL,
  ufc        DECIMAL(8,2) NOT NULL,
  recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (zone_id) REFERENCES zones(id) ON DELETE CASCADE
);

-- ─────────────────────────────────────────
--  TABLE: thresholds  (seuils)
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS thresholds (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(50) NOT NULL UNIQUE,
  value     DECIMAL(8,2) NOT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ─────────────────────────────────────────
--  TABLE: site_info
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS site_info (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  key_name  VARCHAR(50) NOT NULL UNIQUE,
  key_value VARCHAR(255) NOT NULL DEFAULT ''
);

-- ─────────────────────────────────────────
--  TABLE: admin_users
-- ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS admin_users (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(50)  NOT NULL UNIQUE,
  password   VARCHAR(255) NOT NULL,  -- bcrypt hash
  name       VARCHAR(100) NOT NULL,
  role       ENUM('superadmin','editor') NOT NULL DEFAULT 'editor',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ═══════════════════════════════════════════
--  DONNÉES INITIALES
-- ═══════════════════════════════════════════

-- Zones initiales
INSERT INTO zones (label, status, ufc, seuil, responsible, last_check, next_check, alert_cls, alert_title, alert_desc) VALUES
('Zone Production',      'critical', 78, 50, 'Koné Ibrahim',   '24/04/2026 09:30', '24/04/2026 15:00', 'crit', 'Action requise',      'Niveau de contamination critique – Action immédiate requise'),
('Zone Préparation',     'warning',  42, 50, 'Traoré Amina',   '24/04/2026 09:00', '24/04/2026 15:00', 'warn', 'Surveillance requise','Niveau proche du seuil – Surveiller l\'évolution de près'),
('Zone Stockage',        'ok',       15, 50, 'Ouédraogo Paul', '24/04/2026 08:45', '24/04/2026 14:45', 'good', 'Zone conforme',        'Niveaux de contamination dans les limites acceptables'),
('Zone Conditionnement', 'warning',  45, 50, 'Sawadogo Marie', '24/04/2026 09:15', '24/04/2026 15:15', 'warn', 'Surveillance requise','Niveau élevé – Risque de dépassement du seuil'),
('Zone Expédition',      'ok',       12, 50, 'Compaoré Jean',  '24/04/2026 08:30', '24/04/2026 14:30', 'good', 'Zone conforme',        'Excellent niveau – Norme respectée');

-- Historique des zones (7 derniers jours)
INSERT INTO zone_history (zone_id, ufc) VALUES
(1,45),(1,50),(1,62),(1,55),(1,70),(1,74),(1,78),
(2,30),(2,35),(2,38),(2,40),(2,38),(2,41),(2,42),
(3,18),(3,16),(3,14),(3,17),(3,15),(3,14),(3,15),
(4,25),(4,30),(4,35),(4,40),(4,38),(4,43),(4,45),
(5,15),(5,13),(5,14),(5,12),(5,11),(5,13),(5,12);

-- Seuils
INSERT INTO thresholds (name, value) VALUES
('critical', 50),
('warning',  40);

-- Infos site
INSERT INTO site_info (key_name, key_value) VALUES
('name',    'Usine Agroalimentaire'),
('city',    'Ouagadougou'),
('country', 'Burkina Faso'),
('contact', 'contact@innofaso.bf'),
('phone',   '+226 25 00 00 00');

-- Admins (mots de passe hashés avec bcrypt, rounds=10)
-- admin     → Admin2026!
-- qualite   → Qualite123!
INSERT INTO admin_users (username, password, name, role) VALUES
('admin',   '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Administrateur Principal', 'superadmin'),
('qualite', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'Responsable Qualité',      'editor');

-- Note: les hashs ci-dessus sont des placeholders.
-- Lance node src/seed-passwords.js après installation pour générer les vrais hashs.
