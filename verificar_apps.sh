#!/bin/bash
# ============================================================
#  VERIFICADOR DE INSTALACIONES + FIX ICONOS FLATPAK
#  Chuwi AuBox / Ubuntu 24.04 LTS
# ============================================================

GREEN='\033[0;32m'
RED='\033[0;31m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

ok()    { echo -e "  ${GREEN}✔${NC} $1"; }
fail()  { echo -e "  ${RED}✘${NC} $1"; }
log()   { echo -e "${BLUE}[INFO]${NC} $1"; }
warn()  { echo -e "${YELLOW}[AVISO]${NC} $1"; }

echo ""
echo "============================================================"
echo "   VERIFICACIÓN DE APLICACIONES INSTALADAS"
echo "============================================================"
echo ""

# ── APT packages ──
echo -e "${BLUE}── Paquetes APT ──${NC}"

check_apt() {
    if dpkg -l "$1" 2>/dev/null | grep -q "^ii"; then
        ok "$2"
    else
        fail "$2 — NO instalado"
    fi
}

check_apt "code"             "Visual Studio Code"
check_apt "pdfarranger"      "PDF Arranger"
check_apt "xmlcopyeditor"    "XML Copy Editor"
check_apt "gh"               "GitHub CLI"
check_apt "github-desktop"   "GitHub Desktop"
check_apt "obsidian"         "Obsidian (deb)"
check_apt "proton-vpn-gnome-desktop" "Proton VPN"

echo ""
echo -e "${BLUE}── Flatpaks ──${NC}"

check_flatpak() {
    if flatpak list --app 2>/dev/null | grep -qi "$1"; then
        ok "$2"
    else
        fail "$2 — NO instalado"
    fi
}

check_flatpak "com.github.PintaProject.Pinta"  "Pinta"
check_flatpak "me.proton.Pass"                  "Proton Pass"
check_flatpak "me.proton.Drive"                 "Proton Drive"
check_flatpak "org.actualbudget.ActualBudget"   "Actual Budget"

# ── Verificar si Obsidian existe como Snap (a veces se instala así) ──
echo ""
echo -e "${BLUE}── Snaps (por si acaso) ──${NC}"
if snap list 2>/dev/null | grep -qi obsidian; then
    ok "Obsidian (snap)"
else
    echo -e "  — No hay Obsidian como snap (normal si se instaló por .deb)"
fi

# ── Fix iconos Flatpak ──
echo ""
echo "============================================================"
echo "   ARREGLANDO ICONOS DE FLATPAKS"
echo "============================================================"
echo ""

log "Exportando iconos de Flatpak al sistema..."

# Flatpak guarda sus .desktop en estos sitios — aseguramos que el sistema los vea
FLATPAK_EXPORTS="/var/lib/flatpak/exports/share"
USER_FLATPAK_EXPORTS="$HOME/.local/share/flatpak/exports/share"

# Crear symlinks si no existen para que GNOME vea los iconos
for EXPORT_DIR in "$FLATPAK_EXPORTS" "$USER_FLATPAK_EXPORTS"; do
    if [ -d "$EXPORT_DIR/applications" ]; then
        log "Encontrado: $EXPORT_DIR/applications"
        # Copiar .desktop files al directorio local del usuario
        for desktop_file in "$EXPORT_DIR/applications/"*.desktop; do
            if [ -f "$desktop_file" ]; then
                cp "$desktop_file" "$HOME/.local/share/applications/" 2>/dev/null
            fi
        done
    fi
done

# Asegurar que los directorios de iconos de Flatpak estén accesibles
for EXPORT_DIR in "$FLATPAK_EXPORTS" "$USER_FLATPAK_EXPORTS"; do
    if [ -d "$EXPORT_DIR/icons" ]; then
        log "Iconos Flatpak encontrados en: $EXPORT_DIR/icons"
    fi
done

# Actualizar la caché de iconos del sistema
log "Actualizando caché de iconos..."
gtk-update-icon-cache -f /usr/share/icons/hicolor/ 2>/dev/null || true
sudo gtk-update-icon-cache -f /usr/share/icons/hicolor/ 2>/dev/null || true

# Actualizar la base de datos de aplicaciones de GNOME
log "Actualizando base de datos de aplicaciones..."
update-desktop-database "$HOME/.local/share/applications/" 2>/dev/null || true

# ── Verificar .desktop files de Obsidian ──
echo ""
echo -e "${BLUE}── Diagnóstico de Obsidian ──${NC}"

OBSIDIAN_DESKTOP=$(find /usr/share/applications/ "$HOME/.local/share/applications/" \
    /var/lib/flatpak/exports/share/applications/ \
    /var/lib/snapd/desktop/applications/ \
    -name "*obsidian*" -o -name "*Obsidian*" 2>/dev/null)

if [ -n "$OBSIDIAN_DESKTOP" ]; then
    ok "Archivo .desktop de Obsidian encontrado:"
    echo "$OBSIDIAN_DESKTOP" | while read f; do echo "     → $f"; done
else
    fail "No se encontró archivo .desktop de Obsidian"
    echo ""
    warn "Obsidian puede no haberse instalado correctamente."
    warn "Solución: reinstalar con estos comandos:"
    echo ""
    echo "  # Obtener la última versión:"
    echo '  OBSIDIAN_VERSION=$(curl -s https://api.github.com/repos/obsidianmd/obsidian-releases/releases/latest \'
    echo "      | grep '\"tag_name\"' | sed 's/.*\"v\([^\"]*\)\".*/\1/')"
    echo ""
    echo '  # Descargar e instalar:'
    echo '  wget -O /tmp/obsidian.deb "https://github.com/obsidianmd/obsidian-releases/releases/download/v${OBSIDIAN_VERSION}/obsidian_${OBSIDIAN_VERSION}_amd64.deb"'
    echo '  sudo apt install -y /tmp/obsidian.deb'
fi

# ── Verificar que Obsidian se puede lanzar ──
OBSIDIAN_BIN=$(which obsidian 2>/dev/null)
if [ -n "$OBSIDIAN_BIN" ]; then
    ok "Binario de Obsidian encontrado: $OBSIDIAN_BIN"
else
    # Buscar en sitios comunes
    for path in /usr/bin/obsidian /opt/Obsidian/obsidian /snap/bin/obsidian; do
        if [ -x "$path" ]; then
            ok "Binario de Obsidian encontrado: $path"
            OBSIDIAN_BIN="$path"
            break
        fi
    done
    if [ -z "$OBSIDIAN_BIN" ]; then
        fail "Binario de Obsidian no encontrado en el sistema"
    fi
fi

echo ""
echo "============================================================"
echo -e "${GREEN}   ✅ VERIFICACIÓN COMPLETADA${NC}"
echo "============================================================"
echo ""
echo "  Si falta alguna app, puedes reinstalarla individualmente."
echo "  Si los iconos Flatpak no aparecen, cierra sesión y vuelve"
echo "  a entrar (o reinicia)."
echo "============================================================"
