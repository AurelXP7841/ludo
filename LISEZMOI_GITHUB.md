# Envoyer le projet sur GitHub

1. Sur github.com : « New repository », nom `ludo`, puis « Create repository ».
2. Sur la page vide, cliquez sur « uploading an existing file ».
3. Décompressez le zip. Ouvrez le dossier `ludo`, sélectionnez tout son **contenu** et glissez-le dans la page. « Commit changes ».
4. Vérifiez que `.github/workflows/build.yml` est présent. Sinon : « Add file → Create new file », tapez comme nom `.github/workflows/build.yml`, collez le contenu du fichier, « Commit changes ».
5. Onglet « Actions » : la compilation « Compiler Ludo » démarre (quelques minutes).
6. Coche verte : le jeu est dans « Releases ». Croix rouge : ouvrez-la et copiez-moi le texte de l'étape en rouge.

Ajouter des sons plus tard : ouvrez le dossier `assets/audio`, « Add file → Upload files », déposez les MP3, « Commit changes ». La compilation repart toute seule.
