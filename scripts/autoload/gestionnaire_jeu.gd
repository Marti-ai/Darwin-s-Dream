extends Node

enum ModeControle { SOURIS, CLAVIER_ZQSD, FLECHES }

signal pause_changee(en_pause: bool)

var mode_actuel: ModeControle = ModeControle.SOURIS
var multiplicateur_vitesse: float = 1.0

# Cycle jour/nuit : 1 journée simulée = 120 secondes réelles
const DUREE_JOURNEE_SECONDES: float = 120.0
var heure_simulee: float = 8.0  # entre 0.0 et 24.0

# Lignée
var generation_actuelle: int = 1
var divisions_generation: int = 0
var seuil_mutation_gen1: int = 5
var seuil_mutation_gen_suivante: int = 8
var population_colonie: int = 1
var mutations_acquises: Array = []

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
func _process(delta: float) -> void:
	if get_tree().paused:
		return
	# delta est déjà multiplié par Engine.time_scale
	heure_simulee += delta * (24.0 / DUREE_JOURNEE_SECONDES)
	if heure_simulee >= 24.0:
		heure_simulee -= 24.0


func definir_vitesse(valeur: float) -> void:
	multiplicateur_vitesse = valeur
	Engine.time_scale = valeur


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		basculer_pause()


func basculer_pause() -> void:
	get_tree().paused = not get_tree().paused
	pause_changee.emit(get_tree().paused)


func obtenir_facteur_lumiere() -> float:
	# 0.0 = nuit profonde, 1.0 = plein jour (midi)
	return clampf(sin((heure_simulee - 6.0) / 12.0 * PI), 0.0, 1.0)


func est_jour() -> bool:
	return heure_simulee >= 6.0 and heure_simulee < 18.0


func obtenir_nom_phase() -> String:
	if heure_simulee >= 5.0 and heure_simulee < 7.0:
		return "Aube"
	elif heure_simulee >= 7.0 and heure_simulee < 17.0:
		return "Jour"
	elif heure_simulee >= 17.0 and heure_simulee < 19.0:
		return "Crépuscule"
	return "Nuit"
