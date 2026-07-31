# Arquitetura

## Visão geral

```mermaid
flowchart TB
    Celular["📱 Celular\nWireGuard + app Claude\n10.10.10.2/24"]
    MikroTik["🌐 MikroTik · RouterOS 7+\ninterface wg-mobile · 10.10.10.1/24\ngateway VPN · firewall · DDNS"]
    Notebook["💻 Notebook · Ubuntu Server\n192.168.88.50\nClaude Code CLI · tmux (1 sessão/projeto)"]
    Cloud(["☁️ Anthropic Cloud\nprocessamento de IA"])

    Celular -- "VPN WireGuard (UDP)\ncriptografado · sem porta\nexposta pra internet" --> MikroTik
    MikroTik -- "rede local\n(cabo, se possível)" --> Notebook
    Notebook -. "prompts / respostas" .-> Cloud
```

## Decisões técnicas

### Por que WireGuard e não abrir porta direto?
Expor SSH ou qualquer serviço diretamente na internet significa ficar visível pra qualquer scanner automatizado varrendo a internet 24/7 atrás de portas abertas. Com WireGuard, a rede local fica completamente invisível de fora — só quem tem a chave privada de um peer autorizado consegue sequer iniciar uma conexão. É criptografia moderna (ChaCha20), leve o suficiente pra rodar bem numa VPN de celular sem gastar muita bateria.

### Por que WireGuard no MikroTik e não no notebook?
O MikroTik já é o ponto de entrada natural da rede (é o roteador). Colocar o VPN gateway nele significa que o notebook nem precisa ficar exposto diretamente — ele só existe dentro da rede local, protegido por trás do roteador. Também aproveita que o RouterOS já tem suporte nativo a WireGuard, sem precisar instalar nada extra.

### Por que tmux em vez de deixar o Claude Code rodando "solto"?
Sessões `tmux` sobrevivem a desconexões. Se o celular perder sinal, trocar de rede (wifi pra 4g) ou o app fechar, a sessão continua rodando no notebook — ao reconectar, é só dar `tmux attach` de novo e o trabalho está exatamente onde parou. Também permite ter várias sessões simultâneas, uma por projeto/repositório.

### Por que notebook velho em vez de VPS na nuvem?
- **Custo**: zero mensalidade, só energia elétrica
- **Controle total**: os dados e repositórios ficam fisicamente comigo, não em servidor de terceiros
- **Aproveitamento**: hardware parado voltando a ser útil
- **Aprendizado**: montar a arquitetura do zero (VPN, firewall, systemd) tem mais valor de portfólio do que só assinar um serviço pronto

O processamento de IA em si não roda local — isso fica 100% na nuvem da Anthropic. O notebook só precisa aguentar rodar builds, testes e comandos git normais, então não exige hardware potente.

### Por que DDNS no MikroTik?
A maioria dos planos residenciais de internet no Brasil usa IP dinâmico (muda de tempos em tempos). O DDNS do RouterOS (`/ip cloud`) mantém um endereço fixo (tipo `xxxxx.sn.mynetname.net`) que sempre aponta pro IP atual, sem precisar atualizar manualmente a configuração do celular toda vez que o IP mudar.

## Fluxo de uma sessão de código

```mermaid
sequenceDiagram
    participant C as Celular
    participant M as MikroTik
    participant N as Notebook
    participant A as Anthropic Cloud

    C->>M: conecta na VPN WireGuard
    M-->>C: IP dentro de 10.10.10.0/24
    C->>N: SSH / Remote Control (192.168.88.50)
    N->>N: tmux attach -t <projeto> (retoma ou cria)
    loop sessão de código
        C->>N: prompt
        N->>A: encaminha o prompt
        A-->>N: resposta / próximo comando
        N->>N: executa git, testes, build localmente
        N-->>C: resultado
    end
    C--xN: app fecha / conexão cai
    Note over N: sessão tmux continua rodando — nada se perde
```

## Segurança — resumo das camadas

| Camada | Proteção |
|---|---|
| Rede | WireGuard — nenhuma porta SSH/HTTP exposta publicamente |
| Autenticação VPN | Chave assimétrica por peer (celular tem a sua, revogável individualmente) |
| Firewall MikroTik | Só aceita UDP na porta do WireGuard; resto bloqueado por padrão |
| Repositório | `.gitignore` bloqueia qualquer chave, IP real ou senha de ser versionada |
| Sessão | tmux isola cada projeto, sem expor um pro outro |

## Limitações conhecidas

- Depende de disponibilidade do notebook e da internet residencial — sem redundância/failover
- Se a bateria do notebook for removida (recomendado), uma queda de energia derruba tudo até a energia voltar
- DDNS pode levar alguns minutos pra propagar após mudança de IP público
