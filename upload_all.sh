#!/bin/bash
GREEN='\033[0;32m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'
BOLD='\033[1m'
CHECK="✔"
CROSS="✖"
ROCKET="🚀"

BASE_DIR=$(pwd)
COMMIT_MSG="auto script upload"

# Directorio | Repo
repos=(
    "scripts|bandits_scripts"
    "banditsesp|bandits_website"
    "bandits_bot|bandits_bot"
    ".github_profile|.github"
)

clear
echo -e "\n${BLUE}${BOLD}╔════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}${BOLD}║   ${ROCKET}  BANDITS INFRASTRUCTURE UPLOADER   ${NC}"
echo -e "${BLUE}${BOLD}╚════════════════════════════════════════════════════════╝${NC}\n"

echo -e "${CYAN}Fecha:${NC} $(date)"
echo -e "${CYAN}Directorio:${NC} $BASE_DIR"
echo -e "${CYAN}Mensaje:${NC} $COMMIT_MSG"
echo -e "\n${BOLD}Iniciando secuencia de lanzamiento...${NC}\n"

for val in "${repos[@]}"; do
    IFS="|" read -r folder remote <<< "$val"
    
    target_path="$BASE_DIR/$folder"
    remote_url="https://github.com/BanditsEsp/$remote.git"

    echo -e "${CYAN}${BOLD}📂 Procesando: ${NC}${YELLOW}$folder${NC} ➜ ${YELLOW}BanditsEsp/$remote${NC}"

    if [ -d "$target_path" ]; then
        cd "$target_path" || continue
        
        # Git Init Check
        if [ ! -d ".git" ]; then
            echo -e "   ${BLUE}⚙️  Inicializando git...${NC}"
            git init -q
            git branch -M main > /dev/null 2>&1
        fi

        # Remote Set
        git remote remove origin > /dev/null 2>&1
        git remote add origin "$remote_url" > /dev/null 2>&1

        # Add
        echo -e "   ${BLUE}📦 Empaquetando cambios...${NC}"
        git add . > /dev/null 2>&1

        # Commit
        if git diff-index --quiet HEAD -- 2>/dev/null; then
             echo -e "   ${YELLOW}⚠  No hay cambios nuevos que confirmar.${NC}"
        else
             git commit -m "$COMMIT_MSG" -q > /dev/null 2>&1
             echo -e "   ${GREEN}${CHECK} Commit creado: '$COMMIT_MSG'${NC}"
        fi

        # Push
        echo -e "   ${BLUE}☁️  Subiendo a la nube...${NC}"
        if git push -u origin main --force > /dev/null 2>&1; then
             echo -e "   ${GREEN}${BOLD}${CHECK} ¡Subida exitosa!${NC}"
        else
             echo -e "   ${RED}${BOLD}${CROSS} Fallo al subir.${NC}"
        fi
        
        echo ""
        cd "$BASE_DIR" || exit
        sleep 1
    else
        echo -e "   ${RED}${CROSS} Carpeta no encontrada.${NC}\n"
    fi
done

echo -e "\n${BLUE}${BOLD}════════════════════ SECUENCIA COMPLETADA ════════════════════${NC}"
echo -e "${GREEN}${BOLD}Todos los repositorios han sido procesados.${NC}"
