# Suivi du projet

## État (22/12/2026)
- Chapitre 1 écrit (v0.1). **Jamais exécuté** : seule la syntaxe GDScript a été vérifiée (gdparse). Premier vrai test : GitHub Actions.
- Sons : liste dans SONS.md, fichiers à déposer par l'auteur. Aucun n'a été écouté.

## À faire
- Lire le résultat de la compilation et `test.log`, corriger.
- Régler lumières, placements et volumes d'après les retours.
- Remplacer les formes simples par des modèles CC0 (Kenney, Quaternius).
- Chapitre 2 (v0.2) : fait, à essayer par l’auteur.
- Chapitre 3 : seulement après accord.

## Décisions
- Godot 4.8 ; dialogues et sons décrits dans `data/`.
- Ajouts hors histoire (à valider) : « Ludo ! On mange, descends ! », répliques du repas, pensées devant les objets, réponse sur l'étagère.
- La sœur reste à l'écart, sans violence.
- Le test automatique n'empêche pas la publication ; une erreur de script, si.

## Organisation
- `scripts/systemes` réglages, sauvegarde, sons, cinématiques · `scripts/joueur` · `scripts/ui` · `scripts/monde` · `scripts/chapitres`
- Nouveau chapitre : un script + un JSON, puis l'ajouter dans `data/chapitres.json`.

## Chapitre 2 (22/12/2026)
- Joué en entier par le robot sous Godot 4.8 (sans écran) : réussi. Images contrôlées avec le rendu « Compatibility », pas Forward+. Aucun son écouté.
- Ajouts hors histoire (à valider) : répliques au retour des appareils, quatre cachettes avec 40 s (la mère en contrôle deux au hasard), ponçage, réplique du collègue.
- Robot du chapitre 1 corrigé (il visait un point après le déclenchement de la scène).
- Le dépôt reçu n’avait pas les personnages lisses ni les portes du couloir cités dans le document de reprise : à vérifier avec l’auteur.

## Chapitre 3 (23/12/2026)
- Écrit (v0.3) ; pas encore essayé par l’auteur. Images non contrôlées, aucun son écouté.
- Ajouts hors histoire (à valider) : photo regardée d’abord dans la chambre, pensées de Ludo, poings à maintenir puis relâcher, la sœur qui suit dans l’escalier.
- Corrigé au chapitre 2 : les sons « papier_brule » et « vis » s’arrêtent avec leur scène.
- Chapitre 4 : seulement après accord.

## Chapitre 4 (23/12/2026)
- L’auteur a validé le chapitre 3.
- Chapitre 4 écrit (v0.4), pas encore essayé par l’auteur, images non contrôlées.
- Ajouts hors histoire (à valider) : « Assis » à maintenir la première fois puis immédiat à la fin, pensées de Ludo à la première personne, assiette à côté de la gamelle.
- Chapitre 5 : seulement après accord.

## Chapitre 5 (23/12/2026)
- Écrit (v0.5), pas encore essayé par l’auteur, images non contrôlées.
- Ajouts hors histoire (à valider) : messages tapés en maintenant E, nom du salon « Le terrier », intrusion en plan de caméra, mesures en cartons, « lever les yeux » à maintenir.
- Corrigé : sons du chapitre 4 sans champ « boucle » (ils ne se jouaient pas).
- Chapitre 6 : seulement après accord.
