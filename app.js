const express = require('express');
const app = express();
const db = require('./db');

app.set('view engine', 'ejs');
app.use(express.static('public'));
app.use(express.urlencoded({ extended: true }));

app.get('/', (req, res) => {
    const query = `
        SELECT a.*, au.nom AS auteur_nom, c.nom AS categorie_nom 
        FROM articles a
        JOIN auteurs au ON a.auteur_id = au.id
        JOIN categories c ON a.categorie_id = c.id
        ORDER BY a.created_at DESC
    `;
    db.query(query, (err, results) => {
        if (err) {
            console.error(err);
            return res.status(500).send('Erreur du serveur');
        }
        res.render('index', { articles: results });
    });
});

const PORT = 3000;

app.get('/article/:id', (req, res) => {
    const articleId = req.params.id;
    
    const queryArticle = `
        SELECT a.*, au.nom AS auteur_nom, c.nom AS categorie_nom 
        FROM articles a
        JOIN auteurs au ON a.auteur_id = au.id
        JOIN categories c ON a.categorie_id = c.id
        WHERE a.id = ?
    `;
    
    const queryTags = `
        SELECT t.nom 
        FROM tags t
        JOIN article_tags at ON t.id = at.tag_id
        WHERE at.article_id = ?
    `;
    
    const queryComments = `
        SELECT visiteur, texte, created_at 
        FROM commentaires 
        WHERE article_id = ?
        ORDER BY created_at DESC
    `;

    db.query(queryArticle, [articleId], (err, articleResults) => {
        if (err || articleResults.length === 0) {
            return res.redirect('/');
        }
        
        const article = articleResults[0];
        
        db.query(queryTags, [articleId], (err, tagsResults) => {
            if (err) {
                console.error(err);
                return res.redirect('/');
            }
            
            db.query(queryComments, [articleId], (err, commentsResults) => {
                if (err) {
                    console.error(err);
                    return res.redirect('/');
                }
                
                res.render('article', {
                    article: article,
                    tags: tagsResults,
                    commentaires: commentsResults
                });
            });
        });
    });
});

app.get('/new', (req, res) => {
    db.query('SELECT * FROM auteurs', (err, auteurs) => {
        if (err) return res.status(500).send('Erreur');
        
        db.query('SELECT * FROM categories', (err, categories) => {
            if (err) return res.status(500).send('Erreur');
            
            db.query('SELECT * FROM tags', (err, tags) => {
                if (err) return res.status(500).send('Erreur');
                
                res.render('new-article', { auteurs, categories, tags });
            });
        });
    });
});

app.post('/new', (req, res) => {
    const { titre, auteur_id, categorie_id, contenu, tags } = req.body;
    
    const queryInsert = 'INSERT INTO articles (titre, contenu, auteur_id, categorie_id) VALUES (?, ?, ?, ?)';
    db.query(queryInsert, [titre, contenu, auteur_id, categorie_id], (err, result) => {
        if (err) {
            console.error(err);
            return res.status(500).send('Erreur lors de la création');
        }
        
        const articleId = result.insertId;
        
        if (tags && tags.length > 0) {
            const tagsArray = Array.isArray(tags) ? tags : [tags];
            const tagValues = tagsArray.map(tagId => [articleId, tagId]);
            const queryTags = 'INSERT INTO article_tags (article_id, tag_id) VALUES ?';
            
            db.query(queryTags, [tagValues], (err) => {
                if (err) console.error(err);
                res.redirect('/');
            });
        } else {
            res.redirect('/');
        }
    });
});

app.listen(PORT, () => {
    console.log(`Serveur démarré sur le port ${PORT}`);
});
