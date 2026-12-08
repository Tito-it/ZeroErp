## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_dati_societari_guard_tipo_soggetto`

> **Ultimo aggiornamento**: 8 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.dati_societari](/dbzero/anagrafiche/tabelle/dati_societari) — la riga che il trigger ammette o rifiuta
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — la natura e la sua policy dei dati societari
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_guard_dati_societari_required](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_dati_societari_required) — l'altra metà: la riga pretesa, al COMMIT
> * [anagrafiche.trgfn_dati_societari_guard_forma_giuridica](/dbzero/anagrafiche/funzioni/trgfn_dati_societari_guard_forma_giuridica) — il guard della forma, che parla dopo questo
> * [script.trgfn_padri_esistenti](/dbzero/script/funzioni/trgfn_padri_esistenti) — la chiave inesistente, che parla prima

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_dati_societari_guard_tipo_soggetto` rifiuta i dati societari di un soggetto la cui natura
non li ammette (il privato) o che non ha una natura. Scatta alla nascita della riga, subito: il soggetto della riga
poi non si cambia (lucchetto `E_DATI_SOCIETARI_SOGGETTO_IMMUTABILE`).

Il montaggio è `trg_dati_societari_a10_guard_ammessi_dal_tipo_soggetto_ins`, BEFORE INSERT. È un giudizio di valore
(la natura ammette la riga?), quindi fase `a10`: dopo la chiave inesistente (`a09`), che su un soggetto che non
esiste risponde `E_PADRE_INESISTENTE` col campo. Dentro `a10` parla per primo, prima del canale e della forma: lo
dice il nome.

---

### Che cosa controlla, e che cosa no

* **Il soggetto si vede**: un soggetto che non esiste lo dice prima la chiave inesistente; questo ramo
  (`E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO`) resta per chi scrive senza vedere il soggetto.
* **La natura ha una policy**: un soggetto senza natura non sa se la riga gli spetta, e la riga è rifiutata
  (`E_DATI_SOCIETARI_TIPO_DETTAGLIO_NON_CONFIGURATO`).
* **La policy non è `NONE`**: altrimenti `E_DATI_SOCIETARI_TIPO_SOGGETTO_NON_AMMESSO`.

Con `OPTIONAL` e `REQUIRED` la riga passa. Che una natura `REQUIRED` abbia davvero la riga non lo controlla
questo trigger, che vede solo le righe scritte: lo controlla
`anagrafiche.trgfn_soggetti_guard_dati_societari_required`, al COMMIT, su `anagrafiche.soggetti`.

Il trigger non rilegge la riga quando cambia la natura del soggetto: il passaggio verso una natura che non
ammette la riga lo ferma il cambio di natura (`E_CAMBIO_NATURA_CON_DATI_SOCIETARI`).

---

### Codici errore

* `E_DATI_SOCIETARI_SOGGETTO_NON_TROVATO` — chi scrive non vede il soggetto della riga.
* `E_DATI_SOCIETARI_TIPO_DETTAGLIO_NON_CONFIGURATO` — il soggetto non ha una natura, o la natura non ha una
  policy.
* `E_DATI_SOCIETARI_TIPO_SOGGETTO_NON_AMMESSO` — la natura non ammette i dati societari.

---

### Test

* `db/pgtap/anagrafiche/test-dati-societari-policy.sql` — il privato rifiutato, la società di persone con e
  senza riga, la società di capitali che la pretende.
* `db/pgtap/anagrafiche/test-dati-societari-alla-nascita-v1.sql` — il privato con la sola data di costituzione,
  rifiutato e non scartato.
* `db/pgtap/anagrafiche/test-soggetto-natura-identificativo-ruoli-v1.sql` — il montaggio: in `a10`, solo
  all'INSERT.

---

### Note di migrazione

* 2026-12-08 — il montaggio passa da `a05` ad `a10`, col nome di ciò che giudica
  (`trg_dati_societari_a10_guard_ammessi_dal_tipo_soggetto_ins`): in `a05` parlava prima della chiave inesistente
  (brief-db-immutabilita-parla-per-prima, giro 4b).

---

{% include-markdown "it/dbzero/anagrafiche/_dati-societari.md" %}

---

{% include-markdown "signature-core.md" %}
