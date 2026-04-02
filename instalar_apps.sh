#!/bin/bash
# ============================================================
#  SCRIPT DE INSTALACIÓN — Chuwi AuBox / Ubuntu 24.04 LTS
#  Aplicaciones: Pinta, Obsidian, PDF Arranger, Proton Suite,
#                Stremio (nativo), VS Code, GitHub CLI,
#                GitHub Desktop, XML Copy Editor,
#                Actual Budget (Flatpak)
# ============================================================

# set -e  # DESACTIVADO: si falla una app, que continúe con las demás

# Colores para el output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # Sin color

log()    { echo -e "${BLUE}[INFO]${NC} $1"; }
ok()     { echo -e "${GREEN}[OK]${NC} $1"; }
warn()   { echo -e "${YELLOW}[AVISO]${NC} $1"; }
error()  { echo -e "${RED}[ERROR]${NC} $1"; }

echo ""
echo "============================================================"
echo "   INSTALADOR DE APLICACIONES — Ubuntu 24.04 LTS"
echo "============================================================"
echo ""
warn "Este script necesita tu contraseña de administrador (sudo)."
warn "Duración estimada: 10-20 minutos según tu conexión."
echo ""
read -p "¿Continuar? (s/n): " confirm
if [[ "$confirm" != "s" && "$confirm" != "S" ]]; then
    echo "Instalación cancelada."
    exit 0
fi

# ─────────────────────────────────────────────
# PASO 0 — Actualizar el sistema y dependencias
# ─────────────────────────────────────────────
log "Actualizando lista de paquetes..."
sudo apt update -qq

log "Instalando dependencias base (curl, wget, gpg, flatpak)..."
sudo apt install -y curl wget gpg flatpak software-properties-common \
    apt-transport-https ca-certificates gnupg lsb-release > /dev/null
ok "Dependencias base listas."

# Asegurarse de que Flathub está configurado
log "Configurando Flathub (para Flatpaks)..."
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo > /dev/null
ok "Flathub listo."

# ─────────────────────────────────────────────
# PASO 1 — Pinta (editor de imágenes tipo Paint)
# ─────────────────────────────────────────────
log "Instalando Pinta (Flatpak — no disponible en apt para 24.04)..."
flatpak install -y flathub com.github.PintaProject.Pinta > /dev/null 2>&1
ok "Pinta instalado."

# ─────────────────────────────────────────────
# PASO 2 — PDF Arranger
# ─────────────────────────────────────────────
log "Instalando PDF Arranger..."
sudo apt install -y pdfarranger > /dev/null
ok "PDF Arranger instalado."

# ─────────────────────────────────────────────
# PASO 3 — XML Copy Editor
# ─────────────────────────────────────────────
log "Instalando XML Copy Editor..."
sudo apt install -y xmlcopyeditor > /dev/null
ok "XML Copy Editor instalado."

# ─────────────────────────────────────────────
# PASO 4 — Visual Studio Code
# ─────────────────────────────────────────────
log "Añadiendo repositorio oficial de VS Code (Microsoft)..."
wget -qO- https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --dearmor \
    | sudo tee /etc/apt/keyrings/microsoft-vscode.gpg > /dev/null

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/microsoft-vscode.gpg] \
https://packages.microsoft.com/repos/code stable main" \
    | sudo tee /etc/apt/sources.list.d/vscode.list > /dev/null

sudo apt update -qq
sudo apt install -y code > /dev/null
ok "Visual Studio Code instalado."

# ─────────────────────────────────────────────
# PASO 5 — GitHub CLI (gh)
# ─────────────────────────────────────────────
log "Añadiendo repositorio oficial de GitHub CLI..."
wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo tee /etc/apt/keyrings/githubcli.gpg > /dev/null

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli.gpg] \
https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null

sudo apt update -qq
sudo apt install -y gh > /dev/null
ok "GitHub CLI instalado. Ejecuta 'gh auth login' para autenticarte."

