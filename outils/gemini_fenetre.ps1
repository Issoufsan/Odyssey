# gemini_fenetre.ps1 : la fenetre "Suivi Gemini" (montre le journal en direct). Ouverte par gemini.sh.
param([string]$Journal)                                   # le fichier du journal
$Host.UI.RawUI.WindowTitle = 'Suivi Gemini'               # le titre (gemini.sh le cherche pour n'ouvrir qu'une fenetre)
[Console]::OutputEncoding = [Text.Encoding]::UTF8         # les accents s'affichent bien
Get-Content -Wait -Tail 40 -Encoding UTF8 $Journal        # les 40 dernieres lignes, puis la suite en direct
