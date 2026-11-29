# Carburant

Application iPhone et CarPlay qui affiche en temps réel les prix et la disponibilité
des carburants autour de ta position (ou d'une localité saisie), avec filtre par
carburant et itinéraire vers la station choisie (Plans ou Waze).

Données : API ouverte « Prix des carburants en France – flux instantané v2 »
([data.economie.gouv.fr](https://data.economie.gouv.fr/explore/dataset/prix-des-carburants-en-france-flux-instantane-v2/)),
mise à jour environ toutes les 10 minutes, sans clé d'API.

## Fonctionnalités (version 0.1)

- Recherche autour de **ma position** ou d'une **ville / code postal**.
- Filtres : carburant (Gazole, SP95, SP95‑E10, SP98, E85, GPLc), rayon (2 à 30 km),
  tri par prix ou distance, masquage des stations en rupture.
- Affichage en **liste** ou sur **carte** (la moins chère en vert, ruptures en gris).
- Fiche station : tous les prix avec leur date de mise à jour, automate 24h/24, services.
- **Itinéraire** en un geste vers Plans ou Waze.
- **CarPlay** : carte des 12 stations les plus pertinentes (template « point of interest »),
  choix du carburant, bouton Itinéraire qui ouvre Plans sur l'écran de la voiture.

## Organisation du code

```
Carburant/
  App/            point d'entrée SwiftUI
  Models/         Station, FuelType
  Services/       client API, décodage, géolocalisation, recherche de localité, itinéraire
  ViewModels/     StationsViewModel (partagé iPhone + CarPlay)
  Views/          écrans iPhone
  CarPlay/        scène et contrôleur CarPlay
CarburantTests/   tests unitaires (décodage, construction de la requête)
project.yml       description du projet pour XcodeGen
```

Le fichier `.xcodeproj` n'est pas versionné : il est généré par
[XcodeGen](https://github.com/yonaskolb/XcodeGen) à partir de `project.yml`.

## Ce qu'il te faut pour lancer l'appli

1. **Un Mac** avec **Xcode 15.4** ou plus récent (macOS Sonoma 14.0 minimum) (gratuit sur le Mac App Store).
2. **Homebrew** (https://brew.sh), puis dans le Terminal :
   ```sh
   brew install xcodegen
   git clone https://github.com/patrick0bertellin/carburant.git
   cd carburant
   xcodegen generate
   open Carburant.xcodeproj
   ```
3. Dans Xcode : cible *Carburant* → onglet *Signing & Capabilities* → choisis ton
   équipe (un identifiant Apple gratuit suffit pour le simulateur et ton propre iPhone).
4. Choisis un simulateur iPhone et lance (⌘R). Pour simuler une position :
   menu *Features → Location* du simulateur.

### Tester CarPlay

Dans le simulateur iOS : menu *I/O → External Displays → CarPlay*.
L'entitlement CarPlay est accepté par le simulateur sans validation d'Apple.

### Installer sur un vrai iPhone avec CarPlay

CarPlay est réservé aux applis approuvées par Apple. Il faut :

1. Un compte **Apple Developer Program** (99 €/an).
2. Demander l'entitlement **CarPlay Fueling** (`com.apple.developer.carplay-fueling`)
   sur https://developer.apple.com/contact/carplay/ en décrivant l'appli
   (recherche de stations, prix, itinéraire). La réponse prend de quelques jours à quelques semaines.
3. Une fois accordé, Apple l'ajoute à ton profil de provisionnement : Xcode l'utilisera
   automatiquement.

En attendant, l'appli iPhone fonctionne normalement sur ton téléphone ; seule la partie
CarPlay est inactive dans la voiture.

## Intégration continue

Chaque pull request est compilée et testée sur un Mac de GitHub Actions
(`.github/workflows/ios.yml`), ce qui permet de vérifier le code même sans Xcode sous la main.

## Limites connues

- Le flux officiel ne fournit pas l'**enseigne** des stations : l'adresse sert de nom.
- L'API renvoie au plus **100 stations** par requête ; dans un grand rayon en ville,
  les plus lointaines peuvent manquer.
