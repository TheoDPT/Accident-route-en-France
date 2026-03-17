Interet de la requête "Chemin" : 
- travailler sur laptop et pc.
- dans le quotidien, changer ente l'univers DEV, INT et PROD

Type de modèle

Le modèle utilisé est un modèle en étoile.

Ce type de modèle est couramment utilisé dans les projets de Business Intelligence car il permet :
- de simplifier les analyses
- d'améliorer les performances
- de faciliter la création de mesures et de visualisations

Tables de dimension : 
- DimCaracteristiques
- DimDates

Tables de faits
- Accidents

Relation entre les tables
- DimDates 1->* Accidents
- DimCaracteristiques 1->* Accidents