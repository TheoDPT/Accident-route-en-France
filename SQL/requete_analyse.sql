-- 1/ combien de radar en France ?
SELECT 
  COUNT(*)
FROM accidentfrance.AccidentVoitures.Radars
;
-- réponse : 3350

-- 2/ combien de radar en France  par type ?
SELECT 
  r.type,
  COUNT(*)
FROM accidentfrance.AccidentVoitures.Radars r
GROUP BY r.type
;
/* Réponse :
1	Radar feu rouge	695
2	Radar fixe	1994
3	Radar discriminant	408
4	Radar Passage à Niveau	78
5	Radar Vitesse Moyenne	103
6	Itinéraire	72	*/

-- 2.1/ Sur quel type de vitesse, il y a le plus de radar pour les VL ?

SELECT 
  r.vitesse_vehicules_legers_kmh AS vitesseVL,
  COUNT (*) AS nb_radar
FROM accidentfrance.AccidentVoitures.Radars r
GROUP BY vitesseVL
ORDER BY nb_radar DESC
;

-- Resultat : 1078 radar sur les routes limitées à 80 km/h

-- 3/ Radar le plus ancien ? le plus récent ?
-- J'ai dabord extrait l'année de la date d'installation

SELECT 
    r.departement,
    r.type,
    EXTRACT(YEAR FROM r.date_installation) AS annee_installation,
    r.emplacement

FROM accidentfrance.AccidentVoitures.Radars r

LIMIT 10 -- utile lors des tests. Je vois ce que donne ma donnée et je limite ma requête à 10 lignes donc plus performante.

;

-- Après reflexion, j'ai une manière simple de répondre à la question

SELECT 
  MIN(EXTRACT(YEAR FROM r.date_installation)) AS annee_installation,
FROM accidentfrance.AccidentVoitures.Radars r
;

-- Le plus ancien : 2003


SELECT 
  MAX(EXTRACT(YEAR FROM r.date_installation)) AS annee_installation,
FROM accidentfrance.AccidentVoitures.Radars r
;

-- Le plus récent : 2018

-- Mais il y a moyen de faire ça avec une sous requête. Avec un WITH ?

WITH installation AS 
    (
    SELECT 
      r.departement,
      r.type,
      EXTRACT(YEAR FROM r.date_installation) AS annee_installation,
      r.emplacement

    FROM accidentfrance.AccidentVoitures.Radars r
    )

SELECT 
  departement,
  MAX(annee_installation) AS radar_plus_recent
FROM installation
GROUP BY departement

/* resultat :
Ligne	departement	radar_plus_recent
1	        57	                2017
2	        80	                2017	
*/ 


-- Nous pouvons aller plus loins en regroupant par departement et avec 2 colonnes dates installation 
-- plus récente et plus ancienne

WITH installation AS 
    (
    SELECT 
      r.departement,
      r.type,
      EXTRACT(YEAR FROM r.date_installation) AS annee_installation,
      r.emplacement

    FROM accidentfrance.AccidentVoitures.Radars r
    )

SELECT 
  departement,
  MAX(annee_installation) AS radar_plus_recent,
  MIN(annee_installation) AS radar_plus_ancient
FROM installation
GROUP BY departement
ORDER BY departement ASC

/* resultat

Ligne	departement	radar_plus_recent	radar_plus_ancient
1	        01	                 2017	              2004
2	        02	                 2016	              2004
3	        03	                 2016	              2004
4	        04	                 2010	              2004
5	        05	                 2014	              2005
*/

-- 4/ Entrainement CASE WHEN : Pour chaque ligne colonne route commençant par A = Autoroute sinon route

SELECT 
  r.equipement,
  r.departement,
  r.type,
  (CASE WHEN r.route LIKE 'A%'
  THEN 'Autoroute'
  ELSE 'Route'
  END) AS type_route

FROM accidentfrance.AccidentVoitures.Radars r
-- LIMIT 10
;

/* Resultat :

Ligne	equipement	departement	type	            type_route
1	    FARECO	     57	        Radar feu rouge	  Route
2	    MORPHO	     80	        Radar fixe	      Autoroute
*/

