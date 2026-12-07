# Dessine le plan de Valcreux (plans/valcreux_plan.png) : sert à valider la carte AVANT de la construire.
from PIL import Image, ImageDraw, ImageFont
import random, math
random.seed(7)
C=16; W,H=52,40; LEG=430
im=Image.new('RGB',(W*C+LEG,H*C),(70,120,60)); d=ImageDraw.Draw(im)
F=ImageFont.truetype('arial.ttf',13); FB=ImageFont.truetype('arialbd.ttf',15); FT=ImageFont.truetype('arialbd.ttf',22)
def px(c): return (c[0]*C, c[1]*C)
for i in range(900):
    x,y=random.randrange(W*C),random.randrange(H*C); r=random.randint(6,18)
    d.ellipse([x-r,y-r,x+r,y+r],fill=random.choice([(66,114,56),(74,126,62),(62,108,52)]))
def arbres(pts):
    for (x,y) in pts:
        r=random.randint(12,22); d.ellipse([x-r,y-r,x+r,y+r],fill=random.choice([(28,64,34),(34,74,38),(24,56,30)]),outline=(18,40,22))
pts=[]
for x in range(0,W*C,14):
    prof=55+30*math.sin(x/90)+random.randint(0,25)
    for y in range(0,int(prof),16): pts.append((x+random.randint(-6,6),y+random.randint(-6,6)))
for y in range(0,H*C,14):
    prof=45+25*math.sin(y/70+1)+random.randint(0,20)
    for x in range(0,int(prof),16): pts.append((x+random.randint(-6,6),y+random.randint(-6,6)))
arbres(pts)
for cx,cy,n in [(48,34,7),(9,33,6),(26,35,4)]:
    arbres([(cx*C+random.randint(-40,40),cy*C+random.randint(-30,30)) for _ in range(n)])
def courbe(p0,p1,p2,p3,n=120):
    return [((1-t)**3*p0[0]+3*(1-t)**2*t*p1[0]+3*(1-t)*t*t*p2[0]+t**3*p3[0],(1-t)**3*p0[1]+3*(1-t)**2*t*p1[1]+3*(1-t)*t*t*p2[1]+t**3*p3[1]) for t in [i/n for i in range(n+1)]]
ruisseau=courbe(px((12,0)),px((9,12)),px((15,26)),px((11,40)))
d.line(ruisseau,fill=(60,110,170),width=30,joint='curve'); d.line(ruisseau,fill=(80,140,200),width=20,joint='curve')
PLACE=(24,19)
chemins=[
 courbe(px(PLACE),px((28,15)),px((28,6)),px((27,0))),          # nord : Lisière / Crypte
 [px(PLACE),px((30,19)),px((40,19)),px((47,18.5)),px((52,18))], # grand-rue vers l'est (droite : maisons alignées)
 courbe(px(PLACE),px((22,27)),px((17,31)),px((15,40))),         # sud : champs et moulin
 courbe(px(PLACE),px((18,16)),px((13,12)),px((8,11))),          # ouest : maison d'Aldren
 [px((37.5,19)),px((37.5,13))],                                     # ruelle vers la chapelle
]
for ch in chemins: d.line(ch,fill=(150,112,70),width=34,joint='curve')
for ch in chemins: d.line(ch,fill=(190,150,98),width=26,joint='curve')
# ponts : là où un chemin croise le ruisseau
for ch in chemins:
    for p in ch:
        q=min(ruisseau,key=lambda r:(r[0]-p[0])**2+(r[1]-p[1])**2)
        if (q[0]-p[0])**2+(q[1]-p[1])**2<20:
            d.rectangle([p[0]-28,p[1]-16,p[0]+28,p[1]+16],fill=(120,80,45),outline=(70,45,25),width=2)
            for k in range(-22,26,8): d.line([p[0]+k,p[1]-16,p[0]+k,p[1]+16],fill=(90,60,32))
            break
d.ellipse([(PLACE[0]-5)*C,(PLACE[1]-4)*C,(PLACE[0]+5)*C,(PLACE[1]+4)*C],fill=(160,150,135),outline=(110,100,90),width=3)
# bâtiments (n°, x, y, largeur, hauteur, entrable) : y+hauteur = bas du mur (la porte est en bas).
bat=[
 (1, 4,7,6,5,True),                                      # Aldren, à l'écart après le pont
 (4,17,10,5,4,True),(10,23,10,4,4,False),                # deux maisons côte à côte au nord-ouest de la place
 (2,29,12,7,5,True),(6,35,7,5,6,True),(11,41,13,4,4,False),(9,46,13,4,4,False),   # rang nord de la grand-rue
 (3,29,21,6,4,True),(8,36,21,4,4,False),(12,41,21,4,4,False),(13,46,21,4,4,False),# rang sud de la grand-rue
 (5,17,22,5,4,True),(7,19,27,5,4,False),                 # au sud-ouest de la place, le long du chemin du sud
]
for n,x,y,w,h,ent in bat:
    d.rectangle([x*C+4,y*C+4,(x+w)*C+4,(y+h)*C+4],fill=(30,40,25))
    d.rectangle([x*C,y*C,(x+w)*C,(y+h)*C],fill=(150,70,50) if ent else (125,95,70),outline=(50,25,15),width=2)
    d.rectangle([x*C,(y+h)*C-C,(x+w)*C,(y+h)*C],fill=(225,205,160),outline=(50,25,15),width=1)
    dx=x+w//2; d.rectangle([dx*C+3,(y+h)*C-C+3,dx*C+C-3,(y+h)*C],fill=(90,50,25))
    cx,cy=(x+w/2)*C,(y+h/2-0.6)*C; t=str(n); tw=d.textlength(t,font=FB)
    d.ellipse([cx-12,cy-12,cx+12,cy+12],fill=(255,240,200),outline=(0,0,0)); d.text((cx-tw/2,cy-9),t,font=FB,fill=(0,0,0))
