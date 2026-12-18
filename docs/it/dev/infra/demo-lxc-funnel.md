# Demo pubblica temporanea: LXC + Tailscale Funnel

> **Ultimo aggiornamento**: 18 dicembre 2026
>
> **Destinatari**: chi deve mostrare ZeroErp a qualcuno fuori dalla rete per qualche giorno.
>
> ✅ **Eseguita dall'inizio alla fine il 17 dicembre 2026** (container 105): le correzioni trovate
> strada facendo sono già nei passi qui sotto.

Un container separato con applicazione, database e segreti propri. Il link è
`https://demo.<tailnet>.ts.net`: chi lo riceve apre il browser e basta.

```text
Internet ──HTTPS──> Tailscale Funnel ──> Nginx 127.0.0.1:8088 ──> Gunicorn ──> PostgreSQL 19
                                         └────────────── tutto dentro l'LXC ─────────────┘
```

**Dove si lancia ogni blocco** è scritto nel titolo del passo:

| Nome            | Prompt                                               |
| --------------- | ---------------------------------------------------- |
| **PROXMOX**     | `root@proxmox-node1`                                 |
| **DEMO**        | `root@demo`, entrando da Proxmox con `pct enter 105` |
| **BACKEND-DEV** | `tid@backend-dev`                                    |
| **DBDEV**       | la VM del database                                   |

⛔ **Niente blocchi incollati senza guardare i valori.** Quelli da adattare sono le variabili
in testa al blocco (`RETE`, `TAILNET`, …): si correggono lì e il resto si incolla com'è.

---

## 1. Creare il container — PROXMOX

Prima si guarda, senza cambiare nulla:

```bash
pct list; qm list                     # il 105 deve essere libero
free -m                               # «available» sopra 3000
pvesm status --content rootdir        # gli storage che accettano container
pct config 102 | grep net0            # bridge e rete in uso
pveam update
pveam available --section system | grep 'debian-13.*amd64'
```

L'IP deve essere libero. Il `ping` non basta, perché una macchina può ignorarlo: dopo il
tentativo, `ip neigh` deve dire `FAILED`. Un indirizzo `lladdr` vuol dire occupato.

```bash
ping -c 2 192.168.X.51; ip neigh show 192.168.X.51
```

Poi si crea, adattando le prime quattro righe. La catena di `&&` si ferma al primo errore:

```bash
RETE=192.168.X                        # le prime tre cifre della LAN
IP=$RETE.51
STORAGE=fast-vm
TEMPLATE=debian-13-standard_13.6-1_amd64.tar.zst

pveam download local $TEMPLATE \
&& pct create 105 local:vztmpl/$TEMPLATE \
  --hostname demo --unprivileged 1 --features nesting=1 \
  --cores 2 --memory 2048 --swap 1024 \
  --rootfs $STORAGE:20 \
  --net0 name=eth0,bridge=vmbr0,ip=$IP/24,gw=$RETE.1 \
  --nameserver 1.1.1.1 --onboot 0 \
&& pct set 105 --dev0 /dev/net/tun \
&& pct set 102 --memory 8192 \
&& pct start 105

pct list                              # 102 e 105 «running»
free -m                               # «available» sopra 2000
pct exec 105 -- ping -c 2 deb.debian.org
```

- `/dev/net/tun` serve a Tailscale (Proxmox 8.2 o successivo).
- `pct set 102` abbassa `backend-dev` da 10 a 8 GB, per lasciare posto alla demo. Ha effetto
  subito.
- Il DNS è esterno (`1.1.1.1`) di proposito: al passo 8 la LAN viene chiusa.

## 2. Pacchetti di base — DEMO

La lingua va impostata **prima** di PostgreSQL: il cluster nasce con quella, e il database
di sviluppo è `it_IT.UTF-8`.

```bash
apt update && apt -y full-upgrade
apt -y install locales curl ca-certificates openssh-server postgresql-common
sed -i 's/^# *it_IT.UTF-8/it_IT.UTF-8/' /etc/locale.gen && locale-gen
update-locale LANG=it_IT.UTF-8
timedatectl set-timezone Europe/Rome
exit
```

