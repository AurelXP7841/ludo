# Suivi du projet

## État (22/12/2026)
- Chapitre 1 écrit (v0.1). **Jamais exécuté** : seule la syntaxe GDScript a été vérifiée (gdparse). Premier vrai test : GitHub Actions.
- Sons : liste dans SONS.md, fichiers à déposer par l'auteur. Aucun n'a été écouté.

## À faire
- Lire le résultat de la compilation et `test.log`, corriger.
- Régler lumières, placements et volumes d'après les retours.
- Remplacer les formes simples par des modèles CC0 (Kenney, Quaternius).
- Chapitre 2 : seulement après accord.

## Décisions
- Godot 4.8 ; dialogues et sons décrits dans `data/`.
- Ajouts hors histoire (à valider) : « Ludo ! On mange, descends ! », répliques du repas, pensées devant les objets, réponse sur l'étagère.
- La sœur reste à l'écart, sans violence.
- Le test automatique n'empêche pas la publication ; une erreur de script, si.

## Organisation
- `scripts/systemes` réglages, sauvegarde, sons, cinématiques · `scripts/joueur` · `scripts/ui` · `scripts/monde` · `scripts/chapitres`
- Nouveau chapitre : un script + un JSON, puis l'ajouter dans `data/chapitres.json`.
