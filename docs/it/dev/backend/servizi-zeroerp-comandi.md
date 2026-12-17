# Servizi ZeroERP — i comandi

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> **Destinatari**: chi amministra il server backend o ci sviluppa sopra.
>
> **Vedi anche** — schemi DB:
>
> * [dbops.processi](/dbzero/dbops/tabelle/processi) — il catalogo dei processi, col default acceso/spento per ambiente
> * [dbops.processi_accensione](/dbzero/dbops/tabelle/processi_accensione) — la scelta fatta a mano su questa installazione
> * [maintenance.job_run_log](/dbzero/maintenance/tabelle/job_run_log) — il giornale delle corse
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [maintenance.fn_sveglia_accesa](/dbzero/maintenance/funzioni/fn_sveglia_accesa) — dice se un processo è acceso su questa installazione
>
> **Vedi anche** — guide correlate:
>
> * [Playbook operativo backend](play-book-operativo-backend.md) — come i servizi si installano: §8 Gunicorn, §15-16 processi automatici
> * [I lavori automatici](/guide/processi-automatici-classe-e-identita) — che natura hanno e per conto di chi girano
> * [Gunicorn in sviluppo](gunicorn-dev-autoreload.md) — ricaricare il codice, a mano o in automatico

---

Foglio pratico per il **server backend**: quali servizi systemd ha ZeroERP e con
quali comandi si accendono, si spengono e si guardano.

## I servizi

Ci sono due tipi di unit, e si comandano in modo diverso:

* **sempre acceso** (`.service`): gira di continuo. Si fa `start`/`stop`/`restart`
  sul `.service`;
* **a sveglia** (`.timer` + `.service`): il **timer** sveglia il `.service`, che
  fa un giro e si chiude. Si ferma o si riavvia il **`.timer`**.

| Unit | Tipo | Cosa fa | Se lo fermi |
| --- | --- | --- | --- |
| `zeroerp-gunicorn` | sempre acceso | il backend (API) | l'applicazione non risponde |
| `zeroerp-listen-permessi` | sempre acceso | tiene allineata la cache dei permessi (LISTEN/NOTIFY) | i permessi cambiati non arrivano finché non riparte; il presidio dei processi lo segnala con `SERVIZIO_GIU` |
| `zeroerp-coda-lavori` | sveglia, ogni minuto | esegue la coda dei lavori, compreso «Esegui ora» | «Esegui ora» e i lavori accodati restano fermi |
| `zeroerp-coda-stampa` | sveglia, ogni 2 minuti | produce i PDF in coda | le stampe restano in coda |
| `zeroerp-send-pending-emails` | sveglia, ogni 5 minuti | spedisce le email in coda e ritenta quelle non partite | le email in coda restano ferme |
| `zeroerp-digest-presidi-giornaliero` | sveglia ogni ora, lavora una volta al giorno dalle 07:00 | la mail dei presidi | nessuna mail di allarme |
| `zeroerp-digest-presidi-settimanale` | sveglia ogni ora, lavora una volta a settimana dal lunedì alle 07:30 | la mail settimanale (registri, battito) | nessuna mail settimanale |
| `zeroerp-fatturazione-immediata` | sveglia, ogni 2 minuti | giro di fatturazione immediata | nessuna fattura dalla corsia immediata |
| `zeroerp-fatturazione-differita` | sveglia ogni ora, lavora una volta al mese dal giorno 1 | giro di fatturazione differita | nessuna fattura dalla corsia differita |
| `zeroerp-smoke-notturno` | sveglia ogni ora, lavora una volta al giorno dalle 02:30 | il giro notturno di tutti gli smoke; una regressione arriva nella mail delle 07:00 | gli smoke tornano a dipendere da chi si ricorda di lanciarli |

Gli orari di chi lavora una volta per periodo sono nel **fuso dell'azienda**, non
in quello della macchina. Se a quell'ora il server è spento, la corsa si recupera
alla prima sveglia utile dello stesso giorno, settimana o mese.

⚠️ Questa tabella **descrive** il deploy e non lo sostituisce: cadenze e comandi
stanno in [`backend/deploy/sveglie.json`](../../../../backend/deploy/sveglie.json)
(Gunicorn no: si installa a parte). Gli unit si cambiano sui **template** in
`backend/deploy/systemd/`, mai in `/etc/systemd/system`: `install-timers.sh`
riscrive tutto a ogni giro.

## Timer attivo non vuol dire processo acceso

Su ogni macchina **tutti i timer sono attivi**, compresi quelli della
fatturazione. Se il processo lavora lo decide il **database**: a ogni sveglia (e
a ogni avvio del listener) l'unit chiede prima se il processo è acceso su questa
installazione e, per chi ha un orario, se il lavoro del periodo è ancora da fare.

```text
timer → il processo è acceso? → il lavoro è dovuto adesso? → corsa
              │ no                     │ no
              └── salta, senza errore ─┘
```