Rientrare con `pct enter 105`, poi:

```bash
export LANG=it_IT.UTF-8
/usr/share/postgresql-common/pgdg/apt.postgresql.org.sh -y
apt -y install postgresql-19 postgresql-19-postgis-3 postgresql-19-plpgsql-check \
  postgresql-19-pgtap pgagent \
  redis-server nginx nftables python3 \
  libpango-1.0-0 libpangoft2-1.0-0 libharfbuzz0b libharfbuzz-subset0 libfontconfig1 \
  libcairo2 libgdk-pixbuf-2.0-0 shared-mime-info fonts-dejavu-core fonts-liberation \
  libssl3 libffi8 libsqlite3-0 libbz2-1.0 libreadline8 liblzma5 libgdbm6

mkdir -p /etc/systemd/system/postgresql@19-main.service.d
printf '[Service]\nLimitNOFILE=65536\n' > /etc/systemd/system/postgresql@19-main.service.d/override.conf
systemctl daemon-reload && systemctl restart postgresql@19-main

# L'utente dell'applicazione: stesso nome e percorsi di backend-dev, ma SENZA sudo
adduser tid
```

pgAgent serve solo perché l'estensione è nel dump: il suo demone non va avviato.

## 3. Copiare applicazione e build — BACKEND-DEV

La prima connessione resta aperta, così la password si scrive una volta sola.

```bash
cd ~/apps/ZeroErp
DEMO=tid@192.168.X.51
S="-o ControlPath=$HOME/.ssh/demo-%C"
ssh $S -o ControlMaster=yes -o ControlPersist=30m -fN $DEMO

# Codice: solo i file versionati, senza cronologia git e senza .env
ssh $S $DEMO 'mkdir -p ~/apps/ZeroErp ~/.pyenv/versions ~/demo-dist'
git archive HEAD backend scripts/sql | ssh $S $DEMO 'tar -x -C ~/apps/ZeroErp'
scp $S backend/deploy/nginx/zeroerp-demo.conf $DEMO:apps/ZeroErp/

# Python e dipendenze: stesso Debian, stesso percorso, quindi si copiano
tar -C ~/.pyenv/versions -cz 3.15.2 | ssh $S $DEMO 'tar -xz -C ~/.pyenv/versions'
tar -C backend -cz .venv | ssh $S $DEMO 'tar -xz -C ~/apps/ZeroErp/backend'

# Frontend: si compila qui, che ha più memoria; si copia solo se la build riesce
(cd frontend && npm run build) \
  && tar -C frontend/dist -cz . | ssh $S $DEMO 'rm -rf ~/demo-dist/* && tar -xz -C ~/demo-dist'
```

Verifica, sempre da `backend-dev`:

```bash
ssh $S $DEMO 'cd ~/apps/ZeroErp/backend && .venv/bin/python -c "import django, psycopg, weasyprint; print(django.__version__)"; ls ~/demo-dist; ls -a | grep env'
```

Devono comparire la versione di Django, `index.html` con `assets`, e **nessun** `.env.systemd`.

⛔ **Non copiare** `.env.systemd`, `backend/var/` (contiene copie dei segreti) o `~/.ssh`.

## 4. Copiare il database

**DBDEV** — i registri tecnici si copiano vuoti:

```bash
sudo -u postgres pg_dump -Fc -d zeroerp \
  --exclude-table-data=dbops.request_log \
  --exclude-table-data=dbops.error_log > ~/zeroerp-demo.dump
scp ~/zeroerp-demo.dump tid@192.168.X.51:
rm ~/zeroerp-demo.dump
```

**DEMO** — ruoli e ripristino:

```bash
cd /home/tid/apps/ZeroErp
( umask 077; for r in OWNER JOB APP LOG; do echo "$r=$(openssl rand -hex 24)"; done > /root/demo-db.env )
. /root/demo-db.env

runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -v fase=ruoli -v db_name=zeroerp \
  -v owner_password="$OWNER" -v job_password="$JOB" \
  -v app_password="$APP" -v log_password="$LOG" < scripts/sql/provision_zeroerp.sql

# Ruolo personale citato nei permessi del dump: qui non può collegarsi
runuser -u postgres -- psql -X -c "CREATE ROLE titodb NOLOGIN"
runuser -u postgres -- psql -X -c \
  "ALTER DATABASE zeroerp SET search_path = \"\$user\", public, topology"

# LC_ALL=C: messaggi in inglese, altrimenti la ricerca di «error:» non troverebbe niente
runuser -u postgres -- env LC_ALL=C pg_restore -d zeroerp < /home/tid/zeroerp-demo.dump 2> /root/restore.log
echo "esito: $?"                          # 0 = nessun errore
grep -A2 'error:' /root/restore.log | head -40

# Controprova: su dbdev la stessa query deve dare gli stessi numeri
runuser -u postgres -- psql -X -d zeroerp -c "SELECT
  (SELECT count(*) FROM pg_class WHERE relkind = 'r') AS tabelle,
  (SELECT count(*) FROM pg_proc) AS funzioni,
  (SELECT count(*) FROM pg_trigger WHERE NOT tgisinternal) AS trigger,
  (SELECT count(*) FROM pg_policy) AS policy,
  (SELECT count(*) FROM django.auth_user) AS utenti"
```

Sono innocui solo gli errori «esiste già» su schemi ed estensioni. Con qualunque altro
errore ci si ferma qui.

## 5. Togliere dalla copia le credenziali — DEMO

La copia porta con sé password degli utenti, secondi fattori e caselle email. Si azzerano
**prima** di accendere l'applicazione. I trigger si sospendono per la sola transazione.

```bash
cd /home/tid/apps/ZeroErp
runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -d zeroerp <<'SQL'
BEGIN;
SET LOCAL session_replication_role = replica;
UPDATE django.auth_user SET password = '!' || encode(gen_random_bytes(20), 'hex');
DELETE FROM config.auth_totp_device;
UPDATE config.email_account
   SET smtp_host = 'smtp.invalid', smtp_username = 'demo', smtp_password_encrypted = '';
COMMIT;
SQL

# Diritti, verifica del proprietario e canale dei registri degli errori
runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -d zeroerp -v fase=post \
  < scripts/sql/provision_zeroerp.sql
runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -d zeroerp \
  < scripts/sql/provision_dblink_log_channel.sql

. /root/demo-db.env
cat > /etc/postgresql-common/pg_service.conf <<'E'
[zeroerp_log]
host=127.0.0.1
port=5432
dbname=zeroerp
user=zeroerp_log
passfile=/var/lib/postgresql/.pgpass
E
chmod 644 /etc/postgresql-common/pg_service.conf
echo "127.0.0.1:5432:zeroerp:zeroerp_log:$LOG" > /var/lib/postgresql/.pgpass
chown postgres: /var/lib/postgresql/.pgpass && chmod 600 /var/lib/postgresql/.pgpass
rm /home/tid/zeroerp-demo.dump
```

La fase `post` deve finire con «un owner solo: verificato». L'ambiente resta `SVILUPPO`,
copiato dal dump: serve al passo 7 per creare gli utenti di prova.

## 6. Accendere il backend — DEMO

Adattare la prima riga. Non c'è nessuna riga `THROTTLE`: valgono i limiti di
produzione, 5 tentativi di login ogni 5 minuti. L'assistente AI è spento, altrimenti i
visitatori consumerebbero la chiave a pagamento.

