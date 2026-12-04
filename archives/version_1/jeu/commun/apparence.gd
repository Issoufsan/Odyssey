# apparence.gd : affiche un personnage LPC en superposant ses calques
# (corps, tête, cheveux, vêtements...) et anime la marche.
# Ce script resservira pour les PNJ : il suffira de lui donner un autre dossier.

class_name Apparence  # Donne un nom à ce script, pour pouvoir l'utiliser ailleurs sous le nom "Apparence".
extends Node2D        # Node2D = un élément qui a une position dans le monde 2D.

# Dossier du personnage (celui qui contient "walk", "idle", etc.).
# @export permet de changer cette valeur directement dans l'éditeur Godot, sans toucher au code.
# Il est vide ici : chaque personnage (héros, PNJ) donne le sien dans sa propre scène.
@export_dir var dossier_personnage: String = ""

const COLONNES := 13            # Une planche LPC fait 13 images de large...
const LIGNES := 4               # ... et 4 de haut (une ligne par direction).
const IMAGES_MARCHE := 8        # La marche utilise les images 1 à 8 (l'image 0 = debout, immobile).
var vitesse_animation := 15.0  # Images de marche par seconde (réglé par le personnage selon sa vitesse : les pieds suivent le sol).
const DECALAGE := Vector2(0, -12) # Remonte le dessin pour que les pieds tombent en bas de la case.

# Dans les planches LPC : ligne 0 = dos (haut), 1 = gauche, 2 = face (bas), 3 = droite.
const LIGNE_SELON_DIRECTION := {
	Vector2i.UP: 0,     # Regarde vers le haut  -> ligne 0
	Vector2i.LEFT: 1,   # Regarde vers la gauche -> ligne 1
	Vector2i.DOWN: 2,   # Regarde vers le bas   -> ligne 2
	Vector2i.RIGHT: 3,  # Regarde vers la droite -> ligne 3
}

var calques: Array[Sprite2D] = []  # La liste des images superposées (une par calque).
var en_marche := false             # Vrai pendant que le personnage marche.
var ligne := 2                     # Ligne de la planche à afficher (2 = face, au départ).
var temps_animation := 0.0         # Compteur qui fait avancer les images de la marche.


# Appelée une fois au démarrage : on charge les calques de l'animation de marche.
func _ready() -> void:
	if dossier_personnage != "":     # Seulement si un dossier a été indiqué.
		charger_animation("walk")


# Charge tous les calques (fichiers .png) d'une animation, par exemple "walk".
# Changer d'équipement plus tard = ajouter ou retirer un fichier dans ce dossier.
func charger_animation(nom_animation: String) -> void:
	for calque in calques:      # On supprime d'abord les anciens calques s'il y en avait.
		calque.queue_free()     # queue_free() = "supprime cet élément dès que possible".
	calques.clear()             # On vide la liste.

	var dossier := dossier_personnage + "/" + nom_animation  # Ex : ".../hero1/standard/walk"
	var fichiers: Array = []                                  # Liste des images trouvées.
	for fichier in ResourceLoader.list_directory(dossier):    # On parcourt le contenu du dossier.
		if fichier.ends_with(".png"):                         # On ne garde que les images .png.
			fichiers.append(fichier)
	fichiers.sort()  # Tri par nom : le numéro au début (010, 020, 100...) donne l'ordre d'empilement.

	# L'ombre doit être dessinée tout en dessous, donc on la met en premier.
	var ombres := fichiers.filter(func(f): return "shadow" in f)       # Les fichiers d'ombre.
	var autres := fichiers.filter(func(f): return not "shadow" in f)   # Tous les autres.

	for fichier in ombres + autres:                  # Pour chaque calque, de bas en haut :
		var calque := Sprite2D.new()                 # on crée une image,
		calque.texture = load(dossier + "/" + fichier)  # on lui donne le fichier .png,
		calque.hframes = COLONNES                    # on indique qu'elle est découpée en 13 colonnes,
		calque.vframes = LIGNES                      # et en 4 lignes,
		calque.offset = DECALAGE                     # on la remonte un peu (pieds en bas de la case),
		add_child(calque)                            # on l'ajoute au personnage (elle devient visible),
		calques.append(calque)                       # et on la garde dans la liste.
	_mettre_a_jour_image(0)                          # On affiche la première image (debout).


# Appelée à chaque image du jeu (environ 60 fois par seconde). "delta" = temps écoulé depuis la dernière fois.
func _process(delta: float) -> void:
	if en_marche:                                       # Si le personnage marche :
		temps_animation += delta * vitesse_animation    # on fait avancer le compteur,
		var image := 1 + int(temps_animation) % IMAGES_MARCHE  # on choisit une image entre 1 et 8,
		_mettre_a_jour_image(image)                     # et on l'affiche.


# Fait marcher le personnage dans une direction (animation de marche).
func jouer_marche(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]  # On choisit la bonne ligne selon la direction.
	en_marche = true                          # On active l'animation de marche.


# Arrête le personnage, debout, tourné dans une direction.
func afficher_immobile(direction: Vector2i) -> void:
	ligne = LIGNE_SELON_DIRECTION[direction]  # On choisit la bonne ligne selon la direction.
	en_marche = false                         # On coupe l'animation de marche.
	temps_animation = 0.0                     # On remet le compteur à zéro pour le prochain départ.
	_mettre_a_jour_image(0)                   # On affiche l'image 0 (debout).


# Affiche la même image sur tous les calques, pour qu'ils restent parfaitement alignés.
func _mettre_a_jour_image(colonne: int) -> void:
	for calque in calques:                         # Pour chaque calque :
		calque.frame = ligne * COLONNES + colonne  # numéro de l'image = ligne × 13 + colonne.
