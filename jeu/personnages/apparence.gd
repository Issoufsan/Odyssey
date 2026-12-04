# apparence.gd : le dessin d'un personnage LPC, fait de calques superposés
# (corps, tête, cheveux, vêtements, armes...), et son animation.
# Le même script sert au héros et à tous les PNJ : seul le dossier de calques change.

class_name Apparence  # Utilisable partout sous le nom "Apparence".
extends Node2D        # Un élément placé dans le monde 2D.

const TAILLE_IMAGE := 64          # Chaque image d'une planche LPC fait 64 x 64 pixels.
const IMAGES_MARCHE := 8          # La marche utilise les images 1 à 8 (l'image 0 = debout).
# ATTENTION : toutes les planches n'ont pas la même largeur (13 images pour le héros, 9 pour les PNJ).
# On compte donc les colonnes de CHAQUE image (largeur ÷ 64). L'ancienne version supposait 13 partout :
# les PNJ étaient découpés de travers (moitié de corps, personnage qui disparaît) = les « images coupées ».
const DECALAGE := Vector2(0, -16) # On remonte le dessin (64 px de haut) pour que les pieds soient en bas de la case.

# Dans les planches LPC : ligne 0 = dos (haut), 1 = gauche, 2 = face (bas), 3 = droite.
const LIGNE_SELON_DIRECTION := {
	Vector2i.UP: 0,
	Vector2i.LEFT: 1,
	Vector2i.DOWN: 2,
	Vector2i.RIGHT: 3,
}

var calques: Array[Sprite2D] = []  # Les images superposées (une par calque).
var ligne := 2                     # La ligne affichée (2 = de face, au départ).
var en_marche := false             # Vrai pendant que le personnage marche.
var temps := 0.0                   # Compteur qui fait avancer les images de marche.
var images_par_seconde := 15.0     # Vitesse des jambes (réglée par le personnage selon sa vitesse).


# Charge les calques d'une animation (ex : "walk") depuis le dossier d'un personnage.
# Les fichiers sont empilés dans l'ordre de leur nom (010 corps, 020 pantalon, 100 cheveux...).
func charger(dossier_personnage: String, animation := "walk") -> void:
	for calque in calques:                                   # On enlève les anciens calques.
		calque.queue_free()
	calques.clear()
	var dossier := dossier_personnage + "/" + animation      # Ex : ".../hero1/standard/walk".
	var fichiers := Array(ResourceLoader.list_directory(dossier)).filter(func(f): return f.ends_with(".png"))
	fichiers.sort()                                          # L'ordre du nom = l'ordre d'empilement.
	var ombres := fichiers.filter(func(f): return "shadow" in f)        # L'ombre doit être tout en dessous...
	var autres := fichiers.filter(func(f): return not "shadow" in f)
	for fichier in ombres + autres:                          # ... puis tous les autres calques.
		var calque := Sprite2D.new()
		calque.texture = load(dossier + "/" + fichier)       # L'image du calque.
		calque.hframes = calque.texture.get_width() / TAILLE_IMAGE    # Nombre de colonnes de CETTE planche...
		calque.vframes = calque.texture.get_height() / TAILLE_IMAGE   # ... et de lignes.
		calque.offset = DECALAGE
		add_child(calque)
		calques.append(calque)
	_afficher(0)                                             # Debout.


# Fait marcher le personnage dans une direction.
func marcher(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]
	en_marche = true


# Arrête le personnage, debout, tourné dans une direction.
func arreter(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]
	en_marche = false
	temps = 0.0                    # Le prochain départ recommence au début du cycle.
	_afficher(0)


# Appelée à chaque image affichée : fait défiler les images de marche.
func _process(delta: float) -> void:
	if en_marche:
		temps += delta * images_par_seconde
		_afficher(1 + int(temps) % IMAGES_MARCHE)    # Une image entre 1 et 8.


# Affiche la même image sur tous les calques (ils restent parfaitement alignés).
func _afficher(colonne: int) -> void:
	for calque in calques:
		calque.frame_coords = Vector2i(colonne, ligne)   # (colonne, ligne) : marche quelle que soit la largeur.
