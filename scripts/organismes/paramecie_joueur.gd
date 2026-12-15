class_name ParamecieJoueur
extends BaseOrganisme

const ZONE_MORTE_SOURIS: float = 30.0
const DISTANCE_VITESSE_MAX: float = 260.0

var etiquette_debug: Label


func _ready() -> void:
	super._ready()
	add_to_group("joueur")
	# Affichage ATP temporaire, remplacé par le vrai HUD à l'étape 6
	var calque := CanvasLayer.new()
	calque.layer = 20
	etiquette_debug = Label.new()
	etiquette_debug.position = Vector2(16.0, 16.0)
	calque.add_child(etiquette_debug)
	add_child(calque)


func _lire_commandes() -> void:
	var mode: int = GestionnaireJeu.mode_actuel
	if mode == GestionnaireJeu.ModeControle.SOURIS:
		var vers_souris: Vector2 = get_global_mouse_position() - global_position
		var distance: float = vers_souris.length()
		if distance < ZONE_MORTE_SOURIS:
			direction_souhaitee = Vector2.ZERO
			intensite_souhaitee = 0.0
		else:
			direction_souhaitee = vers_souris
			intensite_souhaitee = clampf(distance / DISTANCE_VITESSE_MAX, 0.25, 1.0)
		return

	var v := Vector2.ZERO
	if mode == GestionnaireJeu.ModeControle.CLAVIER_ZQSD:
		v.x = float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_Q))
		v.y = float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_Z))
	else:
		v.x = float(Input.is_key_pressed(KEY_RIGHT)) - float(Input.is_key_pressed(KEY_LEFT))
		v.y = float(Input.is_key_pressed(KEY_DOWN)) - float(Input.is_key_pressed(KEY_UP))
	direction_souhaitee = v
	intensite_souhaitee = 1.0 if v != Vector2.ZERO else 0.0


func _process(delta: float) -> void:
	super._process(delta)
	etiquette_debug.text = "ATP : %d / %d" % [int(atp), int(donnees.atp_max)]
