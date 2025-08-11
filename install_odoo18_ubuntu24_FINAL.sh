#!/bin/bash

# ============================================================================
# SCRIPT DE INSTALAÇÃO COMPLETA DO ODOO 18 PARA UBUNTU 24.04 LTS
# Baseado nos tutoriais mais recentes e melhores práticas
# Repositório: https://github.com/odoo/odoo
# 
# Referências:
# - https://medium.com/techvoot-solutions/installing-odoo-18-on-ubuntu-24-04-lts-server-4c7e25b0fbaa
# - https://www.rosehosting.com/blog/how-to-install-odoo-18-on-ubuntu-24-04/
# ============================================================================

set -e

# ============================================================================
# CONFIGURAÇÕES PRINCIPAIS - PERSONALIZE AQUI
# ============================================================================

# Versão do Odoo
ODOO_VERSION="18.0"

# Configurações de usuário e diretórios
ODOO_USER="odoo18"                   # Nome do usuário do sistema
ODOO_HOME="/opt/odoo18"              # Diretório principal
ODOO_CONFIG="/etc/odoo18.conf"       # Arquivo de configuração
ODOO_LOG="/var/log/odoo18"           # Diretório de logs
ODOO_PORT="8069"                     # Porta do Odoo

# SENHAS - DEFINA AQUI PARA INSTALAÇÃO AUTOMÁTICA
POSTGRES_PASSWORD="OdooPass123!"     # Senha do PostgreSQL
ODOO_SUPERADMIN="AdminPass456!"      # Senha master do Odoo

# Configurações avançadas
POSTGRESQL_VERSION="16"              # Versão do PostgreSQL
INSTALL_NGINX="yes"                  # "yes", "no", ou "auto"
INSTALL_WKHTMLTOPDF="yes"           # Para geração de PDFs
WORKERS="2"                         # Número de workers (ajuste conforme CPU)

# ============================================================================
# CORES E FUNÇÕES AUXILIARES
# ============================================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

title() {
    echo -e "${BLUE}========================================${NC}"
    echo -e "${BLUE} $1${NC}"
    echo -e "${BLUE}========================================${NC}"
}

# Verificar se está rodando como root
if [[ $EUID -ne 0 ]]; then
   error "Este script deve ser executado como root (use sudo)"
fi

clear
title "INSTALAÇÃO DO ODOO 18 - UBUNTU 24.04 LTS"
echo -e "${PURPLE}Baseado nas melhores práticas dos tutoriais mais recentes${NC}"
echo

log "Iniciando instalação automatizada do Odoo $ODOO_VERSION..."
log "Usuário: $ODOO_USER | Diretório: $ODOO_HOME | Porta: $ODOO_PORT"
echo

# ============================================================================
# ETAPA 1: ATUALIZAÇÃO DO SISTEMA
# ============================================================================

title "ETAPA 1: ATUALIZANDO SISTEMA"
log "Atualizando pacotes do sistema..."
apt update -y && apt upgrade -y

# ============================================================================
# ETAPA 2: INSTALAÇÃO DE DEPENDÊNCIAS BÁSICAS
# ============================================================================

title "ETAPA 2: INSTALANDO DEPENDÊNCIAS"
log "Instalando dependências do sistema..."
apt install -y \
    wget \
    git \
    curl \
    build-essential \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release

# ============================================================================
# ETAPA 3: INSTALAÇÃO DO PYTHON E DEPENDÊNCIAS
# ============================================================================

title "ETAPA 3: CONFIGURANDO PYTHON"
log "Instalando Python 3 e dependências..."
apt install -y \
    python3 \
    python3-pip \
    python3-dev \
    python3-venv \
    python3-wheel \
    python3-setuptools \
    libxml2-dev \
    libxslt1-dev \
    libevent-dev \
    libsasl2-dev \
    libldap2-dev \
    libpq-dev \
    libpng-dev \
    libjpeg-dev \
    libfreetype6-dev \
    zlib1g-dev \
    libssl-dev \
    libffi-dev \
    libtiff5-dev \
    libopenjp2-7-dev \
    libzip-dev

log "Versão do Python instalada: $(python3 --version)"

# ============================================================================
# ETAPA 4: INSTALAÇÃO DO NODE.JS E NPM
# ============================================================================

title "ETAPA 4: CONFIGURANDO NODE.JS"
log "Instalando Node.js e NPM..."
apt install -y nodejs npm

