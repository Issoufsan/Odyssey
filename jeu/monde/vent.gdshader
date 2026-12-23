// vent.gdshader : balancement doux au vent en pixels nets (herbes, feuillages, fleurs, linge, enseignes).
// Le pied (ou le haut pour un objet suspendu) reste fixe, chaque objet est décalé par sa position monde,
// et le déplacement se fait uniquement par pixels entiers de l'image, sans flou ni débordement d'atlas.

shader_type canvas_item;                                                 // Shader 2D appliqué aux Sprite2D concernés.

uniform float force_vent : hint_range(0.0, 2.0) = 0.2;                   // Force du vent (mise à jour depuis Meteo).
uniform float amplitude : hint_range(0.0, 4.0) = 1.0;                    // Amplitude de base en pixels selon l'objet.
uniform float vitesse : hint_range(0.1, 6.0) = 1.8;                      // Cadence du balancement (en rad/s).
uniform float fixe_haut : hint_range(0.0, 1.0) = 0.0;                    // 0 = pied fixe (herbe, arbre), 1 = haut fixe (linge, enseigne).
uniform vec4 uv_zone = vec4(0.0, 0.0, 1.0, 1.0);                         // Rectangle UV exact dans l'atlas : (u0, v0, du, dv).
uniform vec2 taille_px = vec2(32.0, 32.0);                               // Taille du morceau découpé, en pixels du dessin.

const float MARGE = 3.0;                                                 // Marge horizontale ajoutée au quad pour ne pas couper le bord.

varying vec4 teinte;                                                     // Conserve modulate / self_modulate (transparence des arbres).
varying vec2 pos_base;                                                   // Position monde de l'objet (déphasage entre objets).
varying vec2 coord_px;                                                   // Coordonnée en pixels locaux dans le rectangle du dessin.

void vertex() {                                                          // Pour chaque sommet du quad du sprite :
	teinte = COLOR;                                                      // On garde la teinte et l'opacité du Sprite2D.
	pos_base = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xy;             // Origine monde pour décaler un objet d'un autre.
	float cote_x = (UV.x - uv_zone.x) / max(uv_zone.z, 0.00001);         // 0 à gauche du dessin, 1 à droite.
	float cote_y = (UV.y - uv_zone.y) / max(uv_zone.w, 0.00001);         // 0 en haut du dessin, 1 en bas.
	float elargit = (cote_x * 2.0 - 1.0) * MARGE;                        // On élargit de 3 px à gauche et 3 px à droite.
	VERTEX.x += elargit;                                                 // Étend le quad sans toucher à la position de base.
	coord_px = vec2(cote_x * taille_px.x + elargit, cote_y * taille_px.y);   // Pixel local exact (y compris dans la marge).
}                                                                        // Fin du calcul de sommet.

void fragment() {                                                        // Pour chaque pixel affiché :
	float h = (fixe_haut > 0.5) ? (coord_px.y / max(taille_px.y, 1.0)) : (1.0 - coord_px.y / max(taille_px.y, 1.0));   // Hauteur normalisée depuis l'attache.
	float poids = smoothstep(0.08, 1.0, clamp(h, 0.0, 1.0));             // L'attache (pied ou barre du haut) reste parfaitement fixe.
	float phase = dot(pos_base, vec2(0.17, 0.31));                       // Phase propre à la position de cet objet.
	float t = TIME * vitesse;                                            // Temps du balancement (sans saut lors des fondus météo).
	float onde = sin(t + phase) * 0.7 + sin(t * 2.1 + phase * 1.7) * 0.3;   // Double onde naturelle (brise + petite rafale).
	float decal_px = clamp(round(onde * amplitude * (0.45 + 0.75 * force_vent) * poids), -MARGE, MARGE);   // Déplacement entier en pixels.
	vec2 px_lu = vec2(coord_px.x - decal_px, coord_px.y);                // Pixel source dans la région d'origine.
	if (px_lu.x < 0.0 || px_lu.x >= taille_px.x || px_lu.y < 0.0 || px_lu.y >= taille_px.y) {   // Hors du rectangle du dessin :
		COLOR = vec4(0.0);                                               //   transparent (jamais de fuite vers un sprite voisin).
	} else {                                                             // Dans le rectangle du dessin :
		vec2 uv_lu = uv_zone.xy + (floor(px_lu) + vec2(0.5)) * TEXTURE_PIXEL_SIZE;   // Centre exact du pixel entier (aucun flou).
		COLOR = texture(TEXTURE, uv_lu) * teinte;                        // Couleur nette multipliée par la teinte/opacité du sprite.
	}                                                                    // Fin du choix de pixel.
}                                                                        // Fin du shader de vent.
