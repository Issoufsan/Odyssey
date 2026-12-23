// eau.gdshader : ANIME l'eau des ruisseaux et des étangs (courant, reflets, écume autour des pierres et piles du pont, ronds de pluie).
// Seuls les pixels vraiment bleus bougent : l'herbe des berges, la terre et les pierres grises du gué restent fixes.
// La position dans le monde raccorde toutes les tuiles sans couture, et la teinte garde le cycle jour/nuit.

shader_type canvas_item;                                                 // Un shader 2D appliqué au calque de tuiles d'eau.

const float VITESSE_COURANT = 9.0;                                       // Vitesse du courant qui descend (en pixels par seconde).
const vec3 COURANT_CLAIR = vec3(0.018, 0.030, 0.036);                    // Petite éclaircie d'une veine d'eau en mouvement.
const vec3 COURANT_PROFOND = vec3(0.022, 0.025, 0.020);                  // Petite ombre d'une veine d'eau un peu plus profonde.
const vec3 REFLET_DOUX = vec3(0.03, 0.06, 0.07);                         // Premier palier cyan-clair au bord d'un reflet.
const vec3 REFLET_VIF = vec3(0.04, 0.07, 0.08);                          // Second palier ajouté au cœur du reflet (+0.07, +0.13, +0.15).
const vec3 COULEUR_ECUME = vec3(0.78, 0.91, 0.98);                       // Écume blanche/bleutée autour des pierres et piles du pont.
const vec3 COULEUR_ROND_PLUIE = vec3(0.84, 0.94, 1.0);                   // Ronds clairs des gouttes de pluie sur l'eau.

uniform float intensite_pluie = 0.0;                                     // 0 = temps sec, 0..1 = pluie (ronds d'impact sur l'eau).
uniform vec4 zones_ponts[4];                                             // Zones monde (x0, y0, x1, y1) des piles et appuis de ponts sur l'eau.
uniform int nb_ponts = 0;                                                // Nombre de ponts ou pontons actifs dans la carte.

varying vec4 teinte;                                                     // La teinte du calque (lumière du jour ou de la nuit).
varying vec2 pos_monde;                                                  // La position en pixels dans le monde entier.

void vertex() {                                                          // Pour chaque coin d'une tuile du calque :
	teinte = COLOR;                                                      // On garde la teinte de lumière (sinon elle serait perdue).
	pos_monde = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;              // On calcule la position monde pour raccorder les tuiles.
}                                                                        // Fin du calcul de sommet.

// Petit hasard déterministe à partir d'une coordonnée 2D.
float hasard2d(vec2 c) {
	return fract(sin(dot(c, vec2(127.1, 311.7))) * 43758.5453);
}

// Vrai si le pixel voisin (dans la même tuile 32x32) est une pierre immergée (ni eau, ni herbe, ni terre).
bool est_pierre_voisine(sampler2D tex, vec2 uv_base, vec2 px_size, vec2 dans_tuile, vec2 dec) {
	vec2 pos_test = dans_tuile + dec;
	if (pos_test.x < 0.0 || pos_test.x >= 32.0 || pos_test.y < 0.0 || pos_test.y >= 32.0) {
		return false;                                                    // On ne déborde pas sur la tuile voisine de l'atlas.
	}
	vec4 v = texture(tex, uv_base + dec * px_size);
	if (v.a < 0.5) {
		return false;
	}
	bool v_eau = v.b > v.g + 0.05 && v.b > v.r + 0.15;                   // Eau bleue.
	bool v_herbe = v.g > v.b + 0.04 && v.g > v.r + 0.02;                 // Herbe des berges.
	bool v_terre = v.r > v.b + 0.08;                                     // Terre des berges.
	return !v_eau && !v_herbe && !v_terre;                               // Reste la pierre grise et son contour sombre.
}

