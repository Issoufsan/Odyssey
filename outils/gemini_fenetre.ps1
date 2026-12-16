# gemini_fenetre.ps1 : la fenetre "Suivi Gemini" (montre le journal en direct). Ouverte par gemini.sh.
param([string]$Journal)                                   # le fichier du journal
$Host.UI.RawUI.WindowTitle = 'Suivi Gemini'               # le titre (gemini.sh le cherche pour n'ouvrir qu'une fenetre)
[Console]::OutputEncoding = [Text.Encoding]::UTF8         # les accents s'affichent bien
python outils/gemini_tableau.py $Journal                 # le tableau de bord en couleurs (16/12)
if ($LASTEXITCODE -ne 0) { Get-Content -Wait -Tail 40 -Encoding UTF8 $Journal }   # s'il ne marche pas : l'ancienne liste