log "Instalando plugins CSS..."
npm install -g less less-plugin-clean-css
apt install -y node-less

log "Node.js: $(node --version) | NPM: $(npm --version)"

# ============================================================================
# ETAPA 5: INSTALAÇÃO DO WKHTMLTOPDF
# ============================================================================

title "ETAPA 5: INSTALANDO WKHTMLTOPDF"
if [ "$INSTALL_WKHTMLTOPDF" = "yes" ]; then
    log "Instalando wkhtmltopdf para geração de PDFs..."
    apt install -y wkhtmltopdf
    
    # Criar link simbólico se necessário
    if [ ! -f "/usr/bin/wkhtmltopdf" ] && [ -f "/usr/local/bin/wkhtmltopdf" ]; then
        ln -sf /usr/local/bin/wkhtmltopdf /usr/bin/wkhtmltopdf
    fi
    
    log "wkhtmltopdf instalado: $(wkhtmltopdf --version | head -1)"
else
    warn "wkhtmltopdf não será instalado (configuração desabilitada)"
fi

# ============================================================================
# ETAPA 6: INSTALAÇÃO E CONFIGURAÇÃO DO POSTGRESQL
# ============================================================================

title "ETAPA 6: CONFIGURANDO POSTGRESQL"
log "Instalando PostgreSQL $POSTGRESQL_VERSION..."
apt install -y postgresql postgresql-contrib postgresql-server-dev-all

log "Iniciando e habilitando PostgreSQL..."
systemctl start postgresql
systemctl enable postgresql

log "Configurando usuário PostgreSQL..."
sudo -u postgres createuser -s $ODOO_USER 2>/dev/null || true
sudo -u postgres psql -c "ALTER USER $ODOO_USER WITH PASSWORD '$POSTGRES_PASSWORD';"

log "PostgreSQL configurado com usuário: $ODOO_USER"

# ============================================================================
# ETAPA 7: CRIAÇÃO DO USUÁRIO DO SISTEMA
# ============================================================================

title "ETAPA 7: CRIANDO USUÁRIO DO SISTEMA"
log "Criando usuário do sistema: $ODOO_USER"
adduser --system --quiet --shell=/bin/bash --home=$ODOO_HOME --gecos 'Odoo ERP System' --group $ODOO_USER

log "Criando diretórios necessários..."
mkdir -p $ODOO_HOME
mkdir -p $ODOO_LOG
mkdir -p /etc/odoo18
chown -R $ODOO_USER:$ODOO_USER $ODOO_HOME
chown -R $ODOO_USER:$ODOO_USER $ODOO_LOG

# ============================================================================
# ETAPA 8: DOWNLOAD E INSTALAÇÃO DO ODOO
# ============================================================================

title "ETAPA 8: BAIXANDO ODOO $ODOO_VERSION"
log "Baixando código fonte do Odoo do repositório oficial..."
cd $ODOO_HOME

# Download do Odoo 18 do GitHub oficial
sudo -u $ODOO_USER git clone https://github.com/odoo/odoo.git --depth 1 --branch $ODOO_VERSION --single-branch $ODOO_HOME/odoo-server

log "Código fonte baixado com sucesso!"

# ============================================================================
# ETAPA 9: CONFIGURAÇÃO DO AMBIENTE VIRTUAL PYTHON
# ============================================================================

title "ETAPA 9: CONFIGURANDO AMBIENTE VIRTUAL"
log "Criando ambiente virtual Python..."
sudo -u $ODOO_USER python3 -m venv $ODOO_HOME/odoo18-venv

log "Ativando ambiente virtual e instalando dependências..."
sudo -u $ODOO_USER bash -c "
    source $ODOO_HOME/odoo18-venv/bin/activate
    pip install --upgrade pip setuptools wheel
    pip install -r $ODOO_HOME/odoo-server/requirements.txt
    pip install psycopg2-binary
    pip install pytz
    pip install phonenumbers
"

log "Ambiente virtual configurado com sucesso!"

# ============================================================================
# ETAPA 10: CONFIGURAÇÃO DO ODOO
# ============================================================================

title "ETAPA 10: CONFIGURANDO ODOO"
log "Criando arquivo de configuração: $ODOO_CONFIG"

cat > $ODOO_CONFIG << EOF
[options]
# Configurações de administração
admin_passwd = $ODOO_SUPERADMIN

# Configurações de banco de dados
db_host = localhost
db_port = 5432
db_user = $ODOO_USER
db_password = $POSTGRES_PASSWORD

