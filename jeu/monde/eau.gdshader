// eau.gdshader : ANIME l'eau des ruisseaux et des étangs (léger courant et petits reflets en pixel art).
// Seuls les pixels vraiment bleus bougent : l'herbe des berges, la terre et les pierres grises du gué restent fixes.
// La position dans le monde raccorde toutes les tuiles sans couture, et la teinte garde le cycle jour/nuit.

shader_type canvas_item;                                                 // Un shader 2D appliqué au calque de tuiles d'eau.

const float VITESSE_COURANT = 9.0;                                       // Vitesse du courant qui descend (en pixels par seconde).
const vec3 COURANT_CLAIR = vec3(0.018, 0.030, 0.036);                    // Petite éclaircie d'une veine d'eau en mouvement.
const vec3 COURANT_PROFOND = vec3(0.022, 0.025, 0.020);                  // Petite ombre d'une veine d'eau un peu plus profonde.
const vec3 REFLET_DOUX = vec3(0.03, 0.06, 0.07);                         // Premier palier cyan-clair au bord d'un reflet.
const vec3 REFLET_VIF = vec3(0.04, 0.07, 0.08);                          // Second palier ajouté au cœur du reflet (+0.07, +0.13, +0.15).

varying vec4 teinte;                                                     // La teinte du calque (lumière du jour ou de la nuit).
varying vec2 pos_monde;                                                  // La position en pixels dans le monde entier.

void vertex() {                                                          // Pour chaque coin d'une tuile du calque :
	teinte = COLOR;                                                      // On garde la teinte de lumière (sinon elle serait perdue).
	pos_monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;              // On calcule la position monde pour raccorder les tuiles.
}                                                                        // Fin du calcul de sommet.

void fragment() {                                                        // Pour chaque pixel affiché à l'écran :
	vec4 pixel = texture(TEXTURE, UV);                                   // On lit la couleur brute de la tuile (avant la nuit).
	bool est_eau = pixel.a > 0.5 && pixel.b > pixel.g + 0.05 && pixel.b > pixel.r + 0.15;   // Vrai seulement sur le bleu de l'eau.
	if (est_eau) {                                                       // On n'anime ni l'herbe des berges ni les pierres du gué :
		vec2 p = floor(pos_monde);                                       // On arrondit au pixel entier pour garder un rendu pixel art net.
		float loin_ecume = 1.0 - smoothstep(0.55, 0.80, pixel.g);        // On adoucit l'effet près de l'écume déjà claire du bord.
		float descend = p.y - TIME * VITESSE_COURANT;                    // Coordonnée qui glisse doucement vers le bas avec le courant.
		float sinueux = sin(p.x * 0.19 + TIME * 0.7) * 1.6;              // Légère ondulation latérale des veines du courant.
		float courant = sin(descend * 0.28 + sinueux) + 0.5 * cos(p.x * 0.33 - descend * 0.14);   // Onde lente du courant.
		float veine_claire = step(0.85, courant);                        // Palier net (0 ou 1) pour les petites veines claires.
		float veine_profonde = 1.0 - step(-0.90, courant);               // Palier net (0 ou 1) pour les creux un peu plus sombres.
		pixel.rgb += (COURANT_CLAIR * veine_claire - COURANT_PROFOND * veine_profonde) * loin_ecume;   // On applique le courant.
		float y_reflet = p.y - TIME * 6.5 + sin(p.x * 0.17 + TIME * 1.1) * 2.4;   // Hauteur des reflets qui dérivent doucement.
		float x_reflet = p.x + sin(p.y * 0.23 - TIME * 1.5) * 2.2 + TIME * 1.3;   // Largeur des reflets qui ondulent sur l'eau.
		float trait_y = cos(y_reflet * 0.85);                            // Bande fine verticale (1 à 2 pixels de haut au sommet).
		float trait_x = cos(x_reflet * 0.34);                            // Bande horizontale plus large (2 à 5 pixels de large).
		float poche = sin(p.x * 0.11 - p.y * 0.09 + TIME * 1.3) + cos(p.x * 0.07 + p.y * 0.13 - TIME * 0.9);   // Espacement naturel.
		float palier_doux = step(0.74, trait_y) * step(0.68, trait_x) * step(0.65, poche);   // Premier palier du trait de reflet.
		float palier_vif = step(0.89, trait_y) * step(0.86, trait_x) * step(0.95, poche);    // Cœur plus clair au centre du trait.
		pixel.rgb += (REFLET_DOUX * palier_doux + REFLET_VIF * palier_vif) * loin_ecume;     // On ajoute les reflets atténués au bord.
		pixel.rgb = clamp(pixel.rgb, vec3(0.0), vec3(1.0));              // On borne la couleur entre 0 et 1 sans dépasser.
	}                                                                    // Les pixels hors de l'eau gardent leur couleur d'origine.
	COLOR = pixel * teinte;                                              // On réapplique la lumière du jour ou de la nuit.
}                                                                        // Fin du shader d'eau.
