extends CanvasLayer

const VITESSES: Array[float] = [0.5, 1.0, 2.0, 4.0]

var bouton_pause: Button
var boutons_vitesse: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # l'interface reste active en pause
	layer = 10

	var marge := MarginContainer.new()
	marge.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE)
	marge.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	marge.add_theme_constant_override("margin_top", 12)
	marge.add_theme_constant_override("margin_right", 12)
	add_child(marge)

	var boite := HBoxContainer.new()
	boite.add_theme_constant_override("separation", 6)
	marge.add_child(boite)

	bouton_pause = Button.new()
	bouton_pause.focus_mode = Control.FOCUS_NONE
	bouton_pause.pressed.connect(GestionnaireJeu.basculer_pause)
	boite.add_child(bouton_pause)

	for vitesse in VITESSES:
		var bouton := Button.new()
		bouton.text = "×" + String.num(vitesse)
		bouton.toggle_mode = true
		bouton.focus_mode = Control.FOCUS_NONE  # évite qu'Espace/Entrée déclenche un bouton
		bouton.pressed.connect(_choisir_vitesse.bind(vitesse))
		boite.add_child(bouton)
		boutons_vitesse[vitesse] = bouton

	GestionnaireJeu.pause_changee.connect(_mettre_a_jour_pause)
	_mettre_a_jour_pause(get_tree().paused)
	_mettre_a_jour_vitesse()


func _choisir_vitesse(vitesse: float) -> void:
	GestionnaireJeu.definir_vitesse(vitesse)
	_mettre_a_jour_vitesse()


func _mettre_a_jour_vitesse() -> void:
	for vitesse in boutons_vitesse:
		boutons_vitesse[vitesse].button_pressed = is_equal_approx(vitesse, GestionnaireJeu.multiplicateur_vitesse)


func _mettre_a_jour_pause(en_pause: bool) -> void:
	bouton_pause.text = "▶ Reprendre (P)" if en_pause else "⏸ Pause (P)"