def rond(c,col,r=7):
    d.ellipse([c[0]*C-r,c[1]*C-r,c[0]*C+r,c[1]*C+r],fill=col,outline=(0,0,0))
rond(PLACE,(90,90,110),11); d.text((PLACE[0]*C-14,PLACE[1]*C+12),"puits",font=F,fill=(0,0,0))
for c in [(20,16),(28,16),(20,22),(28,22),(32,20),(38,18),(44,20),(13,12),(37.5,15)]: rond(c,(255,200,60),5)
d.rectangle([26*C,17*C,27*C,18*C],fill=(120,80,40)); d.text((27*C+3,17*C-2),"tableau",font=F,fill=(0,0,0))
for i in range(3): d.rectangle([(21+i*2)*C,20.5*C,(22+i*2)*C,21.5*C],fill=(200,60,60),outline=(0,0,0))
d.rectangle([41*C,4*C,49*C,10*C],outline=(80,70,60),width=2)
for i in range(7): d.rectangle([(42+i)*C,(5+i%2*2)*C,(42+i)*C+8,(5+i%2*2)*C+12],fill=(150,150,150))
d.text((41*C,10*C+2),"cimetière",font=F,fill=(0,0,0))
d.rectangle([4*C,13*C,9*C,17*C],fill=(120,95,50),outline=(80,60,30),width=2)
for i in range(3): d.line([4*C+4,(14+i*1.2)*C,9*C-4,(14+i*1.2)*C],fill=(80,130,50),width=4)
d.text((4*C,17*C+2),"potager d'Aldren",font=F,fill=(0,0,0))
d.rectangle([36*C,27*C,45*C,33*C],outline=(130,90,50),width=3); d.text((36*C,33*C+2),"enclos (moutons)",font=F,fill=(0,0,0))
def fleche(c,txt,ang,gauche=False):
    x,y=c[0]*C,c[1]*C; d.regular_polygon((x,y,16),3,rotation=ang,fill=(255,255,255),outline=(0,0,0))
    d.text((x-205 if gauche else x+20,y+14 if gauche else y-8),txt,font=FB,fill=(255,255,255),stroke_width=3,stroke_fill=(0,0,0))
fleche((27,1.2),"Lisière / Bois des Murmures (Crypte)",0)
fleche((50.8,18),"Vieille Route > Hautegarde",-90,True)
fleche((15,38.8),"Champs et moulin",180)
X=W*C+16; d.rectangle([W*C,0,W*C+LEG,H*C],fill=(235,225,200))
d.text((X,12),"VALCREUX  (plan v2 - zone 1/3)",font=FT,fill=(60,30,10))
d.text((X,42),"~52 x 40 cases. Rouge = on peut entrer.",font=F,fill=(0,0,0))
L=["1  Maison de Maître Aldren (à l'écart, après le pont)","2  Auberge « La Lanterne Basse »","3  Forge de Brunn (fumée, braises)","4  Boulangerie de Mère Odile","5  Échoppe de Tessa (marchande)","6  Chapelle de l'Aube (près du cimetière)","7  Maison du doyen Hallec (fermée)","8-13  Maisons des villageois (fermées,","      on peut frapper)","",
 "NOUVEAU : maisons plus serrées.","Grand-rue vers l'est : 2 rangs de maisons","   ALIGNÉES face à face.","Ailleurs : maisons groupées par 2, moins","   régulières (aspect naturel).","",
 "Place : puits, tableau des quêtes, étals.","Lanternes (jaune) : allumées la nuit.","Ruisseau + ponts de bois.","",
 "SORTIES (en marchant sur le bord) :","  Nord : Lisière > Bois des Murmures > Crypte","  Est : Vieille Route > Hautegarde (long trajet)","  Sud : Champs, rivière, moulin (zone 2)"]
y=70
for l in L: d.text((X,y),l,font=F,fill=(0,0,0)); y+=19
im.save('plans/valcreux_plan_v2.png')
