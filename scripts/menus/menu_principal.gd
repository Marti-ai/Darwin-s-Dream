extends Control

const SCENE_JEU: String = "res://scenes/monde/flaque_eau_douce.tscn"

@onready var bouton_souris: Button = $CenterContainer/VBoxContainer/BoutonSouris
@onready var bouton_zqsd: Button = $CenterContainer/VBoxContainer/BoutonZQSD
@onready var bouton_fleches: Button = $CenterContainer/VBoxContainer/BoutonFleches
@onready var bouton_quitter: Button = $CenterContainer/VBoxContainer/BoutonQuitter
@onready var etiquette_info: Label = $CenterContainer/VBoxContainer/EtiquetteInfo


func _ready() -> void:
	bouton_souris.pressed.connect(_lancer_jeu.bind(GestionnaireJeu.ModeControle.SOURIS))
	bouton_zqsd.pressed.connect(_lancer_jeu.bind(GestionnaireJeu.ModeControle.CLAVIER_ZQSD))
	bouton_fleches.pressed.connect(_lancer_jeu.bind(GestionnaireJeu.ModeControle.FLECHES))
	bouton_quitter.pressed.connect(get_tree().quit)
	bouton_souris.grab_focus()


func _lancer_jeu(mode: GestionnaireJeu.ModeControle) -> void:
	GestionnaireJeu.mode_actuel = mode
	if ResourceLoader.exists(SCENE_JEU):
		get_tree().change_scene_to_file(SCENE_JEU)
	else:
		etiquette_info.text = "Mode choisi. La flaque n'existe pas encore (étape 2)."
