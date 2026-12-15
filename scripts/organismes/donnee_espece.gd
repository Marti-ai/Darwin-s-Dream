class_name DonneesEspece
extends Resource

@export var nom_espece: String = "Paramecium caudatum"

@export_group("Forme")
@export var longueur: float = 120.0
@export var largeur: float = 44.0
@export var nombre_cils: int = 48
@export var longueur_cils: float = 9.0

@export_group("Mouvement")
@export var vitesse_max: float = 260.0
@export var acceleration: float = 700.0
@export var vitesse_rotation: float = 6.0

@export_group("Métabolisme")
@export var atp_max: float = 100.0
@export var cout_repos: float = 0.6   # ATP par seconde à l'arrêt
@export var cout_nage: float = 2.4    # ATP par seconde en plus, à pleine vitesse

@export_group("Couleurs")
@export var couleur_membrane: Color = Color(0.80, 0.95, 0.90, 0.30)
@export var couleur_contour: Color = Color(0.88, 1.0, 0.95, 0.85)
@export var couleur_cytoplasme: Color = Color(0.70, 0.90, 0.80, 0.22)
@export var couleur_noyau: Color = Color(0.35, 0.45, 0.55, 0.55)
@export var couleur_cils: Color = Color(0.90, 1.0, 0.95, 0.65)
