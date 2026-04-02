# Chuwi AuBox — Setup & Configuración

Scripts de configuración y optimización para **Chuwi AuBox** con AMD Ryzen 7 8745HS y Ubuntu 24.04 LTS.

## ¿Qué hay aquí?

| Script | Descripción |
|--------|-------------|
| `instalar_apps.sh` | Instala todas las aplicaciones (VS Code, Obsidian, Proton Suite, etc.) |
| `verificar_apps.sh` | Verifica qué apps se instalaron correctamente y arregla iconos |
| `configurar_git.sh` | Configura Git + autenticación con GitHub |

## Hardware verificado

- **CPU:** AMD Ryzen 7 8745HS (Zen 4, 8C/16T, confirmado genuino con AVX-512)
- **GPU:** AMD Radeon 780M (integrada)
- **OS:** Ubuntu 24.04 LTS (kernel 6.17)

## Notas

- Se aplicaron fixes al driver `amdgpu` vía GRUB para estabilizar la GPU
- Parámetros GRUB: `amdgpu.dcdebugmask=0x10 amdgpu.gpu_recovery=1`
- Firmware AMD actualizado para evitar cuelgues de pantalla

## Uso

```bash
# Dar permisos y ejecutar
chmod +x *.sh

# Instalar aplicaciones
./instalar_apps.sh

# Verificar instalación
./verificar_apps.sh

# Configurar Git
./configurar_git.sh
```