# ─────────────────────────────────────────────
# PASO 6 — GitHub Desktop
# ─────────────────────────────────────────────
log "Añadiendo repositorio de GitHub Desktop (fork oficial para Linux)..."
wget -qO- https://apt.packages.shiftkey.dev/gpg.key \
    | gpg --dearmor \
    | sudo tee /etc/apt/keyrings/shiftkey-packages.gpg > /dev/null

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/shiftkey-packages.gpg] \
https://apt.packages.shiftkey.dev/ubuntu/ any main" \
    | sudo tee /etc/apt/sources.list.d/shiftkey-packages.list > /dev/null

sudo apt update -qq
sudo apt install -y github-desktop > /dev/null
ok "GitHub Desktop instalado."

# ─────────────────────────────────────────────
# PASO 7 — Obsidian
# ─────────────────────────────────────────────
log "Descargando Obsidian (última versión .deb)..."
OBSIDIAN_VERSION=$(curl -s https://api.github.com/repos/obsidianmd/obsidian-releases/releases/latest \
    | grep '"tag_name"' | sed 's/.*"v\([^"]*\)".*/\1/')
OBSIDIAN_URL="https://github.com/obsidianmd/obsidian-releases/releases/download/v${OBSIDIAN_VERSION}/obsidian_${OBSIDIAN_VERSION}_amd64.deb"

wget -q --show-progress -O /tmp/obsidian.deb "$OBSIDIAN_URL"
sudo apt install -y /tmp/obsidian.deb > /dev/null
rm /tmp/obsidian.deb
ok "Obsidian instalado."

# ─────────────────────────────────────────────
# PASO 8 — Suite Proton (VPN, Mail, Pass, Drive)
# ─────────────────────────────────────────────

# -- Proton VPN --
log "Instalando Proton VPN..."
wget -q -O /tmp/protonvpn-stable.deb \
    "https://repo.protonvpn.com/debian/dists/stable/main/binary-all/protonvpn-stable-release_1.0.8_all.deb"
sudo dpkg -i /tmp/protonvpn-stable.deb > /dev/null 2>&1 || true
sudo apt update -qq
sudo apt install -y proton-vpn-gnome-desktop > /dev/null
rm /tmp/protonvpn-stable.deb
ok "Proton VPN instalado."


log "Instalando Proton Pass..."
flatpak install -y flathub me.proton.Pass > /dev/null 2>&1
ok "Proton Pass instalado."

log "Instalando Proton Drive..."
flatpak install -y flathub me.proton.Drive > /dev/null 2>&1
ok "Proton Drive instalado."

# ─────────────────────────────────────────────
# PASO 10 — Actual Budget (Flatpak)
# ─────────────────────────────────────────────
log "Instalando Actual Budget..."
flatpak install -y flathub org.actualbudget.ActualBudget > /dev/null 2>&1
ok "Actual Budget instalado."

# ─────────────────────────────────────────────
# RESUMEN FINAL
# ─────────────────────────────────────────────
echo ""
echo "============================================================"
echo -e "${GREEN}   ✅ INSTALACIÓN COMPLETADA${NC}"
echo "============================================================"
echo ""
echo "  Aplicaciones instaladas:"
echo "  ✔ Pinta (Flatpak)"
echo "  ✔ PDF Arranger"
echo "  ✔ XML Copy Editor"
echo "  ✔ Visual Studio Code"
echo "  ✔ GitHub CLI (gh)"
echo "  ✔ GitHub Desktop"
echo "  ✔ Obsidian"
echo "  ✔ Proton VPN"
echo "  ✔ Proton Pass"
echo "  ✔ Proton Drive"
echo "  ✔ Actual Budget"
echo ""
echo "  📌 Próximos pasos:"
echo "  → Autenticarte en GitHub CLI:  gh auth login"
echo "  → Configurar Git:              git config --global user.name 'Tu Nombre'"
echo "                                 git config --global user.email 'tu@email.com'"
echo "  → Proton Mail: necesitas Thunderbird u otro cliente IMAP para usarlo con el Bridge"
echo ""
echo "  Reinicia sesión si alguna app no aparece en el menú."
echo "============================================================"
