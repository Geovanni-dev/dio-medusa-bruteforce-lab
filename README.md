# Simulando um Ataque de Brute Force de Senhas com Medusa

Laboratório prático do desafio da **DIO** (Digital Innovation One): uso do
**Medusa** para auditoria de senhas em um serviço **FTP (vsftpd)** rodando
localmente, em ambiente 100% controlado e isolado (sem rede interna de VMs,
sem VirtualBox — tudo no mesmo host, usando `127.0.0.1` como alvo).

> ⚠️ Escopo: todos os testes foram feitos exclusivamente contra
> `127.0.0.1` (o próprio host), com um usuário e senha criados
> especificamente para este laboratório. Nenhum host de terceiros foi
> testado.

## Objetivo

Demonstrar, na prática, como um ataque de força bruta (dictionary attack)
contra um serviço FTP com autenticação fraca funciona, usando o Medusa, e
documentar as medidas de mitigação correspondentes.

## Ambiente

| Item | Detalhe |
|---|---|
| Sistema operacional | Fedora Linux 45 (x86_64) |
| Ferramenta de ataque | Medusa v2.3_devel |
| Serviço alvo | vsftpd (Very Secure FTP Daemon) |
| Alvo | `127.0.0.1` (localhost) |
| Usuário de teste | `teste` |
| Senha de teste (fraca, proposital) | `123456` |

Diferente do roteiro original do desafio (duas VMs Kali + Metasploitable 2
em rede host-only no VirtualBox), este laboratório foi adaptado para rodar
direto no host Fedora, com o vsftpd configurado para escutar e aceitar
conexões apenas em `127.0.0.1`. O resultado prático — um ataque de
dicionário contra um serviço de autenticação — é o mesmo do cenário
proposto.

### Configuração do vsftpd

- `anonymous_enable=NO`
- `local_enable=YES`
- `write_enable=NO`
- `listen_address=127.0.0.1`

Script completo de configuração: [`scripts/setup_lab.sh`](scripts/setup_lab.sh)

## Wordlists

Wordlists simples, criadas para o laboratório (a senha correta do usuário
de teste foi incluída de propósito, para demonstrar o sucesso do ataque):

- [`wordlists/users.txt`](wordlists/users.txt) — `teste`, `admin`, `root`, `ftpuser`, `guest`
- [`wordlists/passwords.txt`](wordlists/passwords.txt) — `123456`, `password`, `admin`, `qwerty`, `letmein`, `123456789`

## Comando executado

```bash
medusa -h 127.0.0.1 -U wordlists/users.txt -P wordlists/passwords.txt -M ftp -t 2
```

- `-h 127.0.0.1` → host alvo (localhost)
- `-U` → wordlist de usuários
- `-P` → wordlist de senhas
- `-M ftp` → módulo de força bruta para FTP
- `-t 2` → 2 threads paralelas

## Resultado

Saída completa salva em
[`images/medusa_ftp_output.txt`](images/medusa_ftp_output.txt).

Trecho relevante — credencial válida encontrada:

```
ACCOUNT CHECK: [ftp] Host: 127.0.0.1 (1 of 1, 0 complete) User: teste (1 of 5, 0 complete) Password: 123456 (1 of 6 complete)
ACCOUNT FOUND: [ftp] Host: 127.0.0.1 User: teste Password: 123456 [SUCCESS]
```

O Medusa testou a combinação de 5 usuários x 6 senhas e encontrou a
credencial válida `teste:123456` logo na primeira tentativa, confirmando
que senhas fracas e previsíveis tornam o serviço vulnerável a ataques de
dicionário em segundos.

Observação: tentativas com o usuário `root` retornaram erro
(`530 rejected username`), pois o vsftpd bloqueia login root por padrão
(`/etc/vsftpd/ftpusers` / `/etc/vsftpd/user_list`) — uma boa prática de
segurança já ativa por padrão no pacote do Fedora.

## Recomendações de mitigação

1. **Políticas de senha forte** — exigir senhas longas, com complexidade
   mínima, e bloquear as senhas mais comuns (como as desta wordlist).
2. **Bloqueio de tentativas (rate limiting / lockout)** — usar `fail2ban`
   ou similar para banir IPs após N tentativas falhas em curto intervalo.
3. **Autenticação multifator (MFA)** — quando o serviço suportar, exigir
   um segundo fator além da senha.
4. **Substituir FTP por SFTP/FTPS** — FTP tradicional trafega credenciais
   em texto claro; SFTP (sobre SSH) ou FTPS (com TLS) evitam captura de
   credenciais em trânsito.
5. **Desabilitar contas e serviços não utilizados** — reduzir a superfície
   de ataque (ex.: já bloquear root, remover usuários de teste após o uso).
6. **Monitoramento e alertas** — logar tentativas de autenticação e
   alertar sobre picos de falhas, indicativos de força bruta.

## Estrutura do repositório

```
.
├── README.md
├── scripts/
│   └── setup_lab.sh          # instala e configura vsftpd + usuário de teste
├── wordlists/
│   ├── users.txt
│   └── passwords.txt
└── images/
    └── medusa_ftp_output.txt # saída completa do ataque
```

## Referências

- [Medusa – Documentação (Foofus)](http://foofus.net/goons/jmk/medusa/medusa.html)
- [Kali Linux – Site Oficial](https://www.kali.org/)
- [DVWA – Damn Vulnerable Web Application](https://github.com/digininja/DVWA)
- [Nmap – Manual Oficial](https://nmap.org/book/man.html)
- [vsftpd – Documentação](https://security.appspot.com/vsftpd.html)

---

Projeto desenvolvido para o desafio **"Simulando um Ataque de Brute Force
de Senhas com Medusa e Kali Linux"** da [DIO](https://www.dio.me/).
