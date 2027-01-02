## 📘 Documentazione Concettuale – Funzione `vendite.fn_check_fondo_cancellabile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto di cui si chiede
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — colonna `congela_fiscale`, la soglia della quarta condizione
>
> Approfondimento funzioni:
>
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — consumatore: segnala e prosegue
> * [vendite.fn_applica_cancellazione_fondo_fattura](/dbzero/vendite/funzioni/fn_applica_cancellazione_fondo_fattura) — consumatore: la primitiva del gesto, rifiuta e lo dice
> * [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura) — il gesto «cancella il fondo», che chiama la primitiva
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) · [script.fn_check_fattura_correggibile](/dbzero/script/funzioni/fn_check_fattura_correggibile) — consumatori: un fondo già contabilizzato ferma il recupero del numero e la correzione
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — la stessa soglia, sugli altri satelliti
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il reset del lotto e i fondi che non tocca

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **«perché questo atto di fondo non si può
cancellare?»**, oppure niente, che vuol dire *si può*.

Non scrive niente e non solleva errori di dominio: è un **criterio**, e la
reazione la costruiscono i chiamanti.

---

### Il vocabolario, chiuso

| Motivo | Che cosa dice |
| --- | --- |
| nessuno | si può cancellare |
| `ATTO_NON_TROVATO` | non esiste, **oppure** non è nel perimetro di chi chiede |
| `ATTO_ESEGUITO` | il trasferimento è già stato registrato in contabilità |
| `RIGA_REGISTRATA` | una sua riga contabile è registrata ma l'atto non è eseguito: è **l'invariante rotta** |
| `CONTABILE_CHIUSA` | la sua riga sta in una distinta già chiusa |
| `FIGLIA_CONGELATA` | la fattura che lo ha ricevuto è oltre la soglia fiscale |
| `SISTEMAZIONE_ATTIVA` | un atto di `pagamenti.sistemazioni` lo trattiene |

La distinta chiusa si guarda **anche per le righe non attive**: una riga archiviata resta un fatto, e impedirebbe comunque
la cancellazione dell'atto.

---

### ⭐ È uno il criterio, sono diverse le reazioni

I consumatori vogliono dallo stesso criterio cose opposte:

| Chi | Che cosa fa quando l'atto è bloccato | Perché |
| --- | --- | --- |
| `fn_reset_fondi_fattura` | **segnala e prosegue** | è un giro tecnico su più atti |
| `fn_applica_cancellazione_fondo_fattura`, la primitiva del gesto e dell'annullo di una sistemazione | **rifiuta e lo dice** (`E_…`) | è il gesto di **una persona** su **un** atto, e lì il silenzio è il difetto |
| i controlli del recupero e della correzione | ne fanno un motivo che **ferma l'operazione** in ingresso | il reset che segue non toglierebbe quel fondo |

Due copie del criterio direbbero, senza nessun errore e senza nessun log, che un atto è intoccabile mentre il reset lo
cancella.

---

### ⚠️ L'ordine dei motivi è portante, non estetico

`SISTEMAZIONE_ATTIVA` si dice per **ultimo**, ed è l'unico con un rimedio che l'operatore può davvero compiere (*«annulla la
sistemazione, e il fondo cade con lei»*). Anticiparlo davanti a un blocco definitivo manderebbe a fare un gesto destinato a
fallire.

---

### ⭐ La quarta condizione: la soglia è un dato, non una lista

```text
figlia con congela_fiscale = false   →  il fondo si può ancora cancellare
figlia con congela_fiscale = true    →  congelata: il fondo non si tocca
```

È la stessa soglia che ferma gli altri satelliti della fattura. Si legge dallo stato del documento, e non si riscrive qui come
elenco di stati: sarebbe una copia in più da spostare il giorno in cui il confine si sposta.

⚠️ **Una figlia che non si legge vale congelata.** Se è stata cancellata, o è invisibile sotto la row security, da qui non si può
certificare che sia lavorabile, e un satellite non si tocca su un documento che non si sa leggere. Una figlia che si legge ma
non ha stato invece non blocca, come decide il guard degli altri satelliti. È solo una rete: lo stato della fattura è
obbligatorio.

---

### ⭐ Nessuna porta spegne la quarta condizione

Il criterio non legge nessuna GUC: vale identico per il reset e per il gesto, e nessuno lo può allargare.

Quando una fattura si svuota i controlli d'ingresso la vogliono sotto la soglia, quindi la condizione non scatta, per
costruzione. Se un giorno il reset toccasse una figlia congelata, il fondo resterebbe dov'è: lo stesso comportamento prudente
che il gesto ha già.

---

### Con quali diritti legge

Gira coi diritti di chi chiama. Le primitive che la chiamano girano come proprietario, e il perimetro lo rimettono loro prima
di chiederla. Chiamata dall'applicazione gira sotto la row security, e un atto invisibile vale `ATTO_NON_TROVATO`.
L'applicazione la può eseguire: legge soltanto, e senza porte non apre niente.

⚠️ **Due letture possono essere cieche, quando la chiama l'applicazione.** Distinte e righe contabili hanno la row security: un
chiamante che vede l'atto ma non la sua distinta non vedrebbe `CONTABILE_CHIUSA`. Nel percorso reale non succede, perché la
riga del fondo porta la fattura sorgente e si vede con lei. Comunque **la chiave esterna è la rete**: la cancellazione
fallirebbe forte invece di riuscire in silenzio.

⛔ Farla girare come proprietario aprirebbe la lettura dell'atto stesso, cioè spegnerebbe proprio `ATTO_NON_TROVATO`.

---

### Si legge una volta sola per atto

⚠️ Chiamare il criterio due volte sulla stessa riga significa accettarne metà e rifiutarne l'altra.

---

### ⚠️ Che cosa oggi non copre

* **«Registrata» è riconosciuta dal solo stato `POSTATA`.** Il vocabolario delle righe contabili segna come mossa anche
  `DA_ATTRIBUIRE`, con la colonna `ha_movimento`, che qui non si legge. La riga di un fondo sta in una distinta generata, che
  non si sospende e quindi non ci arriva coi verbi di oggi; la regola però sta nel nome dello stato e non nel vocabolario
  (FO-6).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — l'id manca o non è positivo. Non lo produce nessuna interfaccia: è il chiamante a essere
  rotto.
* `E_CONFIG_MANCANTE` — manca lo stato `POSTATA` delle righe o lo stato `CHIUSA` delle distinte. Senza questo controllo un
  codice assente farebbe dire «nessuna riga registrata», proprio sul caso più grave.

---

### Test

* `db/pgtap/vendite/test-fondo-fattura-cancellazione.sql` — il via libera, la figlia congelata anche con la GUC del reset
  accesa, l'atto che non esiste.
* `db/pgtap/pagamenti/test-sistemazione-annullo-riporto.sql` — l'atto trattenuto da una sistemazione.

---

### Note di migrazione

* 2026-08-31 — nasce estraendo il predicato da `fn_reset_fondi_fattura`, per il gesto manuale
  (brief-db-fondo-fattura-ricalcolo-e-governo).
* 2026-11-25 — esce il ramo che, con `zeroerp.maintenance_reset_lotto_draft` accesa, saltava la
  quarta condizione: l'applicazione poteva accendere la GUC da sé e cancellare il fondo di una
  figlia congelata (brief-db-porte-aperte-dalla-sola-guc).

---

{% include-markdown "signature-core.md" %}