Se il controllo stesso si rompe (database irraggiungibile, ambiente
dell'installazione non dichiarato), l'unit risulta **fallita**.

| Processo | In sviluppo | In produzione | Si può cambiare a mano? |
| --- | --- | --- | --- |
| code dei lavori, email, digest, listener | acceso | acceso | no, non si spengono |
| coda di stampa | acceso | acceso | sì |
| fatturazione (le due corsie insieme) | **spento** | **spento** | sì |
| smoke notturno | acceso | **spento** | solo in sviluppo: scrive dati di prova |

Si accende e si spegne dall'applicazione, col motivo: **Strumenti → Diagnostica →
Processi automatici**, nel drawer del processo («Accendi», «Spegni», «Torna al
default»). Fermare il `.timer` con `systemctl` è un gesto di manutenzione:
`install-timers.sh` lo riaccende.

⛔ La **fatturazione emette documenti**: si accende solo su un'installazione
dichiarata pronta, mai «per prova».

## I comandi

Al posto di `<unit>` va il nome della tabella, per esempio `zeroerp-listen-permessi`.
Per una sveglia, `start`, `stop`, `enable` e `disable` si danno al `.timer`, per
esempio `zeroerp-coda-lavori.timer`: senza estensione systemd intende il `.service`.

| Voglio… | Comando |
| --- | --- |
| vedere tutti gli unit, con lo stato | `systemctl list-units 'zeroerp-*' --all` |
| vedere le sveglie: ultima e prossima | `systemctl list-timers 'zeroerp-*'` |
| vedere se uno gira | `systemctl status <unit>` |
| accendere | `sudo systemctl start <unit>` |
| spegnere | `sudo systemctl stop <unit>` |
| riavviare | `sudo systemctl restart <unit>` |
| accenderlo anche al riavvio della macchina | `sudo systemctl enable --now <unit>` |
| spegnerlo e non farlo ripartire al riavvio | `sudo systemctl disable --now <unit>` |
| leggere il log (ultime 50 righe) | `sudo journalctl -u <unit> -n 50 --no-pager` |
| seguire il log dal vivo | `sudo journalctl -u <unit> -f` |
| log da un'ora precisa | `sudo journalctl -u <unit> --since "2026-12-17 18:00"` |

⚠️ Senza `sudo` (o il gruppo `systemd-journal`) il log mostra solo le righe scritte
dal processo: mancano quelle di systemd, cioè avvii, arresti e fallimenti.

**Come si legge una sveglia che non ha lavorato.** `systemctl status` sul
`.service` dice `inactive (dead)` con `Result: exec-condition`, e può mostrare
`status=1/FAILURE` sul controllo: è un **salto**, non un guasto. Il motivo è nel
log:

| Riga nel log | Significato |
| --- | --- |
| `processo … spento su questa installazione` | il processo è spento nel database |
| `non ancora dovuto` | il periodo aziendale non è cominciato |
| `gia' fatto dal …` | la corsa del periodo c'è già stata |
| `dovuto dal …` | il controllo è passato e la corsa parte |

## Area tecnica — esempi

**Fermare e riaccendere una sveglia per manutenzione**

```bash
sudo systemctl stop  zeroerp-coda-lavori.timer     # niente più sveglie; una corsa già partita finisce
sudo systemctl start zeroerp-coda-lavori.timer     # le sveglie ripartono
```

**Lanciare una corsa adesso.** Dall'applicazione c'è «Esegui ora», nella scheda
«Sveglie» del drawer, per coda di stampa, email e digest: non guarda l'orario, ma
vuole il processo acceso. Da terminale:

```bash
sudo systemctl start zeroerp-coda-stampa.service   # passa dal controllo: se è spento o non dovuto, salta
```

**Lanciare il comando di una sveglia senza systemd**, con lo stesso wrapper e lo
stesso ambiente:

```bash
cd /home/tid/apps/ZeroErp/backend
bin/run-command.sh digest_presidi --cadenza giornaliera --secco
```

`--secco` (solo per il digest) compone la mail e la stampa, senza inviarla e senza
registrare la corsa. ⛔ Il wrapper **non chiede se il processo è acceso**: non si
usa per la fatturazione su un'installazione che non è pronta.

**Ho cambiato codice Python.** Gunicorn non si ricarica da solo. Senza `sudo` e
senza interrompere il servizio:

```bash
kill -HUP $(pgrep -f "gunicorn zeroerp" | head -1)
```

`systemctl reload` non funziona: l'unit non dichiara un comando di reload. Il
listener va riavviato a parte; le sveglie leggono il codice nuovo alla corsa
successiva.

```bash
sudo systemctl restart zeroerp-listen-permessi
```

**Ho cambiato `backend/.env.systemd`.** Qui l'`HUP` non basta: le variabili si
leggono all'avvio del servizio. Le sveglie le rileggono da sole.

```bash
sudo systemctl restart zeroerp-gunicorn zeroerp-listen-permessi
```

**Ho cambiato `sveglie.json` o un template.** Riscrive gli unit, accende tutte le
sveglie dichiarate e toglie quelle che non lo sono più; Gunicorn non lo tocca:

```bash
sudo /home/tid/apps/ZeroErp/backend/bin/install-timers.sh
```

**Provare il presidio dei processi** (collaudo), fermando il listener:

```bash
sudo systemctl stop  zeroerp-listen-permessi   # compare SERVIZIO_GIU
sudo systemctl start zeroerp-listen-permessi   # e rientra
```

**Dopo un riavvio di PostgreSQL** il listener si riconnette da solo, ritentando a
intervalli crescenti. Nel log deve comparire «LISTEN … registrati»:

```bash
journalctl -u zeroerp-listen-permessi -n 20 --no-pager
```

**Fermare tutto ZeroERP** (manutenzione) e ripartire. `install-timers.sh` riaccende
tutte le sveglie; i processi spenti nel database restano spenti:

```bash
sudo systemctl stop 'zeroerp-*.timer' zeroerp-listen-permessi zeroerp-gunicorn
# … e per ripartire:
sudo systemctl start zeroerp-gunicorn
sudo /home/tid/apps/ZeroErp/backend/bin/install-timers.sh
```

**Controllare se una corsa è andata bene.** Dall'applicazione: scheda «Ultime
corse» del drawer del processo. Dal database (un salto non lascia righe):

```sql
SELECT jobname, origine, ok, message, started_at
  FROM maintenance.job_run_log ORDER BY id DESC LIMIT 10;
```
