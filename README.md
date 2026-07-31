# claude-remote-server

[![shellcheck](https://github.com/leodah20/claude-remote-server/actions/workflows/shellcheck.yml/badge.svg)](https://github.com/leodah20/claude-remote-server/actions/workflows/shellcheck.yml)
[![license](https://img.shields.io/github/license/leodah20/claude-remote-server)](LICENSE)

Servidor pessoal 24/7 (notebook + MikroTik + WireGuard) pra rodar o Claude Code de qualquer lugar, direto do celular, com acesso seguro aos meus repositórios sem expor nenhuma porta pra internet.

## Por que esse projeto

Queria conseguir codar meus projetos pessoais a qualquer momento, de qualquer lugar, sem depender de estar no computador de casa ou do trabalho. Em vez de usar uma VPS paga ou expor portas direto na internet (inseguro), decidi aproveitar um notebook velho parado e a infraestrutura de rede que já tenho (MikroTik) pra montar um esquema self-hosted, seguro e sem custo mensal.

Também é uma forma de aplicar na prática conceitos de rede (VPN, firewall, roteamento) que uso no dia a dia como Analista de Redes Jr — só que num projeto de ponta a ponta, decidido e montado por mim.

## Como funciona

```mermaid
flowchart LR
    Celular["📱 Celular\napp WireGuard"]
    MikroTik["🌐 MikroTik\nRouterOS 7+\ngateway VPN · firewall · DDNS"]
    Notebook["💻 Notebook 24/7\nUbuntu Server\nClaude Code CLI · tmux"]
    Cloud(["☁️ Anthropic Cloud\nprocessamento de IA"])

    Celular -- "WireGuard VPN\nUDP 13231 · ChaCha20" --> MikroTik
    MikroTik -- "rede local (cabo)" --> Notebook
    Notebook -. "prompts / respostas" .-> Cloud
```

- O **MikroTik** funciona como gateway VPN: só quem tem a chave WireGuard autorizada consegue entrar na rede — nenhuma porta SSH/HTTP fica exposta publicamente.
- O **notebook** fica sempre ligado, com o Claude Code rodando dentro de sessões `tmux` (uma por projeto), então nada morre se o celular perder conexão.
- O processamento de IA roda 100% na nuvem da Anthropic — o notebook só guarda os repositórios e executa os comandos locais (git, build, testes) que o Claude decide rodar.

Detalhes técnicos completos em [`docs/arquitetura.md`](docs/arquitetura.md), com [mapa de arquitetura interativo](https://htmlpreview.github.io/?https://github.com/leodah20/claude-remote-server/blob/main/docs/architecture-map.html) (`docs/architecture-map.html`).

## Pré-requisitos

- MikroTik com RouterOS 7+ (suporte nativo a WireGuard)
- Notebook ou mini PC disponível pra ficar ligado 24/7
- Conta Claude com acesso ao Claude Code

## Setup

Passo a passo detalhado em [`docs/`](docs/):

1. [Preparar o notebook](docs/arquitetura.md#notebook) — Ubuntu Server, IP fixo, desativar hibernação por tampa
2. [Configurar o WireGuard no MikroTik](mikrotik/wireguard-setup.rsc)
3. [Instalar o Claude Code e configurar tmux](notebook/setup.sh)
4. Conectar o celular via app WireGuard

## Segurança

- Nenhuma porta SSH ou do Claude Code é exposta diretamente pra internet — todo acesso passa pela VPN WireGuard
- Chaves privadas, IPs públicos e senhas nunca são versionados (ver `.gitignore`)
- Cada peer WireGuard tem sua própria chave — dá pra revogar acesso individual sem afetar os outros

## Estrutura do repositório

```
claude-remote-server/
├── .github/workflows/     # CI (shellcheck nos scripts bash)
├── docs/                  # arquitetura e troubleshooting
├── mikrotik/              # scripts .rsc do RouterOS (versionados, com placeholders)
├── notebook/              # configs de sistema (netplan, systemd) e script de setup
├── scripts/               # automações auxiliares (ex: subir sessões tmux)
└── LICENSE                # MIT
```

## Licença

MIT — sinta-se livre pra usar, adaptar e melhorar.
