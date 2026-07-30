# Troubleshooting

## VPN não conecta

**Celular não consegue conectar no WireGuard**
- Confere se a porta UDP configurada (padrão `13231`) está liberada no firewall do mikrotik: `/ip firewall filter print where comment~"wireguard"`
- Confirma que o endpoint no app do celular está correto (IP público ou domínio DDNS + porta)
- Testa o DDNS: `/ip cloud print` no mikrotik deve mostrar o `dns-name` ativo

**Conecta na VPN mas não alcança o notebook**
- Confere as regras de forward: `/ip firewall filter print where comment~"vpn"`
- Testa um ping da rede da VPN pro notebook: do celular, `ping 192.168.88.50`
- Confirma que o `AllowedIPs` no app do celular inclui a rede local (`192.168.88.0/24`), não só a rede da VPN

## Notebook não fica acessível

**Notebook "dormiu" mesmo com a config do logind**
- Confere se o arquivo foi aplicado: `cat /etc/systemd/logind.conf | grep HandleLidSwitch`
- Reinicia o serviço: `sudo systemctl restart systemd-logind`
- Se usa um desktop environment (GNOME, etc), pode haver uma config de energia sobrepondo — prefira Ubuntu Server sem interface gráfica

**Notebook não liga sozinho após queda de energia**
- Verifica na BIOS a opção "Power On After AC Loss" ou "Restore on AC Power Loss" — nem todo hardware tem essa opção

## Sessão tmux sumiu

**`tmux attach` diz que a sessão não existe**
- Lista as sessões ativas: `tmux ls`
- Se o notebook reiniciou, as sessões tmux não sobrevivem a reboot — é preciso recriar (por isso vale automatizar com um serviço systemd que sobe as sessões no boot, ver `scripts/tmux-sessions.sh`)

## Claude Code não autentica

- Rode `claude` e depois `/login` manualmente — a autenticação não é algo que o `setup.sh` automatiza por segurança
- Confere `/status` dentro do claude code pra ver se está logado e qual plano está sendo usado

## Performance lenta

- Lembre que o processamento de IA roda na nuvem — lentidão geralmente é rede (latência da VPN) ou disco (HD mecânico em vez de SSD no notebook)
- Testa a latência: `ping 192.168.88.50` do celular conectado na VPN — acima de 100-150ms já pode incomodar em uso interativo
