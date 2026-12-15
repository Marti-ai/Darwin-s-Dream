extends Node2D

@export var nombre_lointaines: int = 70
@export var nombre_proches: int = 45

var particules: Array[Dictionary] = []
var temps: float = 0.0


func _ready() -> void:
	var flaque: Node = get_parent()
	var rayon_x: float = flaque.rayon_x * 0.95
	var rayon_y: float = flaque.rayon_y * 0.95
	var rng := RandomNumberGenerator.new()
	rng.seed = 7

	for i in range(nombre_lointaines):
		particules.append(_creer_particule(rng, rayon_x, rayon_y, true))
	for i in range(nombre_proches):
		particules.append(_creer_particule(rng, rayon_x, rayon_y, false))


func _creer_particule(rng: RandomNumberGenerator, rayon_x: float, rayon_y: float, lointaine: bool) -> Dictionary:
	# Point uniforme dans l'ellipse de la flaque
	var angle: float = rng.randf() * TAU
	var distance: float = sqrt(rng.randf())
	var base := Vector2(cos(angle) * rayon_x, sin(angle) * rayon_y) * distance
	return {
		"base": base,
		"lointaine": lointaine,
		"taille": rng.randf_range(40.0, 90.0) if lointaine else rng.randf_range(4.0, 12.0),
		"longueur": rng.randf_range(0.0, 1.0),
		"rotation": rng.randf() * TAU,
		"phase": rng.randf() * TAU,
		"vitesse": rng.randf_range(0.05, 0.2) if lointaine else rng.randf_range(0.15, 0.4),
		"amplitude": rng.randf_range(30.0, 90.0) if lointaine else rng.randf_range(40.0, 140.0),
		"alpha": rng.randf_range(0.03, 0.07) if lointaine else rng.randf_range(0.10, 0.22),
	}


func _process(delta: float) -> void:
	temps += delta
	queue_redraw()


func _draw() -> void:
	var lumiere: float = GestionnaireJeu.obtenir_facteur_lumiere()
	var intensite: float = 0.5 + 0.5 * lumiere
	var teinte: Color = Color("0c2447").lerp(Color("c8f0e0"), lumiere)

	for p in particules:
		var vitesse: float = p["vitesse"]
		var phase: float = p["phase"]
		var amplitude: float = p["amplitude"]
		var taille: float = p["taille"]
		var decalage: Vector2 = Vector2(cos(temps * vitesse + phase), sin(temps * vitesse * 0.8 + phase * 1.3)) * amplitude
		var position_p: Vector2 = p["base"] + decalage
		var couleur: Color = teinte
		couleur.a = float(p["alpha"]) * intensite

		if p["lointaine"]:
			# Flou de profondeur : cercles concentriques très doux
			for k in range(4):
				var c: Color = couleur
				c.a *= 0.5
				draw_circle(position_p, taille * (1.0 - float(k) * 0.2), c)
		else:
			# Diatomée : petit bâtonnet, avec halo flou autour
			var direction: Vector2 = Vector2.from_angle(float(p["rotation"]) + temps * 0.05)
			var demi_longueur: float = taille * (1.0 + float(p["longueur"]) * 1.5)
			var couleur_halo := Color(couleur.r, couleur.g, couleur.b, couleur.a * 0.35)
			draw_line(position_p - direction * demi_longueur, position_p + direction * demi_longueur, couleur_halo, taille * 1.8, true)
			draw_line(position_p - direction * demi_longueur, position_p + direction * demi_longueur, couleur, taille * 0.6, true)
