--créer la base de donnée

CREATE DATABASE GestionEntreprise;
GO

USE GestionEntreprise;

--supprimer les tables si elles existent déjà

IF OBJECT_ID('Employe', 'U') IS NOT NULL
DROP TABLE Employe;

IF OBJECT_ID('Service', 'U') IS NOT NULL
DROP TABLE Service;

--créer les tables

CREATE TABLE Service(
CodeService INT PRIMARY KEY,
NomService VARCHAR(100)
);

CREATE TABLE Employe(
Matricule INT PRIMARY KEY,
Nom VARCHAR(100),
Salaire DECIMAL(10,2),
CodeService INT,
FOREIGN KEY (CodeService) REFERENCES Service(CodeService)
);

--insertion des données

INSERT INTO Service VALUES
(1,'Informatique'),
(2,'Comptabilité'),
(3,'Ressources Humaines');

INSERT INTO Employe VALUES
(101,'Jean',500000,1),
(102,'Marie',450000,1),
(103,'Paul',300000,2),
(104,'Sophie',350000,3);

--ajouter un nouvel employé

INSERT INTO Employe (Matricule, Nom, Salaire, CodeService)
VALUES (105,'Kossi',400000,1);

--lister les employés d'un service donné

SELECT *
FROM Employe
WHERE CodeService = 1;

--version avec le nom du service

SELECT Employe.Matricule, Employe.Nom, Service.NomService
FROM Employe
JOIN Service ON Employe.CodeService = Service.CodeService
WHERE Service.NomService = 'Informatique';

--calculer le salaire moyen par service

SELECT Service.NomService, AVG(Employe.Salaire) AS SalaireMoyen
FROM Employe
JOIN Service ON Employe.CodeService = Service.CodeService
GROUP BY Service.NomService;

--afficher les données

SELECT * FROM Employe;

SELECT * FROM Service;