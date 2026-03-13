--créer la base de données Universite
DROP DATABASE IF EXISTS GestionUniversite;
GO

CREATE DATABASE GestionUniversite;
GO

USE GestionUniversite;
GO
--créer les tables 

DROP TABLE IF EXISTS Departement;

CREATE TABLE Departement (
    id_Departement INT PRIMARY KEY IDENTITY(1,1),
    nom_Departement VARCHAR(100) NOT NULL
);

DROP TABLE IF EXISTS Formation;

CREATE TABLE Formation (
    id_Formation INT PRIMARY KEY IDENTITY(1,1),
    nom_Formation VARCHAR(100),
    duree INT,
    id_Departement INT,

    FOREIGN KEY (id_Departement)
    REFERENCES Departement(id_Departement)
);

DROP TABLE IF EXISTS Etudiant;

CREATE TABLE Etudiant (
id_Etudiant INT PRIMARY KEY IDENTITY,
nom VARCHAR(50),
prenom VARCHAR(50),
date_naissance DATE,
email VARCHAR(100),
id_Formation INT,
FOREIGN KEY (id_Formation) REFERENCES formation(id_Formation)
);

DROP TABLE IF EXISTS Enseignant;

CREATE TABLE Enseignant (
    id_Enseignant INT PRIMARY KEY IDENTITY(1,1),
    nom VARCHAR(50),
    prenom VARCHAR(50),
    grade VARCHAR(50),
    email VARCHAR(100)
);

DROP TABLE IF EXISTS Salle;

CREATE TABLE Salle (
    id_Salle INT PRIMARY KEY IDENTITY(1,1),
    nom_Salle VARCHAR(50),
    capacite INT
);

DROP TABLE IF EXISTS Cours;

CREATE TABLE Cours (
    id_Cours INT PRIMARY KEY IDENTITY(1,1),
    nom_Cours VARCHAR(100),
    credits INT,
    id_Enseignant INT,
    id_Formation INT,
    id_Salle INT,

    FOREIGN KEY (id_Enseignant) REFERENCES Enseignant(id_Enseignant),
    FOREIGN KEY (id_Formation) REFERENCES Formation(id_Formation),
    FOREIGN KEY (id_Salle) REFERENCES Salle(id_Salle)
);

DROP TABLE IF EXISTS Inscription;

CREATE TABLE Inscription (
    id_Inscription INT PRIMARY KEY IDENTITY(1,1),
    id_Etudiant INT,
    id_Cours INT,
    date_Inscription DATE,

    FOREIGN KEY (id_Etudiant) REFERENCES Etudiant(id_Etudiant),
    FOREIGN KEY (id_Cours) REFERENCES Cours(id_Cours)
);

 DROP TABLE IF EXISTS Note;

CREATE TABLE Note (
id_Note INT PRIMARY KEY IDENTITY,
id_Inscription INT,
note DECIMAL(4,2),
session VARCHAR(20),
FOREIGN KEY (id_Inscription) REFERENCES inscription(id_Inscription)
);

--Requêtes simples
--lister tous les étudiants

SELECT * FROM Etudiant;

--Rechercher un étudiant par identifiant

SELECT * FROM Etudiant
WHERE id_Etudiant = 1;

--Rechercher les étudiants d'une formation

SELECT * FROM Etudiant
WHERE id_Formation = 1;

--Jointures
--Lister les étudiants inscrits à un cours donné

SELECT e.nom, e.prenom, c.nom_Cours
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
JOIN Cours c ON i.id_Cours = c.id_Cours
WHERE c.id_Cours = 1;

--Lister les cours suivis par un étudiant

SELECT c.nom_Cours
FROM Cours c
JOIN Inscription i ON c.id_Cours = i.id_Cours
WHERE i.id_Etudiant = 1;

--Afficher les informations complètes d’une inscription

SELECT e.nom, c.nom_Cours, i.date_Inscription
FROM Inscription i
JOIN Etudiant e ON i.id_Etudiant = e.id_Etudiant
JOIN Cours c ON i.id_Cours = c.id_Cours;

--Agrégations
--Calculer la moyenne des notes par étudiant

SELECT e.nom, AVG(n.Note) AS moyenne
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY e.id_Etudiant;

--Calculer la moyenne d’un cours

SELECT c.nom_Cours, AVG(n.Note) AS moyenne_Cours
FROM cours c
JOIN Inscription i ON c.id_Cours = i.id_Cours
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY c.id_Cours;

--Nombre d’étudiants par cours

SELECT c.nom_Cours, COUNT(i.id_Etudiant) AS nombre_etudiants
FROM Cours c
JOIN Inscription i ON c.id_Cours = i.id_Cours
GROUP BY c.nom_Cours
HAVING COUNT(i.id_Etudiant) > 0;

--Nombre de cours par enseignant

SELECT nom, COUNT(id_Cours) AS nombre_cours
FROM Enseignant
JOIN Cours
ON Enseignant.id_Enseignant = Cours.id_Enseignant
GROUP BY nom;

--Etudiants né après 2000

