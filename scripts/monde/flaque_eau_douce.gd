extends Node2D

@export var rayon_x: float = 1600.0
@export var rayon_y: float = 1000.0
@export var nombre_points: int = 96
@export var graine: int = 42
@export var nombre_poches_sediments: int = 5

const FACTEUR_BERGE: float = 1.16
const COUT_SEDIMENT: float = 1.5

const COULEUR_EAU_NUIT := Color("0c2447")
const COULEUR_EAU_JOUR := Color("2fa8a0")
const COULEUR_EAU_AMBRE := Color("5a9a8c")
const COULEUR_BERGE := Color("4a3724")
const COULEUR_SEDIMENT := Color(0.72, 0.5, 0.2, 0.18)
const COULEUR_FOND := Color("070d10")

var contour: PackedVector2Array = PackedVector2Array()
var contour_berge: PackedVector2Array = PackedVector2Array()
var poches_sediments: Array[Dictionary] = []
var graviers: Array[Dictionary] = []


func _ready() -> void:
	add_to_group("flaque")
	RenderingServer.set_default_clear_color(COULEUR_FOND)
	_generer_forme()
	_generer_sediments()
	_generer_graviers()
	_creer_collisions()


func _process(_delta: float) -> void:
	queue_redraw()


func _generer_forme() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine
	var phase1: float = rng.randf() * TAU
	var phase2: float = rng.randf() * TAU
	var phase3: float = rng.randf() * TAU
	for i in range(nombre_points):
		var angle: float = TAU * float(i) / float(nombre_points)
		var variation: float = 1.0 \
			+ 0.06 * sin(2.0 * angle + phase1) \
			+ 0.04 * sin(3.0 * angle + phase2) \
			+ 0.03 * sin(5.0 * angle + phase3)
		var point := Vector2(cos(angle) * rayon_x, sin(angle) * rayon_y) * variation
		contour.append(point)
		contour_berge.append(point * FACTEUR_BERGE)


func _generer_sediments() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine + 1
	for i in range(nombre_poches_sediments):
		var angle: float = rng.randf() * TAU
		var distance: float = rng.randf_range(0.6, 0.8)
		var centre := Vector2(cos(angle) * rayon_x, sin(angle) * rayon_y) * distance
		var rayon: float = rng.randf_range(220.0, 380.0)
		poches_sediments.append({"centre": centre, "rayon": rayon})


func _generer_graviers() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = graine + 2
	for i in range(260):
		var indice: int = rng.randi_range(0, nombre_points - 1)
		var echelle: float = rng.randf_range(1.02, 1.15)
		var position_gravier: Vector2 = contour[indice] * echelle
		var taille: float = rng.randf_range(3.0, 9.0)
		var teinte: float = rng.randf_range(0.35, 0.6)
		graviers.append({
			"position": position_gravier,
			"taille": taille,
			"couleur": Color(teinte, teinte * 0.9, teinte * 0.75)
		})


func _creer_collisions() -> void:
	var corps := StaticBody2D.new()
	corps.name = "Berges"
	corps.collision_layer = 1  # calque "berges"
	corps.collision_mask = 0
	var forme := CollisionPolygon2D.new()
	forme.build_mode = CollisionPolygon2D.BUILD_SEGMENTS
	forme.polygon = contour
	corps.add_child(forme)
	add_child(corps)


func est_dans_sediment(position_globale: Vector2) -> bool:
	var position_locale: Vector2 = to_local(position_globale)
	for poche in poches_sediments:
		if position_locale.distance_to(poche["centre"]) < poche["rayon"]:
			return true
	return false


func obtenir_cout_energetique(position_globale: Vector2) -> float:
	return COUT_SEDIMENT if est_dans_sediment(position_globale) else 1.0


func _obtenir_couleur_eau() -> Color:
	var lumiere: float = GestionnaireJeu.obtenir_facteur_lumiere()
	var couleur: Color = COULEUR_EAU_NUIT.lerp(COULEUR_EAU_JOUR, lumiere)
	# Teinte ambrée à l'aube et au crépuscule (lumière autour de 0.25)
	var poids_ambre: float = clampf(1.0 - absf(lumiere - 0.25) / 0.25, 0.0, 1.0)
	return couleur.lerp(COULEUR_EAU_AMBRE, poids_ambre * 0.5)


func _draw() -> void:
	# Berges de boue
	draw_colored_polygon(contour_berge, COULEUR_BERGE)
	for gravier in graviers:
		draw_circle(gravier["position"], gravier["taille"], gravier["couleur"])
	# Eau
	draw_colored_polygon(contour, _obtenir_couleur_eau())
	# Poches de sédiments : cercles concentriques pour un bord doux
	for poche in poches_sediments:
		for k in range(5):
			var rayon_k: float = poche["rayon"] * (1.0 - float(k) * 0.16)
			draw_circle(poche["centre"], rayon_k, COULEUR_SEDIMENT)


func _exit_tree() -> void:
	GestionnaireJeu.definir_vitesse(1.0)
