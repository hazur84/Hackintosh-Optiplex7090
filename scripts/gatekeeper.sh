#!/bin/bash
# =============================================================================
#  gatekeeper.sh — pone «Cualquier sitio» en Privacidad y seguridad
#  (lo mismo que: sudo spctl --master-disable)
#
#     bash gatekeeper.sh            dice cómo está y pregunta si lo desactiva
#     bash gatekeeper.sh estado     solo dice cómo está
#     bash gatekeeper.sh activar    vuelve a activar Gatekeeper
#
#  Pide tu contraseña de la Mac. instalar_apps.sh NO lo necesita: esto es solo
#  para que macOS deje abrir apps sin firma sin preguntar.
# =============================================================================
activo() { spctl --status 2>&1 | grep -q 'assessments enabled'; }
dice() {
  if activo; then echo "Gatekeeper está ACTIVO (solo App Store y desarrolladores identificados)."
  else echo "Gatekeeper está DESACTIVADO («Cualquier sitio»)."; fi
}

case "${1:-desactivar}" in
  estado)
    dice ;;
  activar)
    sudo spctl --master-enable || exit 1
    dice ;;
  desactivar)
    dice
    activo || exit 0
    printf '¿Lo desactivo? macOS dejará abrir apps de cualquier origen. [s/N] '
    read -r r
    case "$r" in s|S) ;; *) echo "No cambié nada."; exit 0;; esac
    sudo spctl --master-disable || exit 1
    dice
    if activo; then
      echo "En macOS 15 o más nuevo hay que confirmarlo a mano: Configuración del"
      echo "Sistema > Privacidad y seguridad > «Permitir aplicaciones de» > Cualquier sitio."
    else
      echo "Para volver a activarlo: bash gatekeeper.sh activar"
    fi ;;
  *)
    echo "Uso: bash $0 [estado|activar]"; exit 1 ;;
esac
