# lumiere.gd : une source de lumière (lanterne, fenêtre, feu, halo du héros...).
# La nuit, le monde est assombri (monde.gd) : les lumières « percent » cette ombre avec un halo doux.
# Elles s'allument toutes seules à la tombée de la nuit (groupe "eclairage_nuit").

class_name Lumiere
extends PointLight2D

signal etat_change(allumee: bool)           # Envoyé quand la lumière s'allume ou s'éteint.

@export var rayon := 96.0                       # Taille du halo, en pixels du jeu.
@export var couleur_lumiere := Color(1.0, 0.78, 0.45)  # Couleur (par défaut : flamme chaude).
@export var puissance := 1.0                    # Intensité.
@export var scintille := false                  # Vrai = flamme qui vacille (torche, feu, forge).
@export var nuit_seulement := true              # Vrai = éteinte le jour.
@export var eclaire := MASQUE_TOUT             # Les objets qu'elle éclaire (masque de lumière) : tout, par défaut.

const MASQUE_NORMAL := 1                        # Le masque de lumière de presque tous les objets (celui de Godot par défaut).
const MASQUE_PROTEGE := 2                       # Un objet éclairé par les lumières des autres, pas par la sienne (la statue de l'autel).
const MASQUE_TOUT := MASQUE_NORMAL | MASQUE_PROTEGE   # Les deux.

const DUREE_ALLUMAGE := 1.5                     # Secondes pour s'allumer / s'éteindre en douceur.

static var _texture: Texture2D                  # Le dessin du halo, fabriqué UNE fois pour toutes les lumières.

var _allumee := false                           # Allumée ou non (objectif).
var _niveau := 0.0                              # Niveau actuel (0 = éteinte, 1 = pleine), change en douceur.
var _temps := randf() * 10.0                    # Pour le vacillement (chaque flamme a son rythme).


func _ready() -> void:
	add_to_group("eclairage_nuit")
	texture = _halo()
	texture_scale = rayon / 128.0               # Le dessin fait 256 px : on l'agrandit ou le réduit au rayon voulu.
	color = couleur_lumiere
	shadow_enabled = false                      # Pas d'ombres projetées (plus simple, plus rapide).
	range_item_cull_mask = eclaire              # Les objets qu'elle éclaire.
	_allumee = Horloge.est_nuit() or not nuit_seulement
	_niveau = 1.0 if _allumee else 0.0
	_appliquer()


# Appelée par le monde à la tombée de la nuit (oui) et au lever du jour (non).
func allumer(oui: bool) -> void:
	_allumee = oui or not nuit_seulement
	etat_change.emit(_allumee)


func est_allumee() -> bool:
	return _allumee


# Niveau actuel d'allumage (0 = éteinte, 1 = pleine puissance).
func niveau() -> float:
	return _niveau


func _process(delta: float) -> void:
	var but := 1.0 if _allumee else 0.0
	_niveau = move_toward(_niveau, but, delta / DUREE_ALLUMAGE)   # S'approche doucement de l'objectif.
	_temps += delta
	_appliquer()


func _appliquer() -> void:
	var vacille := 1.0
	if scintille:                                # Deux ondulations mêlées = un vacillement naturel.
		vacille = 0.9 + 0.06 * sin(_temps * 7.0) + 0.04 * sin(_temps * 13.3)
	energy = puissance * _niveau * vacille * _force_selon_lumiere()
	enabled = _niveau > 0.0                      # Éteinte = ne coûte rien à dessiner.


# Le halo : un disque blanc qui s'efface vers les bords (dégradé rond).
static func _halo() -> Texture2D:
	if _texture == null:
		var degrade := Gradient.new()
		degrade.set_color(0, Color(1, 1, 1, 1))  # Centre : pleine lumière...
		degrade.set_color(1, Color(1, 1, 1, 0))  # ... bord : rien.
		degrade.add_point(0.45, Color(1, 1, 1, 0.55))
		var t := GradientTexture2D.new()
		t.gradient = degrade
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		t.width = 256
		t.height = 256
		_texture = t
	return _texture


# En plein jour, une flamme se voit à peine : plus le monde est clair, plus le halo est discret.
# (On regarde la teinte du monde : blanche le jour, bleu sombre la nuit, chaude dans les intérieurs.)
func _force_selon_lumiere() -> float:
	var monde := get_tree().get_first_node_in_group("monde") as Monde if is_inside_tree() else null
	if monde == null or monde.lumiere == null:
		return 1.0                                           # (Hors du monde, ex : dans les tests : pleine force.)
	var clarte := monde.lumiere.color.get_luminance()       # 1 = plein jour, ~0,35 = nuit.
	return clampf((1.0 - clarte) / 0.55, 0.2, 1.0)           # Jour : 20 % ; nuit : 100 %.
