#!/usr/bin/env bash
#
# tmux-sessions.sh — sobe uma sessão tmux por projeto configurado.
#
# Idempotente: se a sessão já existir, não recria.
# Pensado pra rodar no boot (via systemd) ou manualmente após reiniciar o notebook.
#
# Configure a lista de projetos abaixo com o nome da sessão e o path do repo.

set -euo pipefail

REPOS_DIR="$HOME/repos"

# Formato: "nome-da-sessao:pasta-do-repo"
# Adicione uma linha por projeto que você quer manter sempre ativo.
PROJETOS=(
    "exemplo-projeto:$REPOS_DIR/exemplo-projeto"
    # "outro-projeto:$REPOS_DIR/outro-projeto"
)

for entry in "${PROJETOS[@]}"; do
    session="${entry%%:*}"
    path="${entry#*:}"

    if tmux has-session -t "$session" 2>/dev/null; then
        echo "[tmux-sessions] sessão '$session' já existe, pulando"
        continue
    fi

    if [ ! -d "$path" ]; then
        echo "[tmux-sessions] aviso: pasta '$path' não existe, pulando sessão '$session'"
        continue
    fi

    echo "[tmux-sessions] criando sessão '$session' em '$path'"
    tmux new-session -d -s "$session" -c "$path"
    tmux send-keys -t "$session" "claude" C-m
done

echo "[tmux-sessions] concluído. Sessões ativas:"
tmux ls 2>/dev/null || echo "  (nenhuma sessão ativa)"
