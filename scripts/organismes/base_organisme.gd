class_name BaseOrganisme
extends CharacterBody2D

signal atp_change(atp_actuel: float, atp_maximum: float)
signal organisme_mort(organisme: BaseOrganisme)

@export var donnees: DonneesEspece

var atp: float = 0.0
var vivant: bool = true

# Commandes remplies par les classes filles (joueur ou IA)
var direction_souhaitee: Vector2 = Vector2.ZERO
var intensite_souhaitee: float = 0.0

var temps: float = 0.0
var phase_cils: float = 0.0
var contour: PackedVector2Array = PackedVector2Array()
var normales: PackedVector2Array = PackedVector2Array()


func _ready() -> void:
	if donnees == null:
		donnees = DonneesEspece.new()
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	collision_layer = 2  # calque "organismes"
	collision_mask = 1   # collision avec les "berges"
	atp = donnees.atp_max
	_creer_collision()
	_calculer_contour()


func _creer_collision() -> void:
	for enfant in get_children():
		if enfant is CollisionShape2D:
			return  # une forme existe déjà dans la scène
	var forme := CapsuleShape2D.new()
	forme.radius = donnees.largeur * 0.5
	forme.height = donnees.longueur
	var noeud := CollisionShape2D.new()
	noeud.shape = forme
	noeud.rotation = PI * 0.5  # la capsule est verticale par défaut
	add_child(noeud)


func _calculer_contour() -> void:
	# Forme de chausson : avant (+x) arrondi et large, arrière plus effilé
	var nombre: int = maxi(donnees.nombre_cils, 24)
	var demi_l: float = donnees.longueur * 0.5
	var demi_w: float = donnees.largeur * 0.5
	for i in range(nombre):
		var angle: float = TAU * float(i) / float(nombre)
		var x: float = cos(angle) * demi_l
		var y: float = sin(angle) * demi_w
		var t: float = (x / demi_l + 1.0) * 0.5
		y *= lerpf(0.55, 1.1, t)
		contour.append(Vector2(x, y))
		normales.append(Vector2(cos(angle) / demi_l, sin(angle) / demi_w).normalized())


func _lire_commandes() -> void:
	# Par défaut (cellules IA) : comportement autonome permanent.
	# ParamecieJoueur redéfinit cette fonction.
	_commandes_autonomes(get_physics_process_delta_time())


# --- Comportement autonome : fuite, chasse, errance ---
const RAYON_DETECTION_PROIE: float = 350.0
const RAYON_DETECTION_DANGER: float = 300.0

var cap_errance: float = 0.0
var delai_changement_cap: float = 0.0


func _commandes_autonomes(delta: float) -> void:
	# 1. Fuite : un prédateur proche passe avant tout
	var danger: Node2D = _plus_proche_dans_groupe("predateurs", RAYON_DETECTION_DANGER)
	if danger != null:
		direction_souhaitee = global_position - danger.global_position
		intensite_souhaitee = 1.0
		return

	# 2. Chasse : une proie proche
	var proie: Node2D = _plus_proche_dans_groupe("proies", RAYON_DETECTION_PROIE)
	if proie != null:
		direction_souhaitee = proie.global_position - global_position
		intensite_souhaitee = 0.8
		return

	# 3. Errance : cap qui change doucement, demi-tour si on touche une berge
	delai_changement_cap -= delta
	if get_slide_collision_count() > 0:
		var normale: Vector2 = get_slide_collision(0).get_normal()
		cap_errance = normale.angle() + randf_range(-0.6, 0.6)
		delai_changement_cap = 2.0
	elif delai_changement_cap <= 0.0:
		cap_errance = rotation + randf_range(-1.2, 1.2)
		delai_changement_cap = randf_range(1.5, 3.5)
	direction_souhaitee = Vector2.from_angle(cap_errance)
	intensite_souhaitee = 0.35


func _plus_proche_dans_groupe(nom_groupe: String, rayon: float) -> Node2D:
	var meilleur: Node2D = null
	var meilleure_distance: float = rayon
	for noeud in get_tree().get_nodes_in_group(nom_groupe):
		var cible := noeud as Node2D
		if cible == null or cible == self:
			continue
		var distance: float = global_position.distance_to(cible.global_position)
		if distance < meilleure_distance:
			meilleure_distance = distance
			meilleur = cible
	return meilleur


