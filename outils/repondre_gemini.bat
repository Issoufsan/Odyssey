@echo off
rem repondre_gemini.bat : rouvre la DERNIÈRE conversation de Gemini dans une fenêtre où tu peux lui écrire.
rem À utiliser pour répondre à ses questions sur l'histoire, les noms, les dialogues (pas le code : c'est Claude).
rem Gemini garde tout le contexte de sa tâche. Pour quitter : tape /exit (ou ferme la fenêtre).
chcp 65001 > nul
cd /d "%~dp0.."
set /p CONV=<outils\gemini_derniere_conversation.txt
echo Conversation Gemini : %CONV%
echo Reponds a ses questions ici. Quand tu as fini : /exit. Puis dis a Claude « j'ai repondu a Gemini ».
agy --conversation %CONV% --sandbox
