# wireguard-setup.rsc
#
# Script RouterOS (RouterOS 7+) pra configurar o WireGuard como gateway VPN.
#
# Uso:
#   1. Substitua os placeholders (SEU_...) pelos valores reais
#   2. No Winbox/terminal: /import file=wireguard-setup.rsc
#
# NUNCA salve uma cópia deste arquivo com valores reais no git —
# só a versão com placeholders deve ser versionada.

# 1. Criar a interface WireGuard no mikrotik
/interface wireguard
add name=wg-mobile listen-port=13231 mtu=1420 comment="VPN pro acesso remoto via celular"

# 2. Atribuir IP à interface (rede da VPN)
/ip address
add address=10.10.10.1/24 interface=wg-mobile

# 3. Adicionar o celular como peer autorizado
#    (a chave pública é gerada no app WireGuard do celular)
/interface wireguard peers
add interface=wg-mobile \
    public-key="SEU_CHAVE_PUBLICA_DO_CELULAR" \
    allowed-address=10.10.10.2/32 \
    comment="celular - acesso remoto"

# 4. Liberar a porta do WireGuard no firewall (UDP)
/ip firewall filter
add chain=input protocol=udp dst-port=13231 action=accept place-before=0 comment="wireguard vpn"

# 5. Permitir que o tráfego da VPN alcance a rede local
/ip firewall filter
add chain=forward src-address=10.10.10.0/24 action=accept place-before=0 comment="vpn -> rede local"
add chain=forward dst-address=10.10.10.0/24 action=accept place-before=0 comment="rede local -> vpn"

# 6. (opcional, mas recomendado) DDNS pra ter endereço fixo mesmo com IP dinâmico
/ip cloud
set ddns-enabled=yes

# 7. Print final pra conferir tudo
/interface wireguard print
/interface wireguard peers print
/ip firewall filter print where comment~"wireguard|vpn"
/ip cloud print

:log info "wireguard-setup.rsc aplicado com sucesso"
