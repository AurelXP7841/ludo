==================================================================
LUDO — DOCUMENT DE REPRISE POUR UNE IA
==================================================================
Lis TOUT ce fichier avant de toucher au code. Ensuite lis SUIVI.md,
puis demande à l'auteur où il en est. Parle-lui en français, simplement
(il n'est pas développeur). Le cahier des charges complet est en
partie 4, l'histoire complète en partie 5.

------------------------------------------------------------------
1. LE PROJET
------------------------------------------------------------------
Jeu narratif à la première personne, Godot 4.8, GDScript, PC Windows,
clavier AZERTY, français sous-titré. 27 chapitres, livrés UN PAR UN.
Ne pas commencer le chapitre suivant sans l'accord de l'auteur.
L'auteur envoie le projet sur GitHub par le navigateur ;
.github/workflows/build.yml teste, exporte et publie une Release.
Version dans VERSION : 0.N = chapitre N. Mettre aussi à jour
NOTES_VERSION.md, SUIVI.md, SONS.md, CREDITS.md et ce fichier.
Le chapitre 1 (v0.1) a été essayé par l'auteur : « tout marche ».

------------------------------------------------------------------
2. ARCHITECTURE
------------------------------------------------------------------
scenes/principal.tscn + scripts/principal.gd : menus, pause, chargement.
scripts/systemes/reglages.gd (autoload Reglages) : options, touches
  PHYSIQUES, sauvegarde (user://ludo.cfg : chapitre + étape).
scripts/systemes/sons.gd (autoload Sons) : sons décrits dans
  data/audio.json, fichiers dans assets/audio/. Fichier absent = listé
  dans le menu, jamais de plantage. AUCUN son synthétisé.
scripts/systemes/cinematique.gd : caméra animée (AnimationPlayer).
scripts/joueur/ : déplacement, visée, Interactible.
scripts/ui/ : interface (sous-titres, choix, fondus, filtre insultes),
  menus, dessin (relier les points), ecriture (maintenir E).
scripts/monde/ : formes.gd, personnage.gd, maison.gd, jardin.gd,
  atelier.gd. Décor construit par code.
scripts/chapitres/ : chapitre_NN.gd (chacun a ses fonctions communes,
  il n'existe pas de chapitre_base.gd). Textes dans data/chapitre_NN.json.
data/chapitres.json : liste des chapitres (script vide = « bientôt »).
tests/ : robot qui joue les chapitres sans écran (lancé par GitHub).

AJOUTER UN CHAPITRE : data/chapitre_NN.json, chapitre_NN.gd (extends
Node3D, signal termine, variables etape_depart et etat), ligne dans
chapitres.json, sons dans audio.json + SONS.md, VERSION, test.
À la fin d'un chapitre : Reglages.sauver_partie(N+1, "debut").

------------------------------------------------------------------
3. ÉTAPES JUSQU'AU JEU FINAL
------------------------------------------------------------------
Chaque chapitre : liste des sons EN PREMIER (liens vérifiés, jamais
inventés), puis code, test, zip du projet, puis attendre l'accord.
L'histoire (partie 5) fait foi pour les événements et dialogues.

ACTE 1 — La maison (maison de plus en plus froide)
 [x] 1  L'annonce : dessin, repas, annonce, téléphone, carnet.
 [x] 2  Champ de bataille silencieux : cachettes, inspection, carnet
        brûlé, atelier, fouille du père, la sœur, ticket. LIVRÉ (v0.2),
        pas encore essayé par l'auteur.
 [x] 3  (LIVRÉ v0.3, à essayer) Mille deux cents euros : salon, photo du costume sur le
        téléphone, dispute, la sœur propose Inès.
 [x] 4  (LIVRÉ v0.4, à essayer) La gamelle : ordres obéir/attendre/résister + jauge de volonté
        (change pensées et couleurs, pas les événements), paiement
        refusé à l'atelier (cinématique/ordinateur).
 [x] 5  (LIVRÉ v0.5, à essayer) Le serveur : ordinateur utilisable, Discord à choix (Kaï,
        Mélanie), la mère découvre, nouvelles règles.
ACTE 2 — Le perron
 [ ] 6  Coups de balai (cinématique), « ARRÊTEZ ! ».
 [ ] 7  Police, arrestation, ambulance.
 [ ] 8  Commissariat (témoignage jouable), tribunal, verdict.
 [ ] 9  Appartement de Brume, vie libre, judas, poignée.
ACTE 3 — La forêt (bleu nuit, poêle orange, ombres dures)
 [ ] 10 Gaz, camionnette, fente dans le carton.
 [ ] 11 Chalet, pistolet, webcam ; route du père (cinématique).
 [ ] 12 Costumes cousus (cinématique) ; mécanique « dans le costume » :
        museau au bord de l'écran, champ réduit, respiration, son
        étouffé, chaleur, pattes (interactions maladroites).
 [ ] 13 Accident du père (cinématique), hôpital.
 [ ] 14 Enfiler le renard, refuser l'ordre, message secret, webcam.
 [ ] 15 Intervention des gendarmes.
ACTE 4 — La seconde peau (blanc clinique)
 [ ] 16 Respirer (mini-jeu).  [ ] 17 Retour du père.
 [ ] 18 Une deuxième peau, apprendre les gestes.
 [ ] 19 La vidéo.            [ ] 20 Les années, les sourires.
 [ ] 21 Parloir.             [ ] 22 La couturière.
 [ ] 23 Capteurs : touches oreilles et queue, les PNJ réagissent.
ACTE 5 — Ceux qui l'aiment (gris d'hiver)
 [ ] 24 Blouse grise, quadsuits.
 [ ] 25 Laboratoire : caméra basse, quatre pattes, portes au museau,
        dessin avec le crayon dans la gueule.
 [ ] 26 L'impasse.
 [ ] 27 Dernier parloir : réplique de Ludo, le sourire de la mère
        s'efface. Puis : remplacer les formes par des modèles CC0,
        équilibrage, passage complet des sons.

POINTS APPRIS
 - ATTENTION (22/12/2026) : le zip GitHub reçu avait personnage.gd en
   boîtes et aucune porte dans le couloir. La version « lisse » citée
   plus bas n'y est pas : demander à l'auteur avant de toucher à
   personnage.gd ou maison.gd.
 - Godot 4.8 s'installe depuis GitHub (godot-builds) et lance les tests
   avec --headless. Captures possibles avec xvfb et --rendering-driver
   opengl3.
 - Quand une scène bloque le joueur à un seuil, le robot ne doit pas
   viser un point situé au-delà.
 - L'auteur voulait des personnages moins « Minecraft » (fait : maillages
   lisses dans personnage.gd) et des portes dans le couloir avec message.
 - Ne jamais affirmer qu'une chose marche sans l'avoir vérifiée.
 - GDScript : éviter « := » sur une valeur Variant ; « trait » est réservé.
 - Scènes dures : toujours proposer le résumé (option passer_scenes).
 - La petite sœur est une enfant : jamais dans les violences physiques.
   Aucun contenu sexuel.

------------------------------------------------------------------
4. CAHIER DES CHARGES (texte original de l’auteur)
------------------------------------------------------------------

# Mission : développer « Ludo », un jeu narratif à la première personne

Tu es le développeur principal de ce jeu. Je joins l'histoire complète (`Ludo (export).md`). Elle est la référence pour les événements, les personnages et les dialogues. En cas de doute entre ce prompt et l'histoire, l'histoire gagne. Parle-moi en français, simplement : je ne suis pas forcément développeur.

## 1. Le jeu
- **Genre :** drame psychologique narratif, avec des passages d'infiltration, d'évasion et d'horreur corporelle sans gore.
- **Vue :** première personne, on incarne Ludo (19 ans au début).
- **Moteur :** Godot 4.8, GDScript.
- **Plateforme :** PC Windows uniquement, pas de version téléphone pour l'instant.
- **Clavier :** AZERTY (voir section 6).
- **Langue :** français. Dialogues en texte sous-titré, sans voix pour l'instant.
- **Ton :** adulte et dur (maltraitance, violences, séquestration). Aucun contenu sexuel. La petite sœur est une enfant : jamais mise en scène dans les violences physiques.
- **Options :** avertissement de contenu au lancement, filtre des insultes, possibilité de passer les scènes éprouvantes avec un résumé.

## 2. Style visuel
Low poly stylisé, avec un soin particulier pour la lumière, le brouillard, les couleurs et le son. Chaque lieu a sa palette :
- maison : chaude au début, de plus en plus froide et étouffante ;
- atelier de menuiserie : bois, lumière dorée, refuge ;
- chalet : bleu nuit, poêle orange, ombres dures ;
- centre spécialisé et laboratoire : blanc clinique ;
- fin : lumière grise d'hiver.

## 2 bis. Ambiance sonore : LA PRIORITÉ n°1
Sans un bon son, le jeu est nul et ennuyeux. Un chapitre n'est pas terminé tant que son ambiance sonore n'y est pas.
- **Pas de sons « maison »** : aucun son synthétisé, généré par code ou bricolé, même en attendant. Uniquement de vrais enregistrements et de vraies musiques.
- Pour chaque lieu et chaque scène : ambiance de fond, musique, bruits de pas selon le sol, portes, objets, crayon sur papier, feu, pluie, respiration, cris étouffés, etc. Mixage soigné, fondus, son 3D, réverbération, volumes réglables.
- **Trouve les sons toi-même** par recherche web. Télécharge-les si tu peux. Si tu ne peux pas, donne-moi un tableau : nom exact du fichier attendu, description, moment dans le jeu, **lien direct vérifié** vers la page du son, licence. N'invente jamais un lien.
- Je téléchargerai les MP3 à partir de tes liens. Fais simple : je les dépose avec le nom demandé dans `assets/audio/` (ou je te les envoie ici), et le jeu les prend automatiquement à la compilation suivante. Un fichier manquant ne doit pas faire planter le jeu : signale-le dans une liste.
- Préfère les sources gratuites et réutilisables (Pixabay, Freesound en CC0, Kenney, Sonniss). Vérifie la licence de chaque son et note-la dans `CREDITS.md`.
- Pour chaque chapitre, donne la liste des sons **en premier**, pour que je les récupère pendant que tu codes.

## 3. Mécaniques principales
- **Explorer et interagir** (portes, objets, lire, ramasser).
- **Dessiner et cacher :** choisir des cachettes pour les carnets avant l'inspection de la mère (rondes, temps limité). Les dessins trouvés sont brûlés. La progression ne doit jamais se bloquer.
- **Ordres (« Assis », « Couché ») :** choix obéir / attendre / résister, avec une jauge de volonté. Cette jauge change les pensées de Ludo et les couleurs, pas les grands événements.
- **Discord :** ordinateur utilisable dans le jeu, messages à choix.
- **Dans le costume :** museau visible au bord de l'écran, champ de vision réduit, respiration, son étouffé, chaleur qui monte, pattes à la place des mains (interactions maladroites).
- **Capteurs :** touches pour les oreilles et la queue, seul moyen d'exprimer une émotion. Des personnages y réagissent.
- **Quadsuit :** caméra basse, déplacement à quatre pattes, portes ouvertes au museau, dessin avec le crayon dans la gueule.

## 4. Découpage
| Acte | Chapitres | Lieux | Jouable | Cinématiques |
|---|---|---|---|---|
| 1. La maison | 1 à 5 | Salon, cuisine, chambre, atelier | Annonce, cachettes, ordres, Discord | Carnet brûlé, paiement refusé |
| 2. Le perron | 6 à 9 | Entrée, commissariat, tribunal, appartement de Brume | Témoignage, vie libre | Coups de balai, arrestation, verdict, judas |
| 3. La forêt | 10 à 15 | Camionnette, chalet | Fente dans le carton, message secret, webcam | Gaz, couture des costumes, accident du père, intervention |
| 4. La seconde peau | 16 à 23 | Centre, maison, parloir, atelier de couture | Respirer, apprendre les gestes, vidéo | Retour du père, années qui passent |
| 5. Ceux qui l'aiment | 24 à 27 | Maison, laboratoire, impasse, parloir | Déplacement à quatre pattes, dernier face-à-face | L'homme en blouse grise, fin |

Les scènes sans Ludo (route et accident du père) sont des cinématiques. La fin suit l'histoire : la réplique de Ludo au parloir, puis le sourire de la mère qui s'efface.

## 5. Personnages
Ludo (renard roux), la mère, le père, la petite sœur, Kaï (loup gris), Mélanie (lapine rose), Brume (panda géant), le brigadier, la policière, la procureure, l'officier, les médecins et techniciens, la couturière, l'homme en blouse grise, les voisins.

## 6. Technique
- Projet propre : `scenes/`, `scripts/`, `data/`, `assets/`, `addons/`.
- Dialogues et chapitres dans des fichiers de données (JSON), pas dans le code.
- Systèmes réutilisables : joueur, interaction, dialogues, objectifs, cinématiques (AnimationPlayer + caméras), sauvegarde, menus.
- **Commandes AZERTY :** Z Q S D pour se déplacer, E pour interagir, Maj pour courir, Ctrl pour s'accroupir, Espace pour passer un dialogue, Échap pour le menu, souris pour regarder. Utilise les codes de touches **physiques** dans l'InputMap et affiche les lettres réelles du clavier du joueur. Touches reconfigurables.
- Rendu Forward+ pour de belles lumières, avec un réglage de qualité (bas, moyen, élevé).
- Commence avec des formes simples générées par toi. Remplace-les ensuite par des ressources libres (CC0 de préférence : Kenney, Quaternius, Poly Haven). Si tu ne peux pas les télécharger, donne-moi la liste et les liens exacts. Tiens un fichier `CREDITS.md`.

## 7. Plan : un chapitre à la fois
- **Étape 1 :** mettre en place le projet, GitHub Actions et le chapitre 1 complet et jouable (déplacement, interaction, dialogues, menu, sauvegarde ; dessiner dans la chambre, repas, annonce, montée dans la chambre, ligne écrite dans le carnet).
- **Ensuite :** un chapitre par étape, dans l'ordre, jusqu'au 27. Chaque version contient les chapitres précédents, avec un menu de sélection.
- Ne commence pas le chapitre suivant sans mon accord.

## 8. GitHub, compilation et Releases
- **Il y a de fortes chances que GitHub ne soit pas connecté.** Vérifie dès le début. Dans ce cas, ne bloque pas : fournis-moi à chaque chapitre un **zip** du projet complet (workflow inclus) et les étapes simples pour l'envoyer depuis le site de GitHub. Vérifie que le dossier caché `.github` est bien arrivé ; sinon, fais-moi créer le fichier avec « Add file → Create new file ».
- Si le projet dépasse les limites de l'envoi par le navigateur (nombre ou taille des fichiers), explique-moi comment utiliser GitHub Desktop.
- Crée `.github/workflows/build.yml` qui télécharge Godot 4.8 et ses modèles d'export, vérifie le projet, exporte pour Windows et **publie une Release** (`permissions: contents: write`). La version vient d'un fichier `VERSION` (chapitre 1 = v0.1) et le workflow crée le tag.
- Chaque Release contient `Ludo-chapitre-N-windows.zip` avec le `.exe` et tout ce qu'il faut pour jouer après décompression, sans rien installer. Notes : nouveautés, commandes, quoi tester.
- Après chaque envoi, vérifie que le workflow a réussi et que le zip est dans la Release. Sinon, lis les erreurs et corrige. Si tu ne peux pas le vérifier, dis-le et demande-moi le journal d'erreur.
- À chaque chapitre, donne-moi aussi un zip du code source dans la conversation.

## 9. Règles de travail
- **Teste avant d'envoyer :** essaie d'installer Godot 4.8 dans ton espace de travail (depuis GitHub) et lance le projet sans affichage. N'affirme jamais qu'une chose fonctionne sans l'avoir vérifiée.
- Vérifie la documentation pour les fonctions récentes de Godot.
- Tiens un `SUIVI.md` dans le dépôt (fait, reste à faire, décisions) pour reprendre dans une nouvelle conversation.
- Sois économe : ne réaffiche pas le code dans la discussion, modifie seulement ce qui doit l'être.

## 10. Pour commencer
Lis l'histoire. Pose-moi au maximum 4 questions, seulement si elles changent le travail (mon PC, le style, la durée, le nom de mon dépôt GitHub). Sans réponse, garde les choix ci-dessus. Puis donne-moi la liste des sons du chapitre 1 avec leurs liens, et réalise l'étape 1.


------------------------------------------------------------------
5. L’HISTOIRE COMPLÈTE
------------------------------------------------------------------

# Ludo

*Version remaniée : mise en forme, chapitres, et corrections des incohérences entre les extraits.*

---

## 1. L’annonce

Ludo avait gardé son secret pendant des mois. Il l’avait répété devant le miroir, dans le bus, en ponçant des planches à l’atelier. Et puis un dimanche, il a réuni toute sa famille autour de la grande table.

« J’ai quelque chose à vous annoncer. Je suis furry. »

Sa mère s’est levée si brusquement que sa chaise a valsé contre le mur. Son père a abattu le poing sur la table, et les tasses ont tressauté.

« Furry ?! a hurlé sa mère. Ces tarés qui se reniflent le cul comme des clébards ? Putain de merde, neuf mois à te porter pour chier une raclure pareille ! »

« Non, maman, ce n’est pas la même chose, laisse-moi t’expliquer… »

« Ta gueule ! Ferme ta putain de gueule, espèce de sac à merde ! Chaque mot qui en sort me donne envie de gerber ! »

« Espèce de petite merde, tu nous fais honte ! a rugi son père. Après tout ce qu’on a fait pour toi, tu nous chies à la gueule comme ça, sale ingrat ? »

Dans un coin, sa petite sœur s’était recroquevillée contre le mur, les mains sur les oreilles.

« Ton téléphone ! Ton ordinateur ! Tout de suite, pauvre sous-merde ! Et tes dessins de tordu, tes chiffons, tout ça finit à la poubelle ! »

Ludo n’a pas crié. Il a posé son téléphone sur la table, très lentement, comme un objet fragile, et il a murmuré :

« Vous êtes de sacrés connards. Vous ne m’avez même pas laissé finir une putain de phrase. »

Personne n’a répondu. Il est monté dans sa chambre sans allumer la lumière. À tâtons, il a retrouvé au fond d’un tiroir un vieux carnet et un bout de mine, et il a écrit une seule ligne :

*« Ils ont confisqué mes affaires. Pas ce que je suis. »*

---

## 2. Un champ de bataille silencieux

Une semaine plus tard, ses parents lui ont rendu son téléphone et son ordinateur, vidés de ses dessins, avec une menace : à la moindre « bêtise », ils reprendraient tout. La maison est alors devenue un champ de bataille silencieux.

Ludo dessinait la nuit, sous sa couette, à la lueur d’une lampe de poche. Il cachait ses feuilles dans la doublure de son sac, derrière le tiroir à chaussettes, sous une latte du parquet. Chaque matin, sa mère inspectait la chambre avec la minutie d’une douanière.

Elle a trouvé le premier carnet un mardi, au fond d’un sac de sport. Son père l’a emporté dans le jardin sans un mot. Depuis sa fenêtre, Ludo a regardé les pages se tordre dans le vieux bidon rouillé, près du cabanon. L’odeur du papier brûlé a flotté jusqu’au soir.

Le lendemain, il dessinait sur du papier kraft chipé à l’atelier. Les croquis voyageaient dans ses chaussettes, sous son pull, dans la couture décousue de sa veste. En fouillant son manteau, sa mère a déniché un renard au crayon. Elle l’a déchiré en petits morceaux, qu’elle a brûlés un à un au-dessus de l’évier avec le briquet de la gazinière.

Ludo n’a pas abandonné. Il dessinait sur ses avant-bras au stylo-bille, dans les marges de ses plans de menuiserie, au dos des tickets de caisse. Un collègue lui a prêté un vieux calepin, qu’il a caché à l’atelier, au fond d’un pot de vis, là où personne de sa famille ne mettrait jamais les pieds.

Un soir, son père a retourné toute la chambre, vidé les placards, soulevé le matelas. Rien. Il est resté planté au milieu du désordre, essoufflé, face à un fils qui le regardait sans bouger.

« Tu me prends pour un con, petit fumier ? »

« Non, papa. Je te prends pour un gros con qui cherche au mauvais endroit. »

Plus tard, dans la pénombre du couloir, sa petite sœur l’a croisé en lui frôlant la main. Quand elle s’est éloignée, il avait dans sa poche un crayon et trois feuilles pliées.

Cette nuit-là, il a écrit en tout petit, au dos d’un ticket :

*« Ils brûlent le papier. Mais le renard, lui, ne tient pas dans une cheminée. »*

---

## 3. Mille deux cents euros

Ce n’était pas de la haine. C’était presque pire : ils ne comprenaient pas, et ils ne voulaient pas comprendre.

Ludo a pourtant fini par remettre le sujet sur la table du salon, son téléphone à la main, une photo de fursuit à l’écran.

« Voilà ce que je voudrais acheter. Un costume de renard, fait sur mesure. Ça coûte mille deux cents euros, mais j’ai de quoi le payer avec mon salaire d’apprenti. »

Sa mère a regardé l’écran, puis son fils, puis de nouveau l’écran, comme si elle cherchait la blague.

« Mais t’es taré jusqu’à l’os, ma parole. T’as de la merde à la place du cerveau. »

« Maman, laisse-moi expliquer, c’est un loisir comme… »

« On a pondu un cinglé, a-t-elle craché à son mari. Tu entends ça ? Dix-neuf ans à lui torcher le cul, pour que ce connard s’en colle un en fourrure avec une queue au bout. Le plus gros gâchis de ma vie, il est là, debout devant moi. »

Son père s’est passé la main sur le visage, plus épuisé que furieux.

« Mille deux cents euros pour une peau de bête. Des branleurs sur Internet t’ont retourné le crâne, pauvre crétin. Tu étais normal avant, Ludo. Qu’est-ce qu’ils t’ont fait, ces gens ? »

« Personne ne m’a rien fait, bordel ! J’ai dix-neuf ans, c’est mon fric, c’est ma vie, alors lâchez-moi, merde ! »

« Ta vie ? Regarde-toi ! »

Sa mère a reculé d’un pas, comme devant un inconnu inquiétant.

« T’es détraqué. Une erreur, une chiure. Si j’avais su quelle merde allait sortir de mon ventre, jamais je ne t’aurais gardé. »

Le mot est resté suspendu dans la pièce. Ludo a serré les poings, puis les a relâchés.

« Vous me regardez comme si j’étais malade. Je suis exactement le même qu’hier. La seule différence, c’est que maintenant, vous savez. »

« Justement, a murmuré son père. On aurait préféré ne jamais savoir qu’on avait élevé une merde pareille. »

Ludo a rangé son téléphone. Il n’a claqué aucune porte. Il a seulement dit, très calmement :

« Je commanderai ce costume. Que vous soyez d’accord ou pas. »

« Pas ici ! a crié sa mère. Ta saloperie de costume ne passera jamais ma porte, et si tu continues, toi non plus ! »

Adossée au chambranle, la petite sœur n’a rien dit. Mais elle l’a suivi dans l’escalier et, arrivée sur le palier, elle lui a soufflé :

« Tu peux le faire livrer chez mon amie Inès, si tu veux. »

---

## 4. La gamelle

Ce soir-là, quelque chose a basculé dans la maison. Sa mère a posé une gamelle d’eau par terre, au milieu de la cuisine, à côté du frigo.

« Tu veux être un clebs ? Alors lape ta flotte par terre, sale raclure. Une chaise, c’est pour les êtres humains, et toi, t’es qu’une merde à quatre pattes. »

Son père a claqué des doigts.

« Assis, sale clébard. »

Ludo a hésité une seconde, une seule. Puis il s’est assis sur le carrelage froid, les genoux repliés, le regard fixé sur ses mains. Quelque chose s’est serré dans sa poitrine, mais il n’a rien dit.

« Voilà. Tu vois que tu sais le faire », a lâché son père, presque surpris.

Les jours suivants, la routine s’est installée, et Ludo a cessé de résister.

- À « Couché ! », il s’allongeait sur le plaid du salon sans un mot, les yeux au plafond.
- À « Ici ! », il traversait la maison et s’arrêtait, tête basse, devant celui qui l’avait appelé.
- Son assiette l’attendait par terre, et il mangeait accroupi, sans lever les yeux.
- Quand sa mère disait « Pas le canapé », il se levait aussitôt, même au milieu d’une phrase.

À chaque ordre, une petite voix lui répétait que ce n’était pas juste. Mais il avait appris qu’obéir abrégeait la scène. Alors il obéissait, vide et docile, comme s’il avait éteint quelque chose en lui pour tenir.

Sa sœur le regardait depuis le couloir, les larmes aux yeux.

« Ludo, arrête, dis-leur non ! »

Il a tourné la tête vers elle, avec un sourire fatigué qui ne lui ressemblait pas.

« C’est plus facile comme ça. »

Sa mère y voyait la preuve que la méthode marchait.

« Regarde-le, ce pauvre con, le cul par terre. Suffisait de le dresser. Obéir comme un clébard, c’est le seul talent de cette larve. »

Mais le soir, dans sa chambre, il ressortait son carnet et dessinait un renard dans une cage ouverte, qui n’osait pas en sortir.

Un matin, à l’atelier, il a ouvert son ordinateur, rempli le formulaire et validé le paiement : mille deux cents euros, livraison chez l’amie de sa sœur. Il l’a fait sans colère, presque machinalement, comme on cède à une envie qu’on n’a plus la force de faire taire.

*« Paiement refusé. Opération non autorisée par le titulaire. »*

Il a rafraîchi la page, puis ouvert l’application de sa banque. Le plafond de sa carte était tombé à zéro. Ses parents, cotitulaires du compte depuis le début de son apprentissage, avaient été prévenus dès la première tentative.

Le soir, son père l’attendait dans la cuisine, la tablette à la main.

« Mille deux cents euros pour une peau de bête. J’ai appelé la banque, pauvre débile, le compte est bloqué pour tes conneries. Pose ton cul. Assis. »

Ludo s’est assis aussitôt, sans protester.

« Bon garçon », a dit son père.

Ces deux mots l’ont transpercé plus qu’une gifle. Il a baissé la tête pour qu’on ne voie pas ses yeux, et dans le silence de la cuisine, il a pensé sans le dire :

*Jusqu’où est-ce que je vais les laisser faire ?*

---

## 5. Le serveur

Les semaines suivantes, il a continué d’obéir, mécaniquement. Il s’asseyait quand on le lui ordonnait, mangeait par terre, baissait la tête. Mais la nuit, sous la couette, quelque chose recommençait à bouger.

Un soir, en cherchant des dessins de renards, il est tombé sur un serveur Discord de furries. Il est resté une heure devant l’écran, à lire sans oser écrire. Puis il a tapé, lettre après lettre :

« Salut. Je ne sais pas trop comment dire ça, mais je crois que j’ai besoin d’aide. »

Les réponses sont arrivées en quelques minutes. Un certain Kaï, 24 ans, lui a écrit : « Bienvenue. Tu peux tout nous dire, ici personne ne te jugera. » Alors, peu à peu, Ludo a tout raconté : la gamelle, les ordres, le carnet brûlé, le compte bloqué, le costume.

L’écran s’est rempli de messages indignés.

- « Mais c’est de la maltraitance, ça ! »
- « Ce n’est pas normal qu’on te traite comme ça, Ludo. »
- « On peut parler à tes parents, si tu veux. On leur expliquera que ce n’est pas une maladie. »
- Une modératrice, Mélanie, a ajouté : « On t’aidera à trouver les mots, et on les dira avec toi si besoin. »

Pour la première fois depuis des semaines, Ludo a senti sa gorge se desserrer. « D’accord, a-t-il répondu. Laissez-moi quelques jours pour préparer le terrain. » Il a même donné son adresse à Kaï et à Mélanie, au cas où.

Il n’en aurait pas le temps.

Un jeudi soir, sa mère est entrée dans sa chambre sans frapper, pour récupérer du linge. L’ordinateur était resté ouvert, le serveur affiché en grand. Elle a lu les pseudos, les messages, les mots « maltraitance », « parents », « costume ». Elle est restée figée, puis elle a appelé son mari d’une voix blanche.

Debout derrière l’écran, le père a tout lu à son tour. Sur son visage, l’incompréhension a laissé place à une colère sourde.

« Il raconte nos affaires à des inconnus. Des adultes, en plus. Une bande d’enfoirés qui encouragent ce petit con dans ses délires. »

Quand Ludo est rentré de l’atelier, l’ordinateur avait disparu, son téléphone aussi. Ses parents l’attendaient dans le salon, côte à côte, immobiles.

« Assis », a dit son père.

Ludo s’est assis sur le carrelage. Cette fois, il n’y avait plus le moindre calme dans la pièce.

« On t’a donné une chance de revenir à la raison, a dit sa mère, la voix tremblante. Et toi, sale petit fumier, tu es allé chialer chez tes dégénérés pour nous faire passer pour des monstres. Tu me files la gerbe. T’es une pourriture, un parasite qu’on a nourri à notre table. À partir de maintenant, c’est fini. »

Les mesures sont tombées une à une :

- Plus d’ordinateur, plus de téléphone, plus d’Internet à la maison.
- Son père le conduirait à l’atelier le matin et viendrait le chercher le soir, à l’heure exacte.
- Il mangerait seul dans la cuisine, par terre, après la famille.
- La porte de sa chambre resterait ouverte jour et nuit, et sa mère passerait vérifier toutes les heures.
- Sa petite sœur n’aurait plus le droit de lui parler.

« Et si ces gens te recontactent, a ajouté son père, on porte plainte. Ces fumiers se foutent de toi, et toi, pauvre cloche, tu ne vois rien ? »

Ludo a levé les yeux. Il n’y avait plus de docilité dans son regard, seulement une immense fatigue.

« Ils voulaient juste m’aider. »

« Assis ! » a hurlé son père, alors qu’il l’était déjà.

---

## 6. Le perron

Le samedi, Ludo n’avait toujours donné aucune nouvelle. Sur le serveur, l’inquiétude a monté d’heure en heure, et trois membres ont décidé de passer le voir. Ils filaient ensuite à une convention et avaient donc déjà enfilé leurs fursuits.

Ils ont sonné à dix-huit heures : Kaï en loup gris, Mélanie en lapine rose bonbon, Brume en panda géant. La mère a ouvert, et son visage s’est fermé avant même qu’ils aient dit un mot.

« C’est vous. La bande d’enfoirés détraqués qui a bourré le crâne creux de ce petit con. »

« Bonsoir, madame, a dit Mélanie, la voix étouffée par sa tête de lapine. On voulait seulement savoir si Ludo va bien. »

« Vous n’avez rien à savoir ! Cassez-vous, bande d’ordures ! Dégagez vos culs poilus de mon perron avant que je vous étripe comme de vieux nounours ! »

Elle a saisi le balai posé contre le mur et l’a abattu sur l’épaule de Mélanie. Le coup était sec, bien placé. Mélanie a poussé un petit cri, vacillé et s’est effondrée sur le perron, tandis que sa tête de lapine roulait sur les dalles. Kaï s’est précipité, les paumes levées :

« Madame, on ne veut aucun problème ! »

Le deuxième coup de balai l’a cueilli en pleine tête de loup, et il s’est écroulé à son tour.

Le père a déboulé et enfoncé son poing dans le ventre de Brume. Le panda géant s’est plié en deux, a titubé, posé un genou à terre, puis basculé sur le côté comme une grosse peluche. Les trois visiteurs gisaient sur le perron, sans connaissance.

Il y a eu un silence. Puis la mère a regardé son mari, et un éclat de rire lui a échappé. Le père a suivi, d’abord nerveux, puis franc.

« Regarde-les ! Un loup, une lapine et un panda, et ces trois branquignols tombent comme des merdes ! »

« Des grands cons en peluche qui viennent nous faire la leçon ! a gloussé la mère. Mais quelle bande de minables ! »

Ils riaient en se tapant sur les cuisses, la mère appuyée au chambranle. Elle a même donné un petit coup de pied dans la patte du panda. Sur le seuil de leurs maisons, les voisins ne riaient pas. Certains filmaient, d’autres échangeaient des regards gênés.

C’est alors que Ludo est apparu dans l’encadrement de la porte. Il a vu ses amis étendus sur le sol, inertes, et ses parents qui riaient au-dessus d’eux. Quelque chose s’est brisé en lui.

« ARRÊTEZ ! »

Le rire s’est éteint d’un coup.

« Fermez vos gueules, bande de salauds ! J’en ai plein le cul ! Marre de vos ordres, de vos punitions, de la gamelle, de vos carnets brûlés ! Marre que vous me traitiez comme un chien ! Et maintenant, vous frappez des gens qui sont juste venus voir si j’allais bien ! »

Il s’est agenouillé près de Brume pour vérifier son souffle, les mains tremblantes.

« Ils respirent. Heureusement. Mais si l’un d’eux avait été gravement blessé, vous auriez fait quoi, pauvres ordures, avec vos rires de hyènes ? »

La mère a ouvert la bouche, mais rien n’en est sorti. Le père a baissé les yeux vers son poing, comme s’il le découvrait. Au loin, une sirène commençait à monter.

---

## 7. La police

Deux voitures se sont arrêtées devant la maison, et quatre agents en sont sortis. Au pied du perron, ils se sont immobilisés : un loup gris, une lapine rose et un panda géant étendus par terre, un garçon à genoux auprès d’eux, et deux adultes debout, dont une femme qui tenait encore un balai.

« Police. Que s’est-il passé ici ? »

La mère a pointé son balai vers les trois silhouettes.

« Ce sont des animaux ! Ces saloperies sont venues chez nous, elles ont voulu nous attaquer ! On s’est défendus ! »

Le brigadier, un homme d’une cinquantaine d’années, a haussé un sourcil.

« Des animaux ? »

« Oui, des bêtes, des choses qui se prennent pour des animaux ! Ce ne sont pas de vraies personnes, regardez-les ! Vous ne pouvez pas nous reprocher de nous être défendus contre ça ! »

« Des enfoirés déguisés qui rôdent autour de notre fils ! a renchéri le père. C’est eux qu’il faut embarquer, pas nous ! »

Sans répondre, le brigadier s’est accroupi près de Brume, a posé deux doigts sur son cou, puis a levé les yeux vers ses collègues.

« Pouls régulier. Appelez une ambulance, par précaution. »

Il s’est redressé, très calme, face à la mère.

« Madame, sous ces costumes, il y a trois adultes. Des êtres humains, comme vous et moi. Et vous les avez frappés à coups de balai et de poing alors qu’ils se tenaient sur votre perron, sans arme. »

« Mais… »

« Non, madame. Ce n’est pas normal. Et ce n’est pas de la défense. »

Le balai lui a glissé des mains et a rebondi sur les dalles. Elle a cherché un appui du regard, vers son mari, vers les voisins, vers son fils. Personne n’a bougé. Plusieurs voisins, le téléphone toujours à la main, ont même hoché la tête.

Le père a tenté une dernière fois :

« Vous n’avez pas le droit, bordel ! On est chez nous ! »

« Vous êtes chez vous, monsieur, et c’est bien pour ça qu’on va reprendre tout ça en détail au commissariat. Violences volontaires sur trois personnes. Et d’après ce que j’entends, il y a peut-être d’autres choses à examiner dans cette maison. »

Puis il s’est tourné vers Ludo, resté à genoux.

« Jeune homme, est-ce que tu as quelque chose à ajouter ? »

Ludo a levé les yeux. Pour la première fois depuis des semaines, il n’a pas baissé la tête.

« Oui. Beaucoup de choses. »

Les menottes ont claqué sous les cris de la mère, qui répétait en boucle : « Ce sont des animaux ! Des animaux ! » Le père s’était tu, le visage gris. On les a fait monter dans le fourgon, l’un après l’autre, sous le regard muet du quartier.

Dans l’ambulance, Mélanie a ouvert les yeux la première. Elle a vu le plafond blanc, puis sa tête de lapine posée sur sa poitrine, et elle a murmuré, la voix pâteuse :

« J’ai raté quelque chose ? »

Assis à côté d’elle, Ludo a esquissé un sourire fatigué.

« Un peu, oui. »

---

## 8. Le commissariat et le tribunal

Le commissariat sentait le café froid et le papier chauffé par les lampes. Les parents avaient été séparés, chacun dans une pièce. Ludo, lui, a parlé pendant près de deux heures : la gamelle, les ordres, le carnet brûlé, les mille deux cents euros bloqués. La policière tapait sans l’interrompre. À la fin, elle a seulement levé les yeux et murmuré : « Merci d’avoir parlé. »

Dans la salle d’audition voisine, la mère s’emportait.

« Ce sont des animaux ! Ces ordures ont mis le grappin sur mon fils ! Ce débile n’est même pas foutu de se torcher tout seul, il ne sait pas ce qu’il fait ! »

« Madame, votre fils a dix-neuf ans, a répondu l’officier d’une voix posée. Il est majeur. »

« Je m’en fous ! C’est moi qui l’ai fabriqué, ce crétin ! Chez moi, je décide, et vous, allez vous faire foutre ! »

« Non. Un adulte n’appartient pas à ses parents. Il a le droit de choisir ses loisirs, ses fréquentations, sa façon de vivre et ce qu’il fait de son argent. Vous n’aviez aucun droit de lui prendre son téléphone, de bloquer sa carte ou de lui imposer tout ça. »

« Je l’ai fait pour le protéger ! »

« Protéger un adulte, madame, ce n’est pas le faire manger par terre. »

Elle a frappé la table du plat de la main. L’officier n’a pas cillé.

« Les trois personnes que vous avez frappées sont adultes, elles aussi, avec un emploi et un casier vierge. Il y a des témoins, des vidéos, et un fils majeur qui porte plainte. »

De l’autre côté du couloir, le père ne disait presque plus rien. Son avocat commis d’office lui avait glissé qu’il valait mieux se taire. Quand l’inspectrice a répété : « Votre fils est majeur, monsieur, vous n’aviez aucun pouvoir de décision sur sa vie », il a seulement fixé le mur.

Le procès s’est tenu quelques semaines plus tard, dans une salle pleine. Kaï, Mélanie et Brume étaient venus en tenue de ville, sans la moindre fourrure, et c’était étrange de les voir ainsi, visages nus, parfaitement ordinaires. Au fond, Ludo serrait ses mains entre ses genoux.

La procureure a énuméré les faits : violences volontaires en réunion sur trois personnes, avec arme par destination, à savoir un balai. Puis les traitements dégradants infligés à un fils majeur, la confiscation de ses moyens de communication, le blocage de ses ressources. La défense a plaidé l’inquiétude d’une famille. La réplique a claqué :

« Un parent inquiet parle avec son enfant, madame. Il ne dresse pas un adulte de dix-neuf ans. »

Les vidéos des voisins ont défilé sur l’écran. Quand on a vu le père frapper le panda, qui n’avait pas levé la main, un murmure a parcouru la salle.

Le verdict est tombé en fin d’après-midi :

- Dix-huit mois de prison pour chacun des deux parents, dont six mois ferme.
- Interdiction de contacter les trois victimes pendant toute la durée de la peine.
- Suivi socio-éducatif obligatoire pour la famille.
- Saisine du juge des enfants pour la petite sœur, confiée en attendant à une tante.

La mère a gardé la tête haute jusqu’au bout. Puis elle a croisé le regard de son fils. Elle n’y a trouvé ni haine ni triomphe, seulement une immense fatigue, et c’est elle qui a baissé les yeux la première.

Dehors, sur les marches du palais de justice, Mélanie a pris Ludo par l’épaule.

« Alors, ça va ? »

Il a haussé les épaules, un petit sourire au coin des lèvres.

« Je crois que oui. C’est la première fois depuis longtemps que je respire normalement. »

Brume a sorti de son sac une petite tête de panda en peluche et l’a posée en équilibre sur le crâne de Ludo.

« Pour fêter ça. »

Ludo a éclaté de rire. Un vrai rire, cette fois.

---

## 9. Les mois d’après

Ludo a emménagé chez Brume, dans un appartement un peu bancal où la moitié des meubles étaient des cadeaux de convention. Sur une étagère, la tête de panda trônait entre deux piles de carnets. Des carnets neufs, remplis de renards et de loups, de dessins qu’il n’avait plus besoin de cacher. Chaque semaine, une lettre de sa petite sœur arrivait de chez leur tante.

Dans la cuisine, Brume avait accroché un tableau blanc. Ludo y notait ses commandes d’illustrations, ses horaires à l’atelier et, en tout petit dans un coin, une ligne qu’il n’effaçait jamais : « Fursuit : 1 200 euros, bientôt. » Chaque fin de mois, il ajoutait un trait à côté. Cet argent était bien à lui, et personne n’y toucherait.

Le soir, Mélanie et Kaï passaient souvent. On mangeait à table, sur de vraies chaises, et Ludo riait. Parfois, au milieu d’un fou rire, il s’arrêtait net, comme s’il n’en revenait pas.

Son père était sorti de prison le premier. Il lui avait écrit une lettre, que Ludo n’avait pas encore eu le courage d’ouvrir.

Puis, un matin de printemps, un autre courrier est arrivé : sa mère sortait à son tour.

Ludo a lu la lettre debout dans l’entrée. Brume s’est approché doucement.

« On peut changer la serrure, tu sais. Ou déménager. »

« Non. Je ne vais pas me cacher toute ma vie. »

Les jours suivants, il a peu parlé. Son regard revenait sans cesse vers la fenêtre.

Et un soir de pluie, trois coups ont retenti à la porte.

Ludo s’est figé. Brume a posé une main sur son épaule. Dans le judas se découpait une silhouette familière, amaigrie, perdue dans un manteau trop grand, les mains serrées devant elle.

Il a pris une grande inspiration et posé la main sur la poignée.

---

## 10. La camionnette

La porte s’est ouverte. Brume, Mélanie et Kaï, venu dîner ce soir-là, se sont rangés derrière Ludo. Sa mère se tenait sur le palier, trempée, le manteau pendant sur ses épaules maigres. Personne n’a eu le temps de dire un mot. Elle a tiré de sa poche un cylindre gris, arraché la goupille et l’a jeté à leurs pieds.

Un souffle sourd, une fumée blanche, une odeur sucrée. Ludo a juste eu le temps de voir Brume glisser le long du mur avant que le monde ne bascule.

Quand il a rouvert les yeux, la tête lourde, le sol tressautait sous lui. Il était assis à l’arrière d’une camionnette aux vitres masquées par du carton. Autour de lui, les trois autres émergeaient un à un, hagards. Et au volant, une nuque qu’il aurait reconnue entre mille.

« Maman ? »

Mélanie s’est redressée d’un coup et agrippée à la portière.

« Qu’est-ce que vous foutez ? Qu’est-ce que vous foutez, espèce de cinglée ?! »

Kaï tambourinait contre la vitre, la voix déformée par la nausée.

« Laissez-nous sortir, sale garce ! Arrêtez cette putain de bagnole, tout de suite ! »

Brume tirait la poignée de toutes ses forces. Rien. La sécurité enfant était enclenchée.

La mère n’a pas tourné la tête. Ses jointures blanchissaient sur le volant. Dans le rétroviseur, ses yeux ont croisé ceux de Ludo, et il y a vu quelque chose de nouveau : ni colère ni autorité, mais une obstination fiévreuse, presque suppliante.

« Je vous emmène là où personne ne vous retrouvera, a-t-elle dit d’une voix basse et rauque. Là où on pourra recommencer, comme avant. Je n’ai pas croupi en taule pour te laisser à ces pouilleux, petit salopard ingrat. »

« Arrête-toi, putain de tarée ! C’est fini, tes conneries ! Je suis majeur, tu ne peux pas… »

« Ferme-la. Tu es mon fils. Un fils raté, une merde, la honte de mon ventre, mais ma merde à moi. »

Par une fente du carton, Ludo a vu défiler un panneau : la frontière approchait. Brume a cherché son téléphone, la poche était vide. Celle de Kaï aussi. Mélanie a tâté ses vêtements, le visage livide.

« Elle a tout pris pendant qu’on dormait… »

Le moteur ronronnait, la route filait, et aucun d’eux ne savait dans quel pays la nuit allait finir.

---

## 11. Le chalet

La camionnette a roulé toute la nuit, puis une partie du jour, avant de quitter le goudron pour un chemin de terre mangé par les ronces. Au bout, noyé parmi les sapins, se dressait un chalet abandonné. Les volets pendaient, la mousse dévorait le toit, et l’on n’entendait que le vent dans les branches.

La mère a ouvert les portières. Ils sont descendus en titubant, et elle leur a fait franchir le seuil d’un geste sec. À l’intérieur flottait une odeur de bois humide. Il y avait une table bancale, un poêle éteint et, sur la table, un vieil ordinateur relié à un groupe électrogène qui bourdonnait dehors.

Elle a fermé la porte à clé. Puis elle a sorti un pistolet de son manteau et l’a posé à côté de l’ordinateur. Ses mains tremblaient, mais son regard était dur.

« Voilà, bande de déchets. Vous voulez tellement être des animaux ? »

Elle a tapoté l’écran.

« Eh bien, allez-y, bande de cons. Faites les animaux. Ou je vous bute. »

Un silence glacé est tombé. Brume a serré les poings, Mélanie a reculé d’un pas. Ludo, lui, a relevé la tête et regardé sa mère droit dans les yeux.

« Maman… est-ce que tu entends ce que tu dis ? »

« Je n’ai plus rien à perdre, Ludo. »

À des centaines de kilomètres de là, le père, libéré quelques semaines plus tôt, ne dormait pas. Au volant d’une voiture louée sous un faux nom, une carte dépliée sur le siège passager, il ruminait la même phrase : *« J’avais raison depuis le début. »* Sa femme avait tout gâché en partant seule, mais lui saurait remettre les choses en ordre. Il se souvenait d’un vieux chalet de famille, de l’autre côté de la frontière, et il roulait de nuit pour l’atteindre.

Il ne pensait qu’à une chose : arrêter sa femme avant qu’elle n’aille trop loin, ramener son fils à la maison, tout reprendre comme avant. Dans son esprit, il serait le héros qui sauve la famille, celui qu’on remercierait enfin d’avoir eu raison.

Dans le chalet, l’écran s’est allumé. Au-dessus, l’œil d’une webcam les fixait.

---

## 12. Les costumes

La route défilait sous les phares, étroite, bordée de sapins. Le père serrait le volant et répétait à voix basse : « J’arrive, j’arrive. » Le GPS affichait encore quarante kilomètres. Il a accéléré, convaincu d’être le seul à tout comprendre.

Dans le chalet, la mère avait ouvert de grands sacs noirs posés contre le poêle. Elle en a tiré quatre fursuits d’un réalisme troublant : un loup gris, une lapine rose, un panda géant et, qu’elle a mis un peu à l’écart, un renard roux. Les fourrures étaient soyeuses, les yeux de verre brillaient, les museaux s’articulaient. Elle les a disposés un à un sur la table, comme des offrandes.

« Enfilez-moi ces merdes. »

« Va te faire foutre, vieille harpie », a dit Brume.

« Vous vouliez jouer aux bestioles, bande de tocards ? Vous allez crever dedans s’il le faut. »

Elle a repris le pistolet. Le loup d’abord. Kaï a reculé jusqu’au mur, puis la peur l’a emporté : la fourrure lui est tombée sur les épaules, puis la tête s’est abattue sur son visage avec un bruit mou. Mélanie a protesté, Brume aussi, mais le canon a fait taire leurs refus, et chacun y est passé.

Ensuite, elle a refermé les costumes dans leur dos, point après point, avec un gros fil et une aiguille courbe, sans jamais laisser l’arme hors de portée.

Quand elle a reculé, trois silhouettes se tenaient immobiles dans la pénombre : un loup, une lapine, un panda. Kaï a tâtonné sur sa nuque, le long de son dos, sous ses bras. Rien. Brume a tiré sur sa fourrure, en vain. La voix de Mélanie est sortie, étouffée, du museau rose :

« C’est cousu… il n’y a aucune ouverture. »

La chaleur montait déjà sous les épaisseurs. Ludo, encore sans costume, s’est jeté sur Mélanie pour arracher la fourrure, mais elle résistait comme une seconde peau. Sa mère le regardait sans bouger.

« Voilà. Regarde tes copains, Ludo. Trois sacs à puces qui puent la sueur. C’est pour ces déchets que tu as chié sur ta mère, pauvre enculé d’ingrat ? »

La webcam tournait toujours. Et au loin, des phares trouaient les arbres.

---

## 13. Le virage

Entre deux virages, le père n’a pas vu le camion. Un coup de volant trop tardif, un hurlement de métal, et la voiture de location a fini sa course contre un talus, les roues en l’air. La carte s’est envolée sur le bitume.

On l’a transporté, inconscient, aux urgences d’une petite ville de la région, un collier cervical autour du cou. Depuis, il dort dans une chambre blanche, au rythme régulier des machines. Le médecin de garde a cherché son identité, mais le permis qu’il portait était faux. Personne ne sait qui il est, ni qu’il roulait vers un chalet perdu dans la forêt.

Sur la table de chevet repose le seul indice : une carte froissée, un chemin tracé au feutre rouge et, au bout, une croix.

Là-bas, parmi les sapins, les phares ne sont jamais arrivés. La mère ne sait pas pourquoi. Elle guette, sans savoir si elle espère son mari ou si elle le redoute, et cette incertitude la ronge.

---

## 14. La rébellion

Sous les fourrures cousues, la chaleur devenait suffocante. Kaï respirait par saccades derrière son museau, et personne n’osait dire à voix haute ce que tous pensaient : elle ne les laisserait jamais partir.

La mère a pris le dernier costume, le renard roux, et pointé le pistolet sur Mélanie. Ludo a compris. Il a enfilé la fourrure sans un mot. Ce renard, il en avait rêvé pendant des mois. Jamais comme ça. Elle a cousu le dos, point après point.

Puis elle s’est assise près du poêle, les yeux fixés sur les quatre silhouettes. Lentement, elle a tourné la tête vers son fils.

« Maintenant, toi aussi, tu vas obéir, sale clébard. »

Elle a claqué des doigts.

Il n’a pas bougé. Elle a répété l’ordre, plus fort. Il est resté debout, les poings serrés, sans un mot. Elle s’est levée, a fait deux pas vers lui et s’est arrêtée net. Dans les yeux de Ludo, quelque chose avait changé.

Plus tard, quand elle s’est assoupie sur sa chaise, il a rampé jusqu’à l’ordinateur. Les touches claquaient sous ses pattes, beaucoup trop fort dans le silence. Il a trouvé un réseau faible, envoyé un seul message au serveur Discord, puis décroché la webcam et l’a tournée vers le mur.

Derrière lui, les trois autres avaient compris. Brume a remué la tête, à peine. Mélanie a laissé échapper un petit bruit de gorge, comme une braise qui reprend.

Soudain, la mère a ouvert les yeux.

« Qu’est-ce que tu fous, petite ordure ? »

Au même instant, un craquement a retenti dehors, entre les sapins. Ce n’était pas le vent. Un pas, puis un autre.

Elle s’est figée. Et pour la première fois de la nuit, Ludo a souri.

---

## 15. L’intervention

La porte a cédé sous l’épaule d’un gendarme, et la mère n’a pas résisté longtemps. Le pistolet est tombé, elle a été plaquée au sol et menottée, les yeux vides, murmurant qu’on lui reprenait ses bêtes.

Dans la pièce, les quatre silhouettes de fourrure se tenaient debout, immobiles. Un gendarme s’est approché de Kaï avec des ciseaux, puis s’est arrêté net : la couture courait sous une doublure renforcée, collée à même le tissu, impossible à couper sans risquer de blesser celui qui était dessous.

« On ne peut pas les sortir d’ici. »

À l’intérieur, la chaleur devenait un étau. Kaï respirait par à-coups, Mélanie ne tenait plus debout sans appui, et le panda de Brume vacillait, une main contre le mur. Ludo, dans son renard roux, essayait de dire quelque chose, mais sa voix ne sortait qu’en souffle étouffé.

L’un des gendarmes a donné l’alerte par radio. Quelques minutes plus tard, une ambulance et un fourgon de secours sont arrivés, avec des pompiers équipés d’outils spéciaux. Ils ont examiné les costumes à la lampe, secoué la tête, et le chef a tranché.

« Pas de découpe ici, on risque de les blesser. Direction un centre spécialisé, avec le matériel qu’il faut. »

On les a installés un à un sur des brancards, la tête soutenue, un médecin leur parlant doucement pour qu’ils gardent le rythme de leur respiration. Brume a serré la main d’un secouriste. Ludo a tourné la tête une dernière fois vers le chalet, vers sa mère assise dans le fourgon, sans un mot.

Les portes de l’ambulance se sont refermées sur les quatre, et les gyrophares ont disparu entre les sapins.

---

## 16. Respirer

L’ambulance s’est arrêtée devant un bâtiment bas, aux murs blancs, éclairé comme en plein jour. Des techniciens en blouse attendaient déjà sur le seuil, avec des chariots chargés de matériel. Les quatre brancards ont été poussés à l’intérieur, l’un après l’autre, dans un couloir qui sentait le désinfectant.

Dans la salle d’intervention, l’équipe a repris les ciseaux, puis une scie à lame fine, puis un cutter chauffant. Rien n’y a fait. La doublure collée à même la fourrure résistait à tout, et chaque tentative de découpe approchait dangereusement la peau.

« On ne peut pas les ouvrir sans les blesser, a murmuré une technicienne. Il faut d’abord qu’ils respirent. »

Un ingénieur est arrivé en courant, avec des tuyaux souples et de petites valves. Ils ont repéré la zone du museau de chaque costume, percé un minuscule orifice dans le tissu, puis fixé un raccord relié à un système d’aération. Un souffle d’air frais et filtré a commencé à circuler sous les fourrures.

Kaï a été le premier à réagir. Sa poitrine s’est soulevée d’un coup, large, profonde, comme s’il remontait à la surface après des heures sous l’eau. Mélanie a poussé un long soupir tremblant, Brume a laissé échapper un rire nerveux étouffé par le museau du panda. Ludo, lui, a fermé les yeux, les épaules enfin relâchées.

Mais la chaleur accumulée ne partait pas si vite. Les quatre étaient trempés de sueur, la peau collée à la doublure. Les techniciens ont alors branché un second dispositif, de fins tuyaux qui aspiraient l’humidité et l’air saturé. Peu à peu, la moiteur a reculé. Quelqu’un a apporté des pailles souples glissées jusqu’aux bouches, pour qu’ils puissent boire.

Le responsable du centre s’est avancé, un dossier sous le bras, la voix grave mais douce.

« Nous sommes navrés, mais pour l’instant nous ne pouvons pas vous retirer ces costumes. La couture est fusionnée avec la doublure, et la doublure a adhéré à votre peau. Il va falloir patienter pendant que nous cherchons une solution. »

Mélanie a serré la main de Kaï, Brume a hoché lentement la tête, et Ludo a fermé les yeux, épuisé mais vivant. Une infirmière est restée près d’eux, vérifiant leur pouls toutes les dix minutes, tandis que dans la pièce voisine, des ingénieurs étalaient des plans sur une table.

Dehors, la nuit s’étirait. Quelque part, un père dormait toujours dans une chambre d’hôpital, sans savoir que l’histoire venait de basculer.

---

## 17. Le retour du père

Il s’est réveillé trois jours plus tard. Il a donné son vrai nom, et les gendarmes lui ont tout raconté. Il est arrivé dans le couloir du centre encore pâle, un bandage sur le front, appuyé sur une béquille. Quand il a vu le renard roux allongé sur le brancard, il a lâché sa béquille et s’est précipité.

Il a serré Ludo contre lui, longuement, sans se soucier de la fourrure humide ni des tuyaux d’aération.

« Pardon, mon grand. Je suis tellement désolé, pour ce que cette salope détraquée t’a fait et pour ce que j’ai fait, moi. Je roulais vers le chalet en croyant tout arranger, et je ne suis même pas arrivé. »

Ludo n’a rien répondu tout de suite. Ses épaules ont tremblé, puis il a posé la tête contre celle de son père. Pour la première fois depuis très longtemps, son père le tenait sans l’obliger à rien. Kaï, Mélanie et Brume les regardaient en silence.

La porte s’est ouverte sur le médecin, une tablette sous le bras, la voix calme.

« Si nous tirons maintenant, nous risquons de les blesser sérieusement. Mais écoutez-moi bien. Nous avons des ingénieurs, des chirurgiens, des spécialistes des matériaux. Nous n’abandonnons personne. Vous avez ma parole. »

Le père a posé la main sur l’épaule de Ludo et a hoché la tête.

« On va attendre. Ensemble. »

---

## 18. Une deuxième peau

Ils sont rentrés chez Brume, le père devant, les quatre silhouettes de fourrure derrière lui, dans la lumière grise d’un matin d’hiver. Les ingénieurs n’avaient pas trouvé de solution, mais le médecin avait promis de rappeler. En attendant, les costumes restaient là, collés à la peau, avec un petit boîtier d’aération fixé à la ceinture de chacun.

Dans le salon, personne ne parlait. Brume s’est laissé tomber sur le canapé, le panda géant écrasant les coussins. Mélanie a essayé de retirer ses gants de lapine. Rien. Les doigts de fourrure étaient fondus à sa peau, comme les manches, comme le cou, comme la tête. Kaï a tiré sur son museau de loup, Brume sur la gueule du panda, Ludo sur la nuque de son renard roux. Aucune ouverture, aucun point faible.

« Ce n’est pas un habit, a murmuré Kaï. C’est une deuxième peau. »

Le père a cherché quand même. Il a passé les doigts le long de la fourrure de Ludo, à la recherche d’un bord à soulever, et n’a rien trouvé. Les gants, les pieds, la tête, tout était soudé d’un seul bloc.

Alors Brume a éclaté de rire, un rire grave et un peu fou, étouffé sous son museau.

« Vous réalisez ? On voulait tous être nos fursonas pour la vie. Eh bien, voilà. Contrat signé. »

Mélanie a ri à son tour, puis Kaï, puis Ludo, d’abord doucement, puis à gorge déployée, jusqu’aux larmes. Le père les a regardés, perdu entre l’inquiétude et le soulagement, puis il a fini par sourire lui aussi.

« Bon, a dit Ludo en essuyant ses yeux de renard du dos de sa patte. On ne peut pas les enlever. Mais on peut vivre avec. On mange, on dort, on dessine, on sort. Les gens penseront ce qu’ils voudront. »

---

## 19. La vidéo

Ludo a posé son téléphone contre une pile de livres, face au canapé, et s’est installé avec Kaï, Mélanie et Brume. Le père, à côté du cadre, un peu gêné mais présent, surveillait l’écran. Ludo a appuyé sur le bouton rouge.

« Salut tout le monde. Je m’appelle Ludo, j’ai vingt ans, et je vais vous raconter pourquoi je ne peux plus enlever mon costume. »

Il a tout dit, sans rien cacher. Les carnets brûlés, la gamelle d’eau, les ordres comme à un chien, la carte bloquée, la visite des amis du serveur, l’arrestation des parents, l’enlèvement, le chalet, les fursuits cousus, les gendarmes, le centre spécialisé. À côté de lui, Mélanie a ajouté des détails, Brume a mimé la porte défoncée, Kaï a lâché un rire nerveux qui a fait sourire tout le monde.

La vidéo est sortie le lendemain matin, sous le titre « On est coincés dans nos fursuits pour toujours (et c’est une vraie histoire) ».

En quelques heures, les commentaires ont explosé. Les extraits ont envahi TikTok, Instagram, X. Des journalistes ont relayé l’histoire, des streamers ont réagi en direct. En trois jours, la vidéo dépassait le million de vues. En deux semaines, elle approchait le milliard, puis les clips dérivés ont fait grimper le total à plusieurs milliards.

L’argent a suivi : revenus publicitaires, partenariats, propositions de documentaires, de livres, de séries. Ludo a pu acheter une maison avec jardin, assez grande pour tout le monde, son père compris, avec une chambre pour sa petite sœur, des portes larges et un climatiseur dans chaque pièce. Sa mère, elle, n’avait plus aucun mot à dire.

Dans la rue, les passants les reconnaissaient. Certains demandaient un selfie, d’autres les remerciaient d’avoir osé raconter. Ludo répondait toujours pareil, avec un sourire qu’on devinait à ses yeux :

« Je n’ai jamais rien voulu cacher. Je voulais juste qu’on me laisse être moi. »

---

## 20. Les sourires

Les années ont passé, et les fursuits n’ont jamais bougé d’un millimètre. Ludo, Kaï, Mélanie et Brume avaient appris à vivre avec : manger par une paille, dormir sur le côté, se laver avec des gestes patients. Le corps s’était habitué. Pas le reste.

Le premier à craquer, ç’a été Kaï. Un soir, dans la cuisine, il a fixé son reflet dans la vitre du four : un loup gris au sourire large, éternellement content, les yeux brillants de vie factice.

« Regardez-moi cette tête. Ça fait huit ans que je souris comme un idiot. Je pourrais pleurer, hurler, m’effondrer, il sourirait quand même. »

Personne n’a répondu tout de suite. Mélanie a baissé la tête. Sa gueule restait tendue dans un petit rictus joyeux, alors qu’elle venait de refaire le calcul des jours depuis le chalet.

« Moi, j’en peux plus qu’on ne devine jamais comment je vais. Les gens me parlent comme si j’étais toujours heureuse. Même toi, Kaï, tu me regardes parfois sans comprendre. »

Brume a haussé ses larges épaules de panda, mais le geste est resté lourd.

« Au début, c’était un rêve. Maintenant, je donnerais cher pour qu’un seul de mes sourires soit sincère. »

Ludo écoutait, assis sur le bord du canapé, le renard roux figé dans un air espiègle qui ne lui ressemblait plus. Il avait tout raconté au monde entier, des milliards de vues, des milliers de messages d’amour. Mais personne n’avait vu son vrai visage fatigué.

« On a gagné la liberté, a-t-il dit doucement. Mais on a perdu nos expressions. »

Un silence est tombé. Et pour la première fois depuis longtemps, l’envie d’arracher ces sourires les a tous traversés en même temps.

---

## 21. Le parloir

Ils ont trouvé le courage d’y aller, tous les quatre, avec le père. La mère purgeait une longue peine pour l’enlèvement. Un parloir gris, une vitre épaisse, des néons qui bourdonnaient. Quand elle est entrée, escortée par un surveillant, elle s’est arrêtée net. Elle a fixé le renard roux, le loup gris, la lapine rose, le panda géant, un long moment, sans un mot.

Puis elle a souri, d’un sourire qui n’avait rien de doux.

« Tiens, la ménagerie. Sales charognes puantes. Marinez dans votre crasse et crevez là-dedans, c’est tout ce que vous méritez, tas de merde. »

Ludo a serré les poings dans ses gants de fourrure.

« On veut juste savoir comment les enlever. Dis-nous ce que tu as fait. »

Elle s’est penchée vers la vitre, la voix basse et tranchante.

« Vous ne pourrez plus jamais les enlever. J’y ai veillé. Chaque couture, chaque soudure, j’ai fait attention à ce que ce soit définitif. Vous vouliez être des bêtes, bande de crétins ? Vous pourrirez en bêtes. Et toi, Ludo, tu resteras la pire chiasse que j’aie jamais pondue, jusqu’à ton dernier souffle. Personne n’aimera jamais un truc pareil. »

Mélanie a étouffé un sanglot. Brume a frappé la tablette du plat de la patte, et le surveillant s’est approché. Kaï a attrapé Ludo par l’épaule pour l’empêcher de se jeter contre la vitre. La mère s’est levée sans rien ajouter, comme si elle venait de leur remettre un verdict, et elle est repartie vers la porte de fer.

Ils sont ressortis dans le froid, furieux, tremblants. Les sourires figés de leurs costumes jouaient une comédie cruelle.

« Elle nous a menti, a fini par dire Ludo. Ou alors elle dit vrai, et il faudra trouver autre chose. »

Le père a posé la main sur son dos. Il restait une piste : un atelier de couture spécialisé dans les matériaux synthétiques, à l’autre bout du pays.

---

## 22. La couturière

L’atelier se cachait au fond d’une zone industrielle, derrière un rideau de fer à moitié baissé. Une couturière aux cheveux gris, lunettes sur le front, les a fait asseoir sous une lampe blanche. Pendant près d’une heure, elle a passé ses doigts sur les coutures, scruté les soudures à la loupe, puis elle a fait défiler sur son ordinateur des fiches de matériaux et des schémas de fibres. Quand elle a relevé la tête, son visage s’était fermé.

« Je peux vous les retirer. Techniquement, c’est faisable. Mais regardez ça. »

Elle a tourné l’écran vers eux : des clichés pris sous une lumière spéciale, la peau à peine visible entre deux plis de tissu, d’un blanc presque translucide.

« Votre peau n’a pas vu le soleil depuis tant d’années qu’elle n’a plus aucune défense. Si je vous découvrais maintenant, la lumière du jour la brûlerait en quelques minutes. Il faudrait la réhabituer petit à petit, avec des protocoles médicaux, des lampes à intensité progressive, des mois de patience. »

« Donc la mère avait raison sur un point, a soufflé Kaï. On ne pourra pas les enlever comme ça. »

« Pas d’un coup, a corrigé la couturière. Mais pas jamais non plus. »

Brume a laissé échapper un rire nerveux. Mélanie a serré le bras de Ludo. Pour la première fois depuis très longtemps, quelque chose ressemblait à un vrai espoir, fragile, mais bien réel.

---

## 23. La queue et les oreilles

La couturière a relu ses schémas, puis elle a levé les yeux vers eux.

« Si vous voulez les garder, autant qu’ils vous servent vraiment. J’ai un contact dans un laboratoire de robotique souple. »

Ludo a regardé ses amis. Personne n’a demandé de retirer quoi que ce soit. Ils ont dit oui, tous les quatre, presque en même temps.

Les mois suivants, l’atelier est devenu leur deuxième maison. Des ingénieurs ont glissé de fins capteurs sous la fourrure, le long de la colonne vertébrale, derrière les oreilles, à la base des tempes. Au début, rien ne bougeait. Puis un matin, Ludo a pensé « agiter la queue », et la grande queue de renard roux a balayé l’air, souple, naturelle, comme si elle avait toujours fait partie de lui.

Kaï a fait pivoter les oreilles de son loup rien qu’en se concentrant. Mélanie a découvert qu’elle pouvait rabattre les siennes quand elle était gênée, les dresser quand elle était curieuse. Brume a passé une semaine entière à faire onduler sa queue de panda en riant.

Les mains ont demandé plus de travail. L’équipe a repensé chaque doigt, avec des articulations plus fines et des coussinets sensibles au toucher. Quand Mélanie a pu saisir une tasse sans la serrer trop fort, puis dessiner une ligne fine sur une feuille, elle a pleuré sous son sourire figé.

Ce soir-là, le sourire n’avait presque plus d’importance. La queue de Ludo battait doucement derrière lui, les oreilles de Kaï frémissaient, et les gestes disaient tout ce que les visages ne pouvaient pas dire.

---

## 24. La blouse grise

Ils n’avaient parlé à personne de leurs nouveaux capteurs. Pourtant, une nuit, l’interphone a sonné. Sur le seuil, un homme en blouse grise, mallette à la main, avec un sourire poli qui ne disait rien de bon.

« Votre mère m’a demandé de passer, a-t-il dit. Elle voulait que vous soyez bien installés pour toujours. »

Avant que Kaï ait pu refermer la porte, un petit nuage de gaz sucré s’est échappé de la mallette. Les genoux de Mélanie ont plié, Brume s’est effondré sur le canapé, Ludo a tendu la patte vers son téléphone, trop tard. Le noir est tombé sur les quatre silhouettes de fourrure.

Quand ils se sont réveillés, quelque chose avait changé. Leurs corps étaient posés sur des plateformes basses, leurs membres repliés sous eux, leurs mains et leurs pieds fondus dans des structures de caoutchouc et de métal. Les fursuits étaient devenus des quadsuits. Ludo a voulu se redresser et n’a réussi qu’à avancer à quatre pattes, le dos plat, la tête basse, comme un vrai renard.

Il a cherché le moindre point faible. Rien. L’homme avait tout soudé, tout scellé. Les capteurs de la queue et des oreilles marchaient toujours, mais le reste appartenait désormais au costume.

Quand le père est rentré, au petit matin, il est resté figé en les voyant ramper sur le parquet, quatre animaux de fourrure qui le regardaient avec des sourires éternellement joyeux.

---

## 25. Le verdict du laboratoire

Ils sont retournés au laboratoire, à quatre pattes sur le carrelage blanc, le père marchant devant eux. Marcher ainsi leur était insupportable, et ils voulaient une réponse, n’importe laquelle.

Les chercheurs ont passé des scanners, relu leurs schémas. Le verdict est tombé sans détour : aucune solution. Les structures étaient soudées à la peau, les membres maintenus repliés, et rien dans leurs protocoles ne permettait de défaire ça.

« Revenez dans quelques mois, on cherchera encore », a conclu un technicien, sans y croire.

Alors ils ont attendu. Des mois, puis des années. Ils avaient appris à vivre à quatre pattes, à ouvrir les portes avec le museau, à dessiner en tenant le crayon dans la gueule du costume. Les sourires figés, eux, n’avaient pas bougé.

Un jour, ils sont revenus au laboratoire, avec une dernière lueur d’espoir. Les scanners ont tourné longtemps. Quand la chercheuse en chef a enfin parlé, sa voix était plus basse que d’habitude.

« Vos membres sont restés repliés pendant tellement longtemps que les os se sont adaptés à cette position. Si on tentait de vous redresser, les jambes casseraient net. Vous ne pourrez plus jamais marcher debout. »

Un silence glacé a rempli la pièce. Mélanie a laissé échapper un petit gémissement, Brume a posé son front de panda contre le sol, et Kaï est resté immobile, les oreilles rabattues. Ludo a regardé son père, qui avait déjà les yeux rouges.

« Alors c’est fini, a soufflé Ludo. On est des animaux, pour de vrai. »

Personne n’a répondu. Dans la lumière froide du laboratoire, quatre sourires éternels brillaient, plus cruels que jamais.

---

## 26. L’impasse

Le père n’a pas dit un mot en quittant le laboratoire. Il a ramené les quatre à la maison, puis il s’est mis à chercher.

Il lui a fallu trois semaines pour remonter la piste : des factures d’un entrepôt, un nom sur un registre, un numéro griffonné sur une ordonnance de la prison. Alors il a installé les quatre quadsuits à l’arrière de sa camionnette et a roulé toute la nuit. L’adresse l’a conduit au fond d’une impasse, devant un petit pavillon aux volets clos, avec une plaque de cuivre à demi effacée : « Atelier de contention et d’adaptation ».

Il a frappé une seule fois. L’homme à la blouse grise a ouvert, la même politesse glaciale sur le visage.

« Je vous attendais. Vous venez pour les ajustements ? »

Le père l’a attrapé par le col et l’a plaqué contre le mur du couloir. Sa voix tremblait, mais elle ne s’est pas brisée.

« Espèce d’ordure, fils de chien, vous avez détruit mes enfants. Ils ne marcheront plus jamais. Vous m’entendez ? Plus jamais. »

L’homme n’a pas cherché à se débattre. Il a simplement haussé les épaules.

« J’ai exécuté une commande. Votre épouse a payé d’avance, elle voulait quelque chose de définitif. Je ne fais que mon travail. »

Le père l’a lâché, les mains tremblantes. Il a sorti son téléphone, où tournait l’enregistrement lancé avant de frapper, et l’a montré à l’homme.

« Tout est dedans. Votre aveu, le nom de ma femme, l’adresse de l’atelier. La police sera là dans dix minutes. »

Pour la première fois, le sourire poli de l’homme s’est effacé.

Dehors, la camionnette attendait, et à l’intérieur, quatre sourires figés regardaient la scène à travers la vitre. Quand les sirènes se sont rapprochées, Ludo a levé sa queue de renard et l’a laissée retomber lentement, comme un salut.

---

## 27. Ceux qui l’aiment

Après l’arrestation de l’homme, Ludo a voulu retourner au parloir, une dernière fois. Il s’est avancé jusqu’à la vitre, les pattes avant posées contre le verre. Sa voix est sortie plus basse et plus dure qu’il ne l’aurait cru.

« T’es un monstre. Une vraie saloperie, pourrie jusqu’à la moelle. Tu n’aurais jamais dû faire ça, ni à moi, ni à eux, ni à papa. »

La mère n’a pas cillé. Elle a laissé passer quelques secondes, puis elle a penché la tête, presque tendre, et son sourire s’est élargi.

« Après tout, a-t-elle murmuré, tu n’es plus mon fils. T’es mon chien. Un sale bâtard galeux que j’aurais dû balancer au bord d’une route, avec les ordures, le jour de ta naissance. »

Un silence est tombé sur le parloir. Mélanie a poussé un petit cri étouffé, Kaï a fait un pas en avant, les oreilles plaquées en arrière, et Brume s’est collé contre Ludo. Le père, derrière eux, a serré les poings si fort que ses jointures ont blanchi.

Ludo, lui, n’a pas baissé les yeux. Sa queue de renard a frappé le sol une fois, puis une autre. Il a regardé sa mère droit dans les yeux, sans trembler, et il a dit d’une voix calme :

« Un chien reconnaît ceux qui l’aiment, maman. Et ce n’est pas toi, vieille charogne. »

Il a tourné le dos à la vitre, et les trois autres l’ont suivi vers la sortie, serrés contre lui. Derrière eux, pour la première fois, le sourire de la mère s’est effacé.
