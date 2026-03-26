CREATE DATABASE IF NOT EXISTS blog_db;
USE blog_db;

CREATE TABLE auteurs (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL
);

CREATE TABLE categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL
);

CREATE TABLE tags (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nom VARCHAR(255) NOT NULL
);

CREATE TABLE articles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    titre VARCHAR(255) NOT NULL,
    contenu TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    auteur_id INT NOT NULL,
    categorie_id INT NOT NULL,
    FOREIGN KEY (auteur_id) REFERENCES auteurs(id),
    FOREIGN KEY (categorie_id) REFERENCES categories(id)
);

CREATE TABLE commentaires (
    id INT AUTO_INCREMENT PRIMARY KEY,
    visiteur VARCHAR(255) NOT NULL,
    texte TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    article_id INT NOT NULL,
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE
);

CREATE TABLE article_tags (
    article_id INT NOT NULL,
    tag_id INT NOT NULL,
    PRIMARY KEY (article_id, tag_id),
    FOREIGN KEY (article_id) REFERENCES articles(id) ON DELETE CASCADE,
    FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE
);

-- Insertion de données de test
INSERT INTO auteurs (nom) VALUES ('Alice Dupont'), ('Bob Martin');

INSERT INTO categories (nom) VALUES ('Technologie'), ('Voyage'), ('Cuisine');

INSERT INTO tags (nom) VALUES ('JavaScript'), ('Node.js'), ('Asie'), ('Recette'), ('Web');

INSERT INTO articles (titre, contenu, auteur_id, categorie_id) VALUES 
('Débuter avec Node.js', 'Node.js est un environnement d''exécution JavaScript côté serveur. Il permet de construire des applications réseau rapides et scalables. Node.js utilise un modèle non bloquant et orienté événements qui le rend léger et efficace.', 1, 1),
('Mon voyage au Japon', 'Le Japon est un pays magnifique avec une culture riche. J''ai pu visiter Tokyo, Kyoto et Osaka. Les paysages sont à couper le souffle et la nourriture est incroyable. Je recommande vivement d''y aller au moins une fois dans sa vie.', 2, 2),
('Recette de cookies', 'Voici ma recette secrète pour des cookies parfaits. Il vous faut de la farine, du sucre, du beurre, des œufs et bien sûr, beaucoup de pépites de chocolat. Mélangez le tout, faites des petites boules et enfournez pendant 10 minutes.', 1, 3),
('Les nouveautés de JS', 'EcmaScript apporte de nombreuses nouveautés chaque année. Récemment, nous avons vu de nouvelles méthodes pour les tableaux, des améliorations pour les promesses et bien plus encore. Il est essentiel de rester à jour pour écrire un code moderne.', 2, 1);

INSERT INTO commentaires (visiteur, texte, article_id) VALUES
('Charlie', 'Super article, merci !', 1),
('David', 'J''adore le Japon, j''y retourne l''année prochaine !', 2),
('Eve', 'Je vais tester la recette ce week-end, ça a l''air délicieux.', 3),
('Frank', 'Très intéressant de voir comment le langage évolue.', 4);

INSERT INTO article_tags (article_id, tag_id) VALUES
(1, 1), (1, 2), (1, 5),
(2, 3),
(3, 4),
(4, 1), (4, 5);