```bash
TAILNET=tail1234ef                    # il proprio, dalla console Tailscale > DNS
HOST=demo.$TAILNET.ts.net
. /root/demo-db.env
APPDIR=/home/tid/apps/ZeroErp/backend
PY=$APPDIR/.venv/bin/python

cat > $APPDIR/.env.systemd <<E
DJANGO_SECRET_KEY="$(runuser -u tid -- $PY -c 'import secrets; print(secrets.token_urlsafe(64))')"
DJANGO_FIELD_ENCRYPTION_KEYS="$(runuser -u tid -- $PY -c 'from cryptography.fernet import Fernet; print(Fernet.generate_key().decode())')"
DJANGO_DEBUG=0
DJANGO_API_DOCS_ENABLED=0
DJANGO_ALLOWED_HOSTS="$HOST,localhost,127.0.0.1"
DJANGO_TRUSTED_PROXY_COUNT=1
DJANGO_SECURE_HSTS_SECONDS=0
FRONTEND_URL="https://$HOST"
DB_HOST=127.0.0.1
DB_PORT=5432
DB_NAME="zeroerp"
DB_USER="zeroerp_app"
DB_PASSWORD="$APP"
AI_ENABLED=0
ZEROERP_GUNICORN_WORKERS=2
E
chown tid: $APPDIR/.env.systemd && chmod 600 $APPDIR/.env.systemd

cat > /etc/systemd/system/zeroerp-gunicorn.service <<E
[Unit]
Description=ZeroErp Gunicorn (demo)
After=network.target postgresql.service redis-server.service

[Service]
User=tid
Group=tid
WorkingDirectory=$APPDIR
EnvironmentFile=$APPDIR/.env.systemd
ExecStart=$APPDIR/bin/start-gunicorn.sh
Restart=on-failure
RestartSec=3
NoNewPrivileges=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
E

# Solo i tre processi che servono alle schermate: niente email, fatturazione, digest e smoke
rm -rf /root/units && mkdir /root/units
$APPDIR/bin/install-timers.sh --render-only /root/units
cp /root/units/zeroerp-{coda-lavori,coda-stampa}.{service,timer} \
   /root/units/zeroerp-listen-permessi.service /etc/systemd/system/
sed -i 's/^Group=www-data/Group=tid/' /etc/systemd/system/zeroerp-{coda-lavori,coda-stampa,listen-permessi}.service

systemctl disable --now pgagent 2>/dev/null
systemctl daemon-reload
systemctl enable --now redis-server zeroerp-gunicorn zeroerp-coda-lavori.timer \
  zeroerp-coda-stampa.timer zeroerp-listen-permessi
sleep 8
curl -i http://127.0.0.1:8000/health      # atteso: 200
systemctl --no-pager --failed             # atteso: nessuna unità zeroerp
```

⛔ Non lanciare `install-timers.sh` senza `--render-only`: accenderebbe tutti i processi.

### Nginx

```bash
mkdir -p /var/www/ZeroErp/demo
cp -r /home/tid/demo-dist/. /var/www/ZeroErp/demo/
chmod -R a+rX /var/www/ZeroErp

cat > /etc/nginx/conf.d/zeroerp-ratelimit.conf <<'E'
limit_req_zone $binary_remote_addr zone=zeroerp_auth:10m rate=10r/m;
limit_req_zone $binary_remote_addr zone=zeroerp_api:10m  rate=20r/s;
limit_req_status 429;
limit_req_log_level warn;
E
cp /home/tid/apps/ZeroErp/zeroerp-demo.conf /etc/nginx/sites-available/
ln -sf /etc/nginx/sites-available/zeroerp-demo.conf /etc/nginx/sites-enabled/
rm -f /etc/nginx/sites-enabled/default
nginx -t && systemctl restart nginx
curl -I http://127.0.0.1:8088/            # atteso: 200
```

## 7. Creare gli accessi — DEMO

```bash
cd /home/tid/apps/ZeroErp/backend
runuser -u tid -- bin/run-command.sh provision_utenti_sviluppo --nuove-password
```

Il comando stampa le password nuove degli utenti `dev.*` e, per chi deve averlo, la chiave
del secondo fattore, da inserire a mano in un'app di autenticazione. Si salvano in un
gestore di password: non vengono mostrate una seconda volta.

Tutti gli altri utenti non possono entrare: il passo 5 ha tolto loro la password. Al cliente
si dà **un solo** utente, quello col perimetro più stretto che basta alla demo, e **mai**
`dev.smoke`, che è super admin.

