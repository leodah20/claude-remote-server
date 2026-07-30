# CLAUDE.md

Contexto pro Claude Code sobre este projeto. Leia isto antes de mexer em qualquer arquivo.

## O que é este projeto

Servidor pessoal 24/7 (notebook + MikroTik + WireGuard) pra rodar o Claude Code remotamente do celular, com acesso seguro aos repositórios sem expor portas pra internet. Ver `README.md` e `docs/arquitetura.md` pra contexto completo.

## Regras importantes

- **Nunca** commitar chaves privadas, IPs públicos reais, senhas ou tokens. Sempre usar placeholders (`SEU_...`) em arquivos versionados.
- Arquivos com config real (ex: `notebook/netplan/*.yaml`, `mikrotik/*-real.rsc`) já estão no `.gitignore` — não remover essas entradas.
- Scripts (`setup.sh`, `wireguard-setup.rsc`) devem continuar idempotentes — rodar de novo não pode quebrar nada nem duplicar configuração.
- Ao editar `notebook/setup.sh`, manter o padrão de checar se algo já está instalado/configurado antes de instalar de novo.

## Convenção de commits

Conventional commits: `feat:`, `fix:`, `docs:`, `chore:`, `refactor:`.

Exemplos:
- `feat: add tmux session script for multiple projects`
- `docs: explain wireguard vs port forwarding tradeoff`
- `fix: correct netplan gateway example`

## Estrutura do repositório

```
claude-remote-server/
├── README.md              # visão geral pro leitor externo
├── CLAUDE.md               # este arquivo — contexto pro Claude Code
├── docs/
│   ├── arquitetura.md      # decisões técnicas e diagrama
│   └── troubleshooting.md  # problemas comuns
├── mikrotik/
│   └── wireguard-setup.rsc # script RouterOS (com placeholders)
├── notebook/
│   ├── netplan/            # exemplo de config de rede
│   ├── systemd/            # snippet do logind.conf
│   └── setup.sh            # script idempotente de instalação
└── scripts/
    └── tmux-sessions.sh    # sobe sessões tmux por projeto
```

## Quando eu (Leo) pedir ajuda aqui, normalmente é pra

- Adicionar/ajustar scripts de configuração (mikrotik, notebook, tmux)
- Melhorar a documentação (README, docs/)
- Debugar algo que não está funcionando na VPN ou nas sessões tmux
- Preparar o repo pra ficar apresentável no portfólio (histórico de commits, descrição, topics do github)
