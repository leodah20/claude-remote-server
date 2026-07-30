#!/usr/bin/env bash
#
# setup.sh — configura o notebook como servidor 24/7 pro Claude Code
#
# Idempotente: pode rodar quantas vezes quiser, só instala/configura
# o que ainda não estiver feito.
#
# Uso: chmod +x setup.sh && ./setup.sh

set -euo pipefail

log() { echo -e "\033[1;32m[setup]\033[0m $1"; }
warn() { echo -e "\033[1;33m[atenção]\033[0m $1"; }

# ─────────────────────────────────────────────
# 1. Atualizar pacotes
# ─────────────────────────────────────────────
log "atualizando lista de pacotes..."
sudo apt update -qq

# ─────────────────────────────────────────────
# 2. Node.js (necessário pro Claude Code)
# ─────────────────────────────────────────────
if command -v node &> /dev/null; then
    log "node já instalado ($(node -v)), pulando"
else
    log "instalando node.js LTS..."
    curl -fsSL https://deb.nodesource.com/setup_lts.x | sudo -E bash -
    sudo apt install -y nodejs
fi

# ─────────────────────────────────────────────
# 3. Claude Code CLI
# ─────────────────────────────────────────────
if command -v claude &> /dev/null; then
    log "claude code já instalado, pulando"
else
    log "instalando claude code..."
    npm install -g @anthropic-ai/claude-code
    warn "rode 'claude' e depois '/login' manualmente pra autenticar"
fi

# ─────────────────────────────────────────────
# 4. tmux
# ─────────────────────────────────────────────
if command -v tmux &> /dev/null; then
    log "tmux já instalado, pulando"
else
    log "instalando tmux..."
    sudo apt install -y tmux
fi

# ─────────────────────────────────────────────
# 5. OpenSSH server (garantir que está ativo)
# ─────────────────────────────────────────────
if systemctl is-active --quiet ssh; then
    log "ssh já está rodando, pulando"
else
    log "instalando/ativando ssh..."
    sudo apt install -y openssh-server
    sudo systemctl enable --now ssh
fi

# ─────────────────────────────────────────────
# 6. Impedir hibernação ao fechar a tampa
# ─────────────────────────────────────────────
LOGIND_CONF="/etc/systemd/logind.conf"
if grep -q "^HandleLidSwitch=ignore" "$LOGIND_CONF" 2>/dev/null; then
    log "logind já configurado pra ignorar a tampa, pulando"
else
    log "configurando logind pra ignorar fechamento da tampa..."
    sudo cp "$LOGIND_CONF" "${LOGIND_CONF}.bak"
    sudo sed -i \
        -e 's/^#\?HandleLidSwitch=.*/HandleLidSwitch=ignore/' \
        -e 's/^#\?HandleLidSwitchExternalPower=.*/HandleLidSwitchExternalPower=ignore/' \
        -e 's/^#\?HandleLidSwitchDocked=.*/HandleLidSwitchDocked=ignore/' \
        "$LOGIND_CONF"
    sudo systemctl restart systemd-logind
fi

# ─────────────────────────────────────────────
# 7. Criar diretório padrão pra repositórios
# ─────────────────────────────────────────────
REPOS_DIR="$HOME/repos"
if [ -d "$REPOS_DIR" ]; then
    log "diretório $REPOS_DIR já existe, pulando"
else
    log "criando $REPOS_DIR..."
    mkdir -p "$REPOS_DIR"
fi

# ─────────────────────────────────────────────
# Resumo final
# ─────────────────────────────────────────────
echo ""
log "setup concluído!"
echo ""
echo "próximos passos manuais:"
echo "  1. rode 'claude' e depois '/login' pra autenticar (se ainda não fez)"
echo "  2. configure o WireGuard no MikroTik (ver mikrotik/wireguard-setup.rsc)"
echo "  3. clone seus repositórios em $REPOS_DIR"
echo "  4. suba uma sessão tmux por projeto:"
echo "       tmux new -s meu-projeto"
echo "       cd $REPOS_DIR/meu-projeto && claude"
echo ""
warn "se você removeu a bateria do notebook, confirme que ele está configurado pra ligar sozinho após queda de energia (opção geralmente na BIOS: 'Power On After AC Loss' ou similar)"