### Riusare un operatore che c'era già

Gli utenti `dev.*` vedono solo l'azienda di prova A. Per mostrare i dati di un'altra azienda
si ridà la password a un operatore **non amministratore** già presente nella copia. La
password si scrive a mano e non resta nella cronologia.

```bash
cd /home/tid/apps/ZeroErp/backend
UTENTE=nome.utente
read -rsp "Password nuova per $UTENTE: " PW; echo
HASH=$(printf %s "$PW" | runuser -u tid -- bash -c 'source bin/carica-env.sh && carica_env_zeroerp "$PWD" && DJANGO_SETTINGS_MODULE=zeroerp_backend.settings .venv/bin/python -c "
import sys, django; django.setup()
from django.contrib.auth.hashers import make_password
from django.contrib.auth.password_validation import validate_password
p = sys.stdin.read(); validate_password(p); print(make_password(p))"' | tail -1)
unset PW
[ -n "$HASH" ] && runuser -u postgres -- psql -X -v ON_ERROR_STOP=1 -d zeroerp -v h="$HASH" -v u="$UTENTE" <<'SQL'
BEGIN;
SET LOCAL session_replication_role = replica;
UPDATE django.auth_user SET password = :'h' WHERE username = :'u' AND is_active RETURNING username;
COMMIT;
SELECT * FROM script.fn_totp_obbligatorio((SELECT id FROM django.auth_user WHERE username = :'u'));
SQL
```

L'ultima riga dice se il secondo fattore è obbligatorio: in quel caso lo si configura al primo
ingresso.

## 8. Chiudere la rete — DEMO

Dalla demo non si deve poter raggiungere la rete di casa, gli altri nodi Tailscale o un
server di posta. Le connessioni che **arrivano** dalla LAN continuano a funzionare.

```bash
# La prova va fatta PRIMA e DOPO, verso una porta che di sicuro risponde (SSH di backend-dev):
# se già prima dicesse «chiusa», l'indirizzo sarebbe sbagliato e la prova non varrebbe niente.
VICINO=192.168.X.8
prova_lan() { timeout 3 bash -c "</dev/tcp/$VICINO/22" 2>/dev/null && echo aperta || echo chiusa; }
prova_lan                                 # deve dire «aperta»

cat > /etc/nftables.conf <<'E'
#!/usr/sbin/nft -f
table inet demo
delete table inet demo
table inet demo {
  chain uscita {
    type filter hook output priority 0; policy accept;
    oifname "lo" accept
    ct state established,related accept
    tcp dport { 25, 465, 587 } reject
    oifname "tailscale0" reject
    ip daddr { 10.0.0.0/8, 172.16.0.0/12, 192.168.0.0/16 } reject
    ip6 daddr fc00::/7 reject
  }
}
E
nft -c -f /etc/nftables.conf && systemctl enable nftables && systemctl restart nftables
systemctl disable --now ssh               # le copie sono finite: si entra con pct enter

prova_lan                                 # deve dire «chiusa»
curl -sI https://deb.debian.org | head -1 # Internet deve funzionare
```

## 9. Tailscale e apertura del link

Nella console di Tailscale, una volta sola:

1. **DNS**: attivare MagicDNS e **HTTPS Certificates**.
2. **Access controls**: aggiungere queste voci a quelle che ci sono già.

```json
"tagOwners": { "tag:demo": ["autogroup:admin"] },
"nodeAttrs": [ { "target": ["tag:demo"], "attr": ["funnel"] } ]
```

**DEMO**:

```bash
curl -fsSL https://tailscale.com/install.sh | sh
tailscale up --hostname=demo --advertise-tags=tag:demo --accept-dns=false --accept-routes=false
tailscale status                          # il nome deve essere «demo», non «demo-1»

tailscale funnel --bg http://127.0.0.1:8088
tailscale funnel status
```

Se il nome è diverso da `demo`, va corretto in `.env.systemd` (`FRONTEND_URL` e
`DJANGO_ALLOWED_HOSTS`), poi `systemctl restart zeroerp-gunicorn`.