SELECT nom, prenom
FROM Etudiant
WHERE date_naissance > '2000-01-01';

--Nombre total d'étudiants

SELECT COUNT(*) AS total_etudiants
FROM Etudiant;

--Sous-requêtes
--Étudiant ayant la meilleure note

SELECT nom, prenom
FROM Etudiant
WHERE id_Etudiant IN (
SELECT id_Etudiant
FROM Inscription i
JOIN Note n ON i.id_Inscription = n.id_Inscription
WHERE n.Note = (SELECT MAX(Note) FROM Note)
);

--Cours ayant la moyenne la plus élevée

SELECT nom_Cours
FROM Cours
WHERE id_Cours IN (
SELECT id_Cours
FROM Inscription i
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY id_Cours
ORDER BY AVG(Note) DESC
);
SELECT TOP 1 * FROM Cours;


--Mise à jour
--Mettre à jour une note

UPDATE Note
SET Note = 15
WHERE id_Note = 1;

SELECT * FROM Note;

--Suppression
--Supprimer une inscription

DELETE FROM Inscription
WHERE id_Inscription = 5;

--Identifier les étudiants ayant validé

SELECT e.nom, AVG(n.Note) AS moyenne
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY e.id_Etudiant
HAVING AVG(n.Note) >= 10;

--Identifier les étudiants n'ayant pas validé

SELECT e.nom, AVG(n.Note) AS moyenne
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY e.id_Etudiant
HAVING AVG(n.Note) < 10;

--Lister les cours sans étudiants inscrits

SELECT nom_Cours
FROM cours
WHERE id_Cours NOT IN (
SELECT id_Cours FROM Inscription
);

--Etudiants inscrits à plusieurs cours

SELECT e.nom, COUNT(i.id_Cours) AS nombre_Cours
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
GROUP BY e.id_Etudiant
HAVING COUNT(i.id_Cours) > 1;

--Nombre de cours avec leur salle

SELECT nom_Cours, nom_Salle
FROM Cours
JOIN Salle
ON Cours.id_Salle = Salle.id_Salle;

--Cours avec plus de 3 cours 

SELECT * 
FROM Cours
WHERE credits > 3;

--Création d’une vue SQL

IF OBJECT_ID('vue_moyenne_Etudiant', 'V') IS NOT NULL
DROP VIEW vue_moyenne_Etudiant;
GO

CREATE VIEW vue_moyenne_Etudiant AS
SELECT e.nom, e.prenom, AVG(n.Note) AS moyenne
FROM Etudiant e
JOIN Inscription i ON e.id_Etudiant = i.id_Etudiant
JOIN Note n ON i.id_Inscription = n.id_Inscription
GROUP BY e.id_Etudiant, e.nom, e.prenom;
GO

--Insertion SQL

INSERT INTO Departement (nom_Departement)
VALUES 
('Informatique'),
('Mathématiques');

INSERT INTO Formation (nom_Formation, duree, id_Departement)
VALUES
('Licence Informatique', 3, 1),   -- duree = 3 ans
('Master Informatique', 2, 1);    -- duree = 2 ans

INSERT INTO Enseignant (nom,prenom,grade,email)
VALUES
('Mensah','Paul','Professeur','paul@univ.com'),
('Kossi','Jean','Maître de conférences','jean@univ.com');

INSERT INTO Salle (nom_Salle,capacite)
VALUES
('Salle A',40),
('Salle B',60);

INSERT INTO Cours (nom_Cours,credits,id_Enseignant,id_Formation,id_Salle)
VALUES
('Base de données',4,1,1,1),
('Programmation Java',3,2,1,2);

INSERT INTO Etudiant (nom,prenom,date_naissance,email,id_Formation)
VALUES
('Koffi','Jean','2002-05-10','jean@email.com',1),
('Adjovi','Marie','2001-09-15','marie@email.com',1),
('Mensah','Pauline','2002-01-20','pauline@email.com',1);

INSERT INTO Inscription (id_Etudiant,id_Cours,date_Inscription)
VALUES
(1,1,'2025-10-01'),
(2,1,'2025-10-01'),
(3,2,'2025-10-01');

INSERT INTO Note (id_Inscription,Note,session)
VALUES
(1,14,'Session 1'),
(2,12,'Session 1'),
(3,16,'Session 1');

--Lister tous les enseignants

SELECT * FROM Enseignant;

--Lister tous les cours

SELECT * FROM cours;

--Lister les étudiants avec leur formation

SELECT e.nom, e.prenom, f.nom_Formation
FROM Etudiant e
JOIN Formation f ON e.id_Formation = f.id_Formation;

--Lister les cours avec leur enseignant 
SELECT nom_Cours, nom, prenom
FROM Cours
JOIN Enseignant
ON Cours.id_Enseignant = Enseignant.id_Enseignant;

--Nombre d’étudiants dans chaque formation

SELECT f.nom_Formation, COUNT(e.id_Etudiant) AS nombre_etudiants
FROM Formation f
JOIN Etudiant e ON f.id_Formation = e.id_Formation
GROUP BY f.nom_Formation;