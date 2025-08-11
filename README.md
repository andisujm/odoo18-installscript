# 🚀 Instalação Completa do Odoo 18 - Ubuntu 24.04 LTS

Script **definitivo e revisado** para instalação do Odoo 18 baseado nos **melhores tutoriais** e práticas mais recentes.

## 📚 Baseado nos Tutoriais Oficiais

Este script foi criado com base nos seguintes tutoriais verificados:
- [Medium - Techvoot Solutions](https://medium.com/techvoot-solutions/installing-odoo-18-on-ubuntu-24-04-lts-server-4c7e25b0fbaa)
- [RoseHosting - Odoo 18 Guide](https://www.rosehosting.com/blog/how-to-install-odoo-18-on-ubuntu-24-04/)
- [Repositório Oficial Odoo](https://github.com/odoo/odoo)

## 📋 Pré-requisitos

- **Sistema**: Ubuntu 24.04 LTS (servidor limpo recomendado)
- **Memória**: Mínimo 4GB RAM (recomendado 8GB+)
- **Espaço**: Mínimo 20GB de disco livre
- **Acesso**: Root ou sudo
- **Conexão**: Internet estável

## 🎯 O que o Script Instala

### ✅ **Componentes Principais**
- **Python 3.12** + ambiente virtual otimizado
- **PostgreSQL 16** com configuração automática
- **Node.js + NPM** para recursos frontend
- **wkhtmltopdf** para geração de PDFs
- **Nginx** como proxy reverso (opcional)
- **Odoo 18** do repositório oficial

### ✅ **Dependências Completas**
- Todas as bibliotecas Python necessárias
- Plugins CSS (less, less-plugin-clean-css)
- Bibliotecas de desenvolvimento C/C++
- Dependências de imagem (JPEG, PNG, TIFF)
- Módulos Python extras (pytz, phonenumbers)

## 🚀 Como Usar

### **Opção 1: Instalação Automática (Recomendada)**

```bash
# 1. Baixar o script
wget https://raw.githubusercontent.com/seu-repo/install_odoo18_ubuntu24_FINAL.sh

# 2. Editar configurações (opcional)
nano install_odoo18_ubuntu24_FINAL.sh
# Personalize as senhas e configurações no topo do arquivo

# 3. Executar
chmod +x install_odoo18_ubuntu24_FINAL.sh
sudo bash install_odoo18_ubuntu24_FINAL.sh
```

### **Configurações Pré-definidas**

```bash
# ============================================================================
# CONFIGURAÇÕES PRINCIPAIS - PERSONALIZE AQUI
# ============================================================================

# Configurações básicas
ODOO_USER="odoo18"                   # Usuário do sistema
ODOO_HOME="/opt/odoo18"              # Diretório de instalação
ODOO_PORT="8069"                     # Porta do Odoo

# SENHAS - DEFINA AQUI PARA INSTALAÇÃO AUTOMÁTICA
POSTGRES_PASSWORD="OdooPass123!"     # Senha do PostgreSQL
ODOO_SUPERADMIN="AdminPass456!"      # Senha master do Odoo

# Configurações opcionais
INSTALL_NGINX="yes"                  # "yes", "no", ou "auto"
INSTALL_WKHTMLTOPDF="yes"           # Para PDFs
WORKERS="2"                         # Workers (conforme CPU)
```

## 🔧 Melhorias Implementadas

### **Baseadas nos Tutoriais de Referência:**

✅ **Correções de Dependências**
- Adicionada `pytz` (resolvendo erro ModuleNotFoundError)
- Adicionada `phonenumbers` (para apps Odoo)
- Todas as bibliotecas C necessárias incluídas

✅ **Configuração Otimizada**
- Ambiente virtual Python corretamente configurado
- Usuário específico `odoo18` em vez de `odoo`
- Estrutura de diretórios seguindo padrões

✅ **Segurança Aprimorada**
- Firewall UFW configurado automaticamente
- Permissões adequadas para todos os arquivos
- Senhas seguras pré-configuráveis

✅ **Performance**
- Workers configuráveis conforme CPU
- Limits de memória otimizados
- Logs estruturados e rotativos

✅ **Nginx Integrado**
- Proxy reverso completo
- Configuração para longpolling
- Compressão gzip habilitada

## 📊 Etapas da Instalação

O script executa **16 etapas** organizadas:

1. **Atualização do Sistema**
2. **Dependências Básicas**
3. **Python e Bibliotecas**
4. **Node.js e NPM**
5. **wkhtmltopdf**
6. **PostgreSQL**
7. **Usuário do Sistema**
8. **Download Odoo**
9. **Ambiente Virtual**
10. **Configuração Odoo**
11. **Script de Inicialização**
12. **Serviço Systemd**
13. **Firewall**
14. **Nginx (Opcional)**
15. **Inicialização**
16. **Verificação Final**

## 🎯 Após a Instalação

### **Informações de Acesso**
- **URL**: `http://SEU_IP` (via Nginx) ou `http://SEU_IP:8069` (direto)
- **Usuário PostgreSQL**: `odoo18`
- **Senha PostgreSQL**: `OdooPass123!` (padrão)
- **Senha Master**: `AdminPass456!` (padrão)

### **Comandos Úteis**
```bash
# Gerenciar serviço
sudo systemctl status odoo18
sudo systemctl restart odoo18
sudo systemctl stop odoo18

# Ver logs
sudo tail -f /var/log/odoo18/odoo.log
sudo journalctl -u odoo18 -f

# Configuração
sudo nano /etc/odoo18.conf
```

### **Estrutura de Arquivos**
```
/opt/odoo18/               # Diretório principal
├── odoo-server/           # Código fonte Odoo
├── odoo18-venv/          # Ambiente virtual Python
├── data/                 # Dados do Odoo
└── start-odoo.sh         # Script de inicialização

/etc/odoo18.conf          # Configuração principal
/var/log/odoo18/          # Logs do sistema
/etc/systemd/system/odoo18.service  # Serviço
```

## 🛠️ Primeira Configuração

### **1. Acessar Interface Web**
1. Abra `http://SEU_IP` no navegador
2. Clique em "Create a new database"
3. Preencha os dados:
   - **Database Name**: exemplo_empresa
   - **Email**: admin@exemplo.com
   - **Password**: sua_senha_admin
   - **Language**: Portuguese (BR)
   - **Country**: Brazil

### **2. Instalar Apps**
- **Sales**: Vendas e CRM
- **Accounting**: Contabilidade
- **Inventory**: Estoque
- **Website**: Site institucional
- **Point of Sale**: PDV

## 🔒 Segurança em Produção

### **Recomendações Essenciais:**

1. **Alterar Senhas Padrão**
   ```bash
   sudo nano /etc/odoo18.conf
   # Altere admin_passwd
   ```

2. **Configurar SSL/HTTPS**
   ```bash
   sudo apt install certbot python3-certbot-nginx
   sudo certbot --nginx
   ```

3. **Backup Automático**
   ```bash
   # Criar script de backup diário
   sudo crontab -e
   # Adicionar: 0 2 * * * pg_dump -U odoo18 nome_db > /backup/odoo_$(date +\%Y\%m\%d).sql
   ```

4. **Firewall Específico**
   ```bash
   # Para produção, seja mais restritivo
   sudo ufw default deny incoming
   sudo ufw allow ssh
   sudo ufw allow 80/tcp
   sudo ufw allow 443/tcp
   ```

## 🐛 Solução de Problemas

### **Problemas Comuns Corrigidos:**

❌ **Erro: ModuleNotFoundError: No module named 'pytz'**
✅ **Solução**: Incluído no script automaticamente

❌ **Erro: phonenumbers module missing**
✅ **Solução**: Pré-instalado no ambiente virtual

❌ **Erro: Permission denied**
✅ **Solução**: Permissões corretas configuradas

❌ **Erro: Database connection failed**
✅ **Solução**: PostgreSQL configurado automaticamente

### **Comandos de Diagnóstico:**
```bash
# Verificar status completo
sudo systemctl status odoo18 postgresql nginx

# Testar conectividade
curl -I http://localhost:8069

# Verificar logs de erro
sudo tail -f /var/log/odoo18/odoo.log | grep ERROR

# Testar ambiente virtual
sudo -u odoo18 bash -c "source /opt/odoo18/odoo18-venv/bin/activate && python -c 'import odoo'"
```

## 📞 Suporte e Referências

- **Documentação Oficial**: [Odoo 18 Documentation](https://www.odoo.com/documentation/18.0/)
- **GitHub Oficial**: [odoo/odoo](https://github.com/odoo/odoo)
- **Fórum Comunidade**: [Odoo Community Forum](https://www.odoo.com/forum)

---

## ⚠️ IMPORTANTE

**Para Produção:**
- ✅ Teste sempre em ambiente de desenvolvimento primeiro
- ✅ Configure backup automático
- ✅ Use HTTPS com certificados SSL
- ✅ Monitore recursos do servidor
- ✅ Mantenha sistema atualizado

**Compatibilidade:**
- ✅ Ubuntu 24.04 LTS (testado)
- ✅ Ubuntu 22.04 LTS (compatível)
- ✅ Debian 12 (compatível com ajustes menores)

Este script representa a **versão mais completa e confiável** para instalação do Odoo 18! 🎉 