## 10. Verifica prima di dare il link

Dal telefono **in 4G, con Tailscale spento**:

- [ ] la pagina si apre e il certificato è valido;
- [ ] il login funziona, secondo fattore compreso;
- [ ] una lista si apre e un PDF viene generato;
- [ ] `https://demo.<tailnet>.ts.net/media/` risponde 404;
- [ ] in `/var/log/nginx/zeroerp-demo.access.log` compare l'IP del telefono, **non** `127.0.0.1`.

A questo punto, su **PROXMOX**, si salva lo stato pulito. Su uno storage a cartella (`dir`)
gli snapshot dei container non esistono: si fa un backup.

```bash
vzdump 105 --storage nas-backup --mode stop --compress zstd
```

## Uso quotidiano

| Serve                        | Comando                                          | Dove    |
| ---------------------------- | ------------------------------------------------ | ------- |
| Chiudere il link             | `tailscale funnel reset`                         | DEMO    |
| Riaprirlo (stesso indirizzo) | `tailscale funnel --bg http://127.0.0.1:8088`    | DEMO    |
| Vedere chi entra             | `tail -f /var/log/nginx/zeroerp-demo.access.log` | DEMO    |
| Errori del backend           | `journalctl -u zeroerp-gunicorn -n 100`          | DEMO    |
| Aggiornare il sistema        | `apt update && apt -y upgrade`                   | DEMO    |
| Tornare allo stato pulito    | vedi sotto                                       | PROXMOX |
| Staccare tutto subito        | `pct stop 105`                                   | PROXMOX |

### Aggiornare la demo col codice nuovo

SSH sulla demo è spento (passo 8): i file passano da Proxmox con `pct pull` e `pct push`.
Si porta ciò che è **committato**, come al passo 3; `.env`, `.venv` e database restano quelli
della demo. ⚠️ Un aggiornamento che porta changeSet nuovi del database non basta così: la
copia del database va rifatta (passo 4).

```bash
# BACKEND-DEV
cd ~/apps/ZeroErp
(cd frontend && npm run build) \
  && git archive -o /tmp/demo-agg.tar HEAD backend \
  && tar -rf /tmp/demo-agg.tar -C frontend dist

# PROXMOX
pct pull 102 /tmp/demo-agg.tar /root/demo-agg.tar \
  && pct push 105 /root/demo-agg.tar /tmp/demo-agg.tar && rm /root/demo-agg.tar

# DEMO
chmod 644 /tmp/demo-agg.tar \
  && runuser -u tid -- tar -xf /tmp/demo-agg.tar -C /home/tid/apps/ZeroErp backend \
  && rm -rf /var/www/ZeroErp/demo/* \
  && tar -xf /tmp/demo-agg.tar -C /var/www/ZeroErp/demo --strip-components=1 dist \
  && chmod -R a+rX /var/www/ZeroErp \
  && systemctl restart zeroerp-gunicorn && rm /tmp/demo-agg.tar
sleep 3; curl -s -o /dev/null -w '%{http_code}\n' http://127.0.0.1:8088/     # atteso 200
```

Dal browser si ricarica forzando (Ctrl+F5), o resta la versione vecchia in memoria. Il backup
si rifà **dopo** l'aggiornamento.

Per tornare allo stato pulito si ripristina il backup. ⚠️ Sovrascrive il container:

```bash
pvesm list nas-backup --vmid 105      # copiare il nome completo del backup
BACKUP=nas-backup:backup/NOME-DEL-FILE
pct stop 105 && pct restore 105 $BACKUP --storage fast-vm --force && pct start 105
```

## A demo finita — PROXMOX

⚠️ `pct destroy` cancella il container e i suoi dati in modo definitivo.

```bash
pct exec 105 -- tailscale funnel reset
pct exec 105 -- tailscale logout
pct stop 105
pct destroy 105
pct set 102 --memory 10230
```

Infine si toglie il nodo `demo` dalla console di Tailscale, se compare ancora.
