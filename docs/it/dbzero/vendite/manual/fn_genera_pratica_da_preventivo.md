## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_pratica_da_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il preventivo da cui nasce la pratica
> * [pratiche.pratiche_sorgenti](/dbzero/pratiche/tabelle/pratiche_sorgenti) — il link `ROOT` preventivo → pratica
>
> Approfondimento funzioni:
>
> * [pratiche.fn_crea_pratica](/dbzero/pratiche/funzioni/fn_crea_pratica) — la figlia condivisa che crea la pratica
> * [anagrafiche.fn_get_emittente_fiscale_pk](/dbzero/anagrafiche/funzioni/fn_get_emittente_fiscale_pk) — l'emittente dal billing account
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza del link, dal tipo e dalla chiave del preventivo
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Gestione pratiche](/guide/gestione-pratiche) — la pratica che nasce

---

### 🎯 Scopo Principale

Genera una pratica a partire da un preventivo, e la collega al preventivo come sua origine (link `ROOT`).

Restituisce l'identificativo della pratica.

---

### ⭐ La pratica e il link, o tutti e due o nessuno

Creazione e collegamento stanno in una sola chiamata. In transazioni separate, un link fallito lascerebbe una **pratica orfana**, mai
collegata al preventivo.

La creazione vera è della funzione condivisa `pratiche.fn_crea_pratica`. Questa aggiunge solo ciò che è del preventivo: chi è il cliente,
quale azienda, quale link.

---

### Di chi parla la pratica

La pratica nasce col **billing account del preventivo**: è il cliente di cui parla. Da lui si ricavano il soggetto, il suo ruolo e l'azienda
che emette; dal preventivo viene l'istanza.

---

### La provenienza si calcola prima della pratica

Il link dichiara il preventivo col modello comune: il tipo `PREVENTIVO` e la sua chiave. Si calcola **prima** di creare la pratica, così un
tipo assente o spento ferma tutto subito. Lo verifica poi il guard unico delle provenienze.

Il link `ROOT` non porta un flusso: il flusso riguarda i documenti che la pratica genera strada facendo, non la sua origine.

---

### ⚠️ Lo stato del preventivo non si controlla qui

Che la pratica si generi solo da un preventivo accettato lo controlla il backend prima di chiamare. La funzione da sola crea la pratica in
qualunque stato.

Gira coi diritti di chi la chiama: un preventivo fuori perimetro risponde come inesistente.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PREV_NOT_FOUND` | il preventivo non esiste o non è visibile |
| `E_SORG_CONF` | il tipo `PREVENTIVO` manca o è spento fra le sorgenti |

In più passano, col loro codice, gli errori della creazione della pratica.

---

### Test

* `db/pgtap/vendite/test-fn-genera-pratica-da-preventivo-v1.sql` — la pratica e il link, e nessuna pratica se il link fallisce.
* `db/pgtap/pratiche/test-sorgente-pratiche-sorgenti-v1.sql` — la chiave del preventivo sul link.

---

### Note di migrazione

* 2026-07-08 — nasce la madre atomica: il servizio del backend creava la pratica e il link in transazioni separate.
* 2026-10-08 — la pratica nasce col billing account del preventivo. Cade il ramo «preventivo senza billing account», non più raggiungibile
  (brief-db-istanza-nasce-col-ba).
* 2026-11-08 — il link porta la provenienza tipizzata del modello, al posto dell'uid in testo (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
