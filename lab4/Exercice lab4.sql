USE bibliotheque;
CREATE TABLE AUTEUR (
  id   INT AUTO_INCREMENT PRIMARY KEY,
  nom  VARCHAR(255) NOT NULL
) ENGINE=InnoDB;
CREATE TABLE OUVRAGE (
  id          INT AUTO_INCREMENT PRIMARY KEY,
  titre       VARCHAR(255) NOT NULL,
  disponible  BOOLEAN NOT NULL DEFAULT TRUE,
  auteur_id   INT NOT NULL,
  CONSTRAINT fk_ouvrage_auteur
    FOREIGN KEY (auteur_id)
    REFERENCES AUTEUR(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;
CREATE TABLE ABONNE (
  id     INT AUTO_INCREMENT PRIMARY KEY,
  nom    VARCHAR(255) NOT NULL,
  email  VARCHAR(320) NOT NULL,
  CONSTRAINT uq_abonne_email UNIQUE (email)
) ENGINE=InnoDB;
CREATE TABLE EMPRUNT (
  ouvrage_id  INT NOT NULL,
  abonne_id   INT NOT NULL,
  date_debut  DATE NOT NULL,
  date_fin    DATE,
  CONSTRAINT pk_emprunt PRIMARY KEY (ouvrage_id, abonne_id, date_debut),
  CONSTRAINT fk_emprunt_ouvrage
    FOREIGN KEY (ouvrage_id) REFERENCES OUVRAGE(id),
  CONSTRAINT fk_emprunt_abonne
    FOREIGN KEY (abonne_id) REFERENCES ABONNE(id),
  CONSTRAINT ck_dates_valides
    CHECK (date_fin IS NULL OR date_fin >= date_debut)
) ENGINE=InnoDB;
SET FOREIGN_KEY_CHECKS = 0;
SET FOREIGN_KEY_CHECKS = 1;

SELECT titre
FROM OUVRAGE
WHERE disponible = TRUE;

SELECT id, nom, email
FROM ABONNE
WHERE email LIKE '%@gmail.com';

SELECT ouvrage_id, abonne_id, date_debut
FROM EMPRUNT
WHERE date_fin IS NULL;

SELECT ab.nom AS nom_abonne, ov.titre AS titre_ouvrage, em.date_debut, em.date_fin
FROM EMPRUNT em
JOIN ABONNE ab  ON ab.id = em.abonne_id
JOIN OUVRAGE ov ON ov.id = em.ouvrage_id;

SELECT ab.id, ab.nom, COUNT(*) AS nb_emprunts
FROM EMPRUNT em
JOIN ABONNE ab ON ab.id = em.abonne_id
GROUP BY ab.id, ab.nom;

SELECT au.id, au.nom, COUNT(ov.id) AS nb_ouvrages
FROM AUTEUR au
LEFT JOIN OUVRAGE ov ON ov.auteur_id = au.id
GROUP BY au.id, au.nom
ORDER BY nb_ouvrages DESC;

SELECT au.id, au.nom, COUNT(ov.id) AS nb_ouvrages
FROM AUTEUR au
JOIN OUVRAGE ov ON ov.auteur_id = au.id
GROUP BY au.id, au.nom
HAVING COUNT(ov.id) >= 3;

UPDATE OUVRAGE
SET disponible = FALSE
WHERE id = 42;

UPDATE EMPRUNT
SET date_fin = CURRENT_DATE
WHERE ouvrage_id = 42
  AND abonne_id = 7
  AND date_fin IS NULL;
START TRANSACTION;

INSERT INTO ABONNE (nom, email) VALUES ('Alice Dupont', 'alice.dupont@example.com');
SET @abonne_id := LAST_INSERT_ID();

SET @ov1 := 10;
SET @ov2 := 11;

SELECT disponible FROM OUVRAGE WHERE id = @ov1 FOR UPDATE;
SELECT disponible FROM OUVRAGE WHERE id = @ov2 FOR UPDATE;

SET @ok := (
  SELECT CASE WHEN
    (SELECT disponible FROM OUVRAGE WHERE id = @ov1) = 1
    AND (SELECT disponible FROM OUVRAGE WHERE id = @ov2) = 1
  THEN 1 ELSE 0 END
);








