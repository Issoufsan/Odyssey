// palette.gdshader : RECOLORE un calque LPC en remplaçant ses couleurs « de base » par d'autres.
// Les calques du créateur sont dessinés avec des couleurs fixes (peau claire, cheveux orange, tissu blanc,
// yeux bleus). Chaque pixel proche d'une couleur de base (« sources ») prend la couleur choisie (« cibles »).
// Exemple : les 6 tons de peau claire deviennent les 6 tons de peau foncée ; ombres et reflets restent en place.

shader_type canvas_item;                 // Un shader pour le dessin 2D (Sprite2D).

const int MAXIMUM = 12;                  // Au plus 12 couleurs remplacées par calque (peau 6 + yeux 3 = 9).
const float TOLERANCE = 0.035;           // Écart toléré (≈ 9 sur 255) : rattrape les pixels presque pareils du bord.

uniform int nombre = 0;                  // Combien de couleurs sont à remplacer (0 = aucune).
uniform vec3 sources[MAXIMUM];           // Les couleurs de base du dessin.
uniform vec3 cibles[MAXIMUM];            // Les couleurs qui les remplacent (même ordre).

varying vec4 teinte;                     // La teinte du Sprite2D (modulate), gardée pour la fin.

void vertex() {
	teinte = COLOR;                      // On note la teinte du sprite (sinon elle serait perdue).
}

void fragment() {
	vec4 pixel = texture(TEXTURE, UV);   // La couleur d'origine du pixel.
	float meilleur = TOLERANCE;          // Le plus petit écart trouvé (au départ : la limite).
	int trouve = -1;                     // La couleur de base la plus proche (-1 = aucune).
	for (int i = 0; i < MAXIMUM; i++) {  // On essaie chaque couleur de base...
		if (i >= nombre) {               // ... seulement celles qui sont utilisées.
			break;
		}
		float ecart = distance(pixel.rgb, sources[i]);   // L'écart entre le pixel et cette couleur.
		if (ecart < meilleur) {          // Plus proche que les autres : on la retient.
			meilleur = ecart;
			trouve = i;
		}
	}
	if (trouve >= 0) {                   // Une couleur de base reconnue :
		pixel.rgb = cibles[trouve];      // on la remplace par la couleur choisie.
	}
	COLOR = pixel * teinte;              // Le résultat, avec la teinte du sprite (fondus, etc.).
}
