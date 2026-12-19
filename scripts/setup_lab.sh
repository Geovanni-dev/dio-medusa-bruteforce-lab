#!/bin/bash
# Script de configuracao do laboratorio local (Fedora).
# Execute com sudo. Configura vsftpd apenas em 127.0.0.1 e cria o
# usuario de teste "teste" com senha fraca "123456" propositalmente,
# para demonstrar o ataque de forca bruta com Medusa.
set -e

echo "== Instalando medusa e vsftpd =="
dnf install -y medusa vsftpd

echo "== Configurando vsftpd (somente 127.0.0.1) =="
cp -n /etc/vsftpd/vsftpd.conf /etc/vsftpd/vsftpd.conf.bak || true
grep -q '^listen_address=' /etc/vsftpd/vsftpd.conf && \
  sed -i 's/^listen_address=.*/listen_address=127.0.0.1/' /etc/vsftpd/vsftpd.conf || \
  echo 'listen_address=127.0.0.1' >> /etc/vsftpd/vsftpd.conf
sed -i 's/^anonymous_enable=.*/anonymous_enable=NO/' /etc/vsftpd/vsftpd.conf
sed -i 's/^local_enable=.*/local_enable=YES/' /etc/vsftpd/vsftpd.conf
sed -i 's/^write_enable=.*/write_enable=NO/' /etc/vsftpd/vsftpd.conf

echo "== Criando usuario de teste local 'teste' =="
id teste &>/dev/null || useradd -m teste
echo "teste:123456" | chpasswd

echo "== Habilitando e iniciando vsftpd =="
systemctl enable --now vsftpd

echo "== OK =="
systemctl status vsftpd --no-pager | head -10