-- 5/ Sous requête dans un FROM fait référence à une table)

SELECT 
  departement,
  type,
  route,
  emplacement,
  (CASE WHEN 
            cm.route LIKE 'A%'
            THEN 'Autouroute'
            ELSE 'Route'
  END
  ) AS type_route
FROM ( SELECT 
        r.departement,
        r.date_installation,
        r.emplacement,
        r.type,
        r.route
       
       FROM accidentfrance.AccidentVoitures.Radars r
       WHERE r.departement ='17'  ) AS cm

-- LIMIT 10
;

-- 6/ Sous requête dans le SELECT (fait référence à une liste)

SELECT 
  r.type,
  COUNT(r.equipement) AS nb_equipement,
  (SELECT 
    COUNT (r.id)
   FROM accidentfrance.AccidentVoitures.Radars r 
  ) AS nb_radar

FROM accidentfrance.AccidentVoitures.Radars r  
GROUP BY r.type

;

/* Resultat : 
Ligne	  type	          nb_equipement	  nb_radar
1	      Radar feu rouge	          695	      3350
2	      Radar fixe	             1994	      3350	

Après reflexion, la requête est fausse. J'ai un nb equip par type de radar mais pas pour nb radar
*/

-- Voici la correction
SELECT 
  r.type,
  COUNT(r.equipement) AS nb_equipement,
    (SELECT
      COUNT(r2.id)
    FROM accidentfrance.AccidentVoitures.Radars r2
    WHERE r2.type = r.type
    ) AS nb_radar

FROM accidentfrance.AccidentVoitures.Radars r  
GROUP BY r.type

;

/* Resultat :
Ligne	  type	          nb_equipement	nb_radar
1	      Radar feu rouge	          695	     695
2	      Radar fixe	             1994	    1994	

Résultat logique car 1 ligne = un radar. donc j'ai le même nombre d'equipement que de radar.

*/

-- Pour revoir le code SQL avec une sous requête dans le SELECT, je vais faire une requete
-- avc des chiffres différents dans les 2 colonnes créées

-- On pourrait faire par type de radar, nb radar et l'année plus récente installation

/* sauv requete intermediaire 
SELECT 
  r.type,
  EXTRACT(YEAR FROM r.date_installation) AS annee_installation

FROM accidentfrance.AccidentVoitures.Radars r   
;
*/

-- On peut essayer avec un WITH

WITH installation AS 
    (
    SELECT 
      r.departement,
      r.type,
      r.id,
      EXTRACT(YEAR FROM r.date_installation) AS annee_installation,
      r.emplacement

    FROM accidentfrance.AccidentVoitures.Radars r
    )

SELECT 
  type,
  COUNT(id) AS nb_radar,
  MAX(annee_installation) AS radar_plus_recent

FROM installation
GROUP BY type

-- apres passage sur SQL beautifier

WITH installation AS (
  SELECT 
    r.departement, 
    r.type, 
    r.id, 
    EXTRACT(
      YEAR 
      FROM 
        r.date_installation
    ) AS annee_installation, 
    r.emplacement 
  FROM 
    accidentfrance.AccidentVoitures.Radars r
) 
SELECT 
  type, 
  COUNT(id) AS nb_radar, 
  MAX(annee_installation) AS radar_plus_recent 
FROM 
  installation 
GROUP BY 
  type


-- Resultat
/*
Ligne	type	            nb_radar	radar_plus_recent
1	    Radar feu rouge	       695	             2017
2	    Radar fixe	          1994	             2018	
*/

-- pour vérif 
/* Ligne	type	          radar_plus_recent	
      1	  Radar feu rouge	             2017
*/

-- requete de verif
WITH installation AS (
  SELECT 
    r.departement, 
    r.type, 
    EXTRACT(
      YEAR 
      FROM 
        r.date_installation
    ) AS annee_installation, 
    r.emplacement 
  FROM 
    accidentfrance.AccidentVoitures.Radars r
) 
SELECT 
  type, 
  MAX(annee_installation) AS radar_plus_recent, 
  MIN(annee_installation) AS radar_plus_ancient 
FROM 
  installation 
GROUP BY type