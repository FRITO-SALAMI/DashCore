# Muestra: solo se publica lo que pasa las pruebas.
param([int]$Fallos = 0)
if ($Fallos) { throw "$Fallos pruebas fallaron: no se publica" }
Write-Host 'Todo correcto: a publicar'