# Configurações de caminhos
addons_path = $ODOO_HOME/odoo-server/addons
data_dir = $ODOO_HOME/data

# Configurações de log
logfile = $ODOO_LOG/odoo.log
logrotate = True
log_level = info

# Configurações de rede
xmlrpc_port = $ODOO_PORT
proxy_mode = True

# Configurações de performance
workers = $WORKERS
max_cron_threads = 1
limit_memory_hard = 2684354560
limit_memory_soft = 2147483648
limit_request = 8192
limit_time_cpu = 600
limit_time_real = 1200
limit_time_real_cron = -1

# Configurações de segurança
list_db = True
EOF

# Configurar permissões
chown $ODOO_USER:$ODOO_USER $ODOO_CONFIG
chmod 640 $ODOO_CONFIG

log "Arquivo de configuração criado!"

# ============================================================================
# ETAPA 11: CRIAÇÃO DO SCRIPT DE INICIALIZAÇÃO
# ============================================================================

title "ETAPA 11: CRIANDO SCRIPT DE INICIALIZAÇÃO"
log "Criando script executável..."

cat > $ODOO_HOME/start-odoo.sh << 'EOF'
#!/bin/bash
cd /opt/odoo18
source odoo18-venv/bin/activate
exec python odoo-server/odoo-bin -c /etc/odoo18.conf "$@"
EOF

chmod +x $ODOO_HOME/start-odoo.sh
chown $ODOO_USER:$ODOO_USER $ODOO_HOME/start-odoo.sh

log "Script de inicialização criado!"

# ============================================================================
# ETAPA 12: CRIAÇÃO DO SERVIÇO SYSTEMD
# ============================================================================

title "ETAPA 12: CONFIGURANDO SERVIÇO SYSTEMD"
log "Criando serviço systemd..."

cat > /etc/systemd/system/odoo18.service << EOF
[Unit]
Description=Odoo 18 ERP System
Documentation=https://www.odoo.com/documentation/
After=network.target postgresql.service
Wants=postgresql.service

[Service]
Type=simple
SyslogIdentifier=odoo18
PermissionsStartOnly=true
User=$ODOO_USER
Group=$ODOO_USER
ExecStart=$ODOO_HOME/start-odoo.sh
StandardOutput=journal+console
Restart=always
RestartSec=10
KillMode=mixed

[Install]
WantedBy=multi-user.target
EOF

log "Serviço systemd criado!"

# ============================================================================
# ETAPA 13: CONFIGURAÇÃO DO FIREWALL
# ============================================================================

title "ETAPA 13: CONFIGURANDO FIREWALL"
log "Configurando UFW firewall..."

ufw allow ssh
ufw allow $ODOO_PORT/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

log "Firewall configurado!"

# ============================================================================
# ETAPA 14: INSTALAÇÃO E CONFIGURAÇÃO DO NGINX (OPCIONAL)
# ============================================================================

if [ "$INSTALL_NGINX" = "yes" ]; then
    title "ETAPA 14: CONFIGURANDO NGINX"
    log "Instalando Nginx..."
    apt install -y nginx

    log "Configurando Nginx como proxy reverso..."
    cat > /etc/nginx/sites-available/odoo18 << EOF
upstream odoo18 {
    server 127.0.0.1:$ODOO_PORT;
}

upstream odoochat18 {
    server 127.0.0.1:8072;
}

server {
    listen 80;
    server_name _;
    
    # Redirect all HTTP to HTTPS (comentado por padrão)
    # return 301 https://\$server_name\$request_uri;

    # Configurações de proxy
    proxy_read_timeout 720s;
    proxy_connect_timeout 720s;
    proxy_send_timeout 720s;
    proxy_set_header X-Forwarded-Host \$host;
    proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    proxy_set_header X-Forwarded-Proto \$scheme;
    proxy_set_header X-Real-IP \$remote_addr;
    proxy_redirect off;

    # Log configurações
    access_log /var/log/nginx/odoo18.access.log;
    error_log /var/log/nginx/odoo18.error.log;

    # Proxy pass
    location / {
        proxy_pass http://odoo18;
    }

    location /longpolling {
        proxy_pass http://odoochat18;
    }

    # Gzip compression
    gzip_types text/css text/scss text/plain text/xml application/xml application/json application/javascript;
    gzip on;
}
EOF

    # Habilitar site
    ln -sf /etc/nginx/sites-available/odoo18 /etc/nginx/sites-enabled/
    rm -f /etc/nginx/sites-enabled/default

    # Testar configuração e reiniciar
    if nginx -t; then
        systemctl restart nginx
        systemctl enable nginx
        log "Nginx configurado com sucesso!"
    else
        warn "Erro na configuração do Nginx. Verifique os logs."
    fi
