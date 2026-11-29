# Carburant

Application iPhone et CarPlay qui affiche en temps réel les prix et la disponibilité
des carburants autour de ta position (ou d'une localité saisie), avec filtre par
carburant et itinéraire vers la station choisie (Plans ou Waze).

Données : API ouverte « Prix des carburants en France – flux instantané v2 »
([data.economie.gouv.fr](https://data.economie.gouv.fr/explore/dataset/prix-des-carburants-en-france-flux-instantane-v2/)),
mise à jour environ toutes les 10 minutes, sans clé d'API.

## Version web (dossier `docs/`)

En attendant l'appli native, une web app installable sur iPhone (comme Programme TV),
publiée par GitHub Pages à l'adresse https://patrick0bertellin.github.io/carburant/

- Position actuelle ou ville / code postal (géocodage Géoplateforme IGN), rayon 2 à 30 km.
- Filtre par carburant, tri par prix ou distance, liste ou carte (OpenStreetMap).
- Stations en rupture affichées à part ; boutons d'itinéraire Plans, Waze, Google Maps.
- Installation : ouvrir l'adresse dans Safari, Partager, « Sur l'écran d'accueil ».
- Publication : Réglages du dépôt › Pages › Deploy from a branch › `main` / `/docs`.
- Pas de CarPlay pour une web app : CarPlay n'accepte que des applis natives.
