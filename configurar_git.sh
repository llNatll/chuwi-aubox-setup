#!/bin/bash
# ============================================================
#  CONFIGURADOR DE GIT + GITHUB
#  Chuwi AuBox / Ubuntu 24.04 LTS
# ============================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()   { echo -e "${GREEN}[OK]${NC} $1"; }
log()  { echo -e "${BLUE}[INFO]${NC} $1"; }
warn() { echo -e "${YELLOW}[AVISO]${NC} $1"; }

echo ""
echo "============================================================"
echo "   CONFIGURACIÓN DE GIT + GITHUB"
echo "============================================================"
echo ""

# ── Paso 1: Datos del usuario ──
read -p "Tu nombre (aparecerá en tus commits): " GIT_NAME
read -p "Tu email de GitHub: " GIT_EMAIL

echo ""
log "Configurando Git con tu identidad..."

git config --global user.name "$GIT_NAME"
git config --global user.email "$GIT_EMAIL"

# ── Paso 2: Configuraciones recomendadas ──
log "Aplicando configuraciones recomendadas..."

# Rama por defecto: main (estándar moderno)
git config --global init.defaultBranch main

# Editor por defecto: VS Code (ya lo tienes instalado)
git config --global core.editor "code --wait"

# Colores en la terminal
git config --global color.ui auto

# Evitar problemas con saltos de línea Windows/Linux
git config --global core.autocrlf input

# Credential helper para que no pida contraseña cada vez
git config --global credential.helper store

ok "Git configurado."

# ── Paso 3: Mostrar la configuración ──
echo ""
echo "  Tu configuración de Git:"
echo "  ─────────────────────────"
echo "  Nombre:  $(git config --global user.name)"
echo "  Email:   $(git config --global user.email)"
echo "  Rama:    $(git config --global init.defaultBranch)"
echo "  Editor:  $(git config --global core.editor)"
echo ""

# ── Paso 4: Autenticación con GitHub ──
echo "============================================================"
echo "   AUTENTICACIÓN CON GITHUB"
echo "============================================================"
echo ""
log "Ahora vamos a conectar tu terminal con tu cuenta de GitHub."
log "Se abrirá un proceso interactivo. Sigue estos pasos:"
echo ""
echo "  1. Selecciona: GitHub.com"
echo "  2. Protocolo:  HTTPS"
echo "  3. Autenticar: Login with a web browser"
echo "  4. Te dará un código → pégalo en la web que se abre"
echo ""
read -p "¿Listo para autenticarte? (s/n): " confirm
if [[ "$confirm" == "s" || "$confirm" == "S" ]]; then
    gh auth login
else
    warn "Puedes autenticarte después ejecutando: gh auth login"
fi

echo ""
echo "============================================================"
echo -e "${GREEN}   ✅ CONFIGURACIÓN COMPLETADA${NC}"
echo "============================================================"
echo ""
echo "  Comandos básicos de Git que vas a usar:"
echo "  ────────────────────────────────────────"
echo "  git init              → Iniciar un proyecto nuevo"
echo "  git add .             → Preparar cambios para guardar"
echo "  git commit -m \"msg\"   → Guardar una 'foto' del proyecto"
echo "  git push              → Subir cambios a GitHub"
echo "  git pull              → Descargar cambios desde GitHub"
echo "  git status            → Ver qué archivos cambiaron"
echo "  git log --oneline     → Ver historial de cambios"
echo ""
echo "  Para crear tu primer repositorio en GitHub:"
echo "  mkdir mi-proyecto && cd mi-proyecto"
echo "  git init"
echo "  gh repo create mi-proyecto --public --source=. --push"
echo "============================================================"