void fragment() {                                                        // Pour chaque pixel affiché à l'écran :
	vec4 pixel = texture(TEXTURE, UV);                                   // On lit la couleur brute de la tuile (avant la nuit).
	bool est_eau = pixel.a > 0.5 && pixel.b > pixel.g + 0.05 && pixel.b > pixel.r + 0.15;   // Vrai seulement sur le bleu de l'eau.
	if (est_eau) {                                                       // On n'anime ni l'herbe des berges ni les pierres du gué :
		vec2 p = floor(pos_monde);                                       // On arrondit au pixel entier pour garder un rendu pixel art net.
		vec2 dans_tuile = mod(p, 32.0);                                  // Position locale dans la tuile (0..31) pour éviter les bords d'atlas.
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

		// 1. Écume animée autour des pierres immergées dans le ruisseau :
		bool pierre_1 = est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(1.0, 0.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(-1.0, 0.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, 1.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, -1.0));
		bool pierre_aval = est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, -2.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, -3.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(1.0, -2.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(-1.0, -2.0));
		bool pierre_2 = pierre_aval
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(2.0, 0.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(-2.0, 0.0))
			|| est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, 2.0));
		float onde_pierre = sin(p.y * 0.7 - TIME * 6.5 + p.x * 1.1);
		if (pierre_1 && onde_pierre > -0.60) {
			pixel.rgb = mix(pixel.rgb, COULEUR_ECUME, 0.72);             // Collier d'écume net au ras de la pierre.
		} else if (pierre_2 && onde_pierre > 0.25) {
			pixel.rgb = mix(pixel.rgb, COULEUR_ECUME, 0.45);             // Petits traits d'écume qui dérivent juste autour/en aval.
		}

		// 2. Écume animée autour des piles et du passage sous les ponts :
		for (int i = 0; i < 4; i++) {
			if (i >= nb_ponts) {
				break;
			}
			vec4 zp = zones_ponts[i];
			if (p.x >= zp.x && p.x <= zp.z && p.y >= zp.y && p.y <= zp.w) {
				float dist_haut = (p.y - zp.y) / max(zp.w - zp.y, 1.0);
				float vague_x = sin(p.x * 0.45 + TIME * 1.6) * 0.14;
				float onde_pont = sin(p.y * 0.72 - TIME * 6.8 + sin(p.x * 0.38) * 1.8);
				bool proche_berges = !est_pierre_voisine(TEXTURE, UV, TEXTURE_PIXEL_SIZE, dans_tuile, vec2(0.0, 0.0));
				float appui = (p.x < zp.x + 48.0 || p.x > zp.z - 48.0) ? 0.22 : 0.0;
				if (proche_berges && dist_haut + vague_x < 0.42 && onde_pont > -0.20 - appui) {
					pixel.rgb = mix(pixel.rgb, COULEUR_ECUME, 0.62);     // Écume ondulée au pied des piles du pont.
				} else if (onde_pont > 0.58 - appui * 0.5 && dist_haut < 0.85) {
					pixel.rgb = mix(pixel.rgb, COULEUR_ECUME, 0.34 * (1.0 - dist_haut));   // Petits remous qui filent en aval.
				}
			}
		}

		// 3. Ronds concentriques de pluie sur l'eau quand il pleut :
		if (intensite_pluie > 0.02) {
			vec2 cell = floor(p / 16.0);
			float h1 = hasard2d(cell);
			float h2 = hasard2d(cell + vec2(17.3, 9.1));
			float periode = 1.2 + h1 * 1.1;
			float t_brut = TIME / periode + h2;
			float cycle = floor(t_brut);
			float phase = fract(t_brut);
			float proba = clamp(intensite_pluie * 0.75, 0.0, 0.95);
			if (hasard2d(cell + vec2(cycle * 3.1, cycle * 7.7)) < proba && phase < 0.42) {
				float k = phase / 0.42;
				vec2 centre = cell * 16.0 + vec2(5.0 + hasard2d(cell + vec2(cycle, 1.0)) * 6.0, 5.0 + hasard2d(cell + vec2(2.0, cycle)) * 6.0);
				vec2 d = abs(p - floor(centre));
				float r_ell = length(vec2(d.x, d.y * 1.8));              // Ovale aplati en perspective 3/4.
				float rayon = 0.8 + k * 3.4;
				bool rond = (k < 0.22 && r_ell < 1.1) || (k >= 0.22 && abs(r_ell - rayon) < 0.55);
				if (rond) {
					pixel.rgb = mix(pixel.rgb, COULEUR_ROND_PLUIE, 0.75 * (1.0 - k * 0.75));
				}
			}
		}

		pixel.rgb = clamp(pixel.rgb, vec3(0.0), vec3(1.0));              // On borne la couleur entre 0 et 1 sans dépasser.
	}                                                                    // Les pixels hors de l'eau gardent leur couleur d'origine.
	COLOR = pixel * teinte;                                              // On réapplique la lumière du jour ou de la nuit.
}                                                                        // Fin du shader d'eau.