else
    log "Nginx não será instalado (configuração desabilitada)"
fi

# ============================================================================
# ETAPA 15: INICIALIZAÇÃO DOS SERVIÇOS
# ============================================================================

title "ETAPA 15: INICIALIZANDO SERVIÇOS"
log "Recarregando systemd e habilitando serviços..."

systemctl daemon-reload
systemctl enable odoo18
systemctl start odoo18

log "Aguardando inicialização do Odoo..."
sleep 15

# ============================================================================
# ETAPA 16: VERIFICAÇÃO FINAL
# ============================================================================

title "ETAPA 16: VERIFICAÇÃO FINAL"

if systemctl is-active --quiet odoo18; then
    log "✅ Odoo 18 está rodando com sucesso!"
    
    # Informações do sistema
    SYSTEM_IP=$(hostname -I | awk '{print $1}')
    
    echo
    title "INSTALAÇÃO CONCLUÍDA COM SUCESSO!"
    echo
    echo -e "${GREEN}🎉 Odoo 18 foi instalado e configurado com sucesso!${NC}"
    echo
    echo -e "${BLUE}━━━ INFORMAÇÕES DE ACESSO ━━━${NC}"
    if [ "$INSTALL_NGINX" = "yes" ]; then
        echo -e "${YELLOW}URL Principal:${NC} http://$SYSTEM_IP"
        echo -e "${YELLOW}URL Direta:${NC}    http://$SYSTEM_IP:$ODOO_PORT"
    else
        echo -e "${YELLOW}URL de Acesso:${NC} http://$SYSTEM_IP:$ODOO_PORT"
    fi
    echo
    echo -e "${BLUE}━━━ CREDENCIAIS ━━━${NC}"
    echo -e "${YELLOW}Usuário PostgreSQL:${NC} $ODOO_USER"
    echo -e "${YELLOW}Senha PostgreSQL:${NC}   $POSTGRES_PASSWORD"
    echo -e "${YELLOW}Senha Master Odoo:${NC}   $ODOO_SUPERADMIN"
    echo
    echo -e "${BLUE}━━━ ARQUIVOS IMPORTANTES ━━━${NC}"
    echo -e "${YELLOW}Configuração:${NC}     $ODOO_CONFIG"
    echo -e "${YELLOW}Logs:${NC}             $ODOO_LOG/odoo.log"
    echo -e "${YELLOW}Código fonte:${NC}     $ODOO_HOME/odoo-server"
    echo -e "${YELLOW}Ambiente virtual:${NC} $ODOO_HOME/odoo18-venv"
    echo
    echo -e "${BLUE}━━━ COMANDOS ÚTEIS ━━━${NC}"
    echo -e "${YELLOW}Status:${NC}      sudo systemctl status odoo18"
    echo -e "${YELLOW}Parar:${NC}       sudo systemctl stop odoo18"
    echo -e "${YELLOW}Iniciar:${NC}     sudo systemctl start odoo18"
    echo -e "${YELLOW}Reiniciar:${NC}   sudo systemctl restart odoo18"
    echo -e "${YELLOW}Logs:${NC}        sudo tail -f $ODOO_LOG/odoo.log"
    echo -e "${YELLOW}Logs sistema:${NC} sudo journalctl -u odoo18 -f"
    echo
    echo -e "${GREEN}🚀 Acesse a URL acima para começar a configurar seu Odoo!${NC}"
    echo -e "${GREEN}📚 Documentação: https://www.odoo.com/documentation/$ODOO_VERSION${NC}"
    echo
    
else
    error "❌ Falha ao iniciar o Odoo. Verificando logs..."
    echo
    echo -e "${RED}Status do serviço:${NC}"
    systemctl status odoo18 --no-pager
    echo
    echo -e "${RED}Últimas linhas do log:${NC}"
    tail -20 $ODOO_LOG/odoo.log 2>/dev/null || echo "Log ainda não criado"
    echo
    echo -e "${YELLOW}Para mais informações:${NC}"
    echo "sudo journalctl -u odoo18 -f"
    echo "sudo tail -f $ODOO_LOG/odoo.log"
fi

echo
title "SCRIPT FINALIZADO" 