func _physics_process(delta: float) -> void:
	if not vivant:
		return
	_lire_commandes()
	_deplacer(delta)
	_consommer_energie(delta)


func _deplacer(delta: float) -> void:
	var cible: Vector2 = direction_souhaitee.normalized() * donnees.vitesse_max * intensite_souhaitee
	velocity = velocity.move_toward(cible, donnees.acceleration * delta)
	move_and_slide()
	if velocity.length() > 20.0:
		rotation = lerp_angle(rotation, velocity.angle(), clampf(donnees.vitesse_rotation * delta, 0.0, 1.0))


func _consommer_energie(delta: float) -> void:
	var fraction_vitesse: float = clampf(velocity.length() / donnees.vitesse_max, 0.0, 1.0)
	var cout: float = donnees.cout_repos + donnees.cout_nage * fraction_vitesse
	var flaque := get_tree().get_first_node_in_group("flaque")
	var cout_milieu: float = 1.0
	if flaque != null and flaque.has_method("obtenir_cout_energetique"):
		cout_milieu = flaque.obtenir_cout_energetique(global_position)
	modifier_atp(-cout * cout_milieu * delta)


func modifier_atp(quantite: float) -> void:
	if not vivant:
		return
	atp = clampf(atp + quantite, 0.0, donnees.atp_max)
	atp_change.emit(atp, donnees.atp_max)
	if atp <= 0.0:
		mourir()


func mourir() -> void:
	vivant = false
	organisme_mort.emit(self)
	var tween := create_tween()
	tween.tween_property(self, "modulate:a", 0.0, 1.2)
	tween.tween_callback(queue_free)


func _process(delta: float) -> void:
	temps += delta
	var fraction_vitesse: float = clampf(velocity.length() / donnees.vitesse_max, 0.0, 1.0)
	phase_cils += delta * (7.0 + 16.0 * fraction_vitesse)
	queue_redraw()


func _draw() -> void:
	if contour.is_empty():
		return
	var d: DonneesEspece = donnees
	var demi_l: float = d.longueur * 0.5

	# Membrane et cytoplasme
	draw_colored_polygon(contour, d.couleur_membrane)
	var interieur := PackedVector2Array()
	for p in contour:
		interieur.append(p * 0.82)
	draw_colored_polygon(interieur, d.couleur_cytoplasme)

	# Noyau
	draw_circle(Vector2(-demi_l * 0.05, 0.0), d.largeur * 0.17, d.couleur_noyau)

	# Vacuoles contractiles : elles se gonflent puis se vident en alternance
	var pulsation_avant: float = 0.5 + 0.5 * sin(temps * 1.6)
	var pulsation_arriere: float = 0.5 + 0.5 * sin(temps * 1.6 + PI)
	var couleur_vacuole := Color(0.55, 0.85, 0.95, 0.5)
	draw_circle(Vector2(demi_l * 0.45, -d.largeur * 0.05), 2.5 + 4.0 * pulsation_avant, couleur_vacuole)
	draw_circle(Vector2(-demi_l * 0.5, 0.0), 2.5 + 4.0 * pulsation_arriere, couleur_vacuole)

	# Péristome (sillon oral) : de l'avant vers le cytostome
	draw_line(Vector2(demi_l * 0.75, d.largeur * 0.12), Vector2(demi_l * 0.05, d.largeur * 0.04),
		Color(0.3, 0.4, 0.45, 0.45), 2.5, true)

	# Cils : onde métachronale le long du corps
	var nombre: int = contour.size()
	for i in range(nombre):
		var base: Vector2 = contour[i]
		var normale: Vector2 = normales[i]
		var battement: float = 0.55 * sin(phase_cils - float(i) * 0.55)
		var pointe: Vector2 = base + normale.rotated(battement) * d.longueur_cils
		draw_line(base, pointe, d.couleur_cils, 1.4, true)

	# Contour de la membranes
	var ligne := PackedVector2Array(contour)
	ligne.append(contour[0])
	draw_polyline(ligne, d.couleur_contour, 1.8, true)
