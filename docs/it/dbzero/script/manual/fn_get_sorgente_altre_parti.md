## 📘 Documentazione Concettuale – Funzione `script.fn_get_sorgente_altre_parti`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — la lista `altre_parti_selector`
>
> Approfondimento funzioni:
>
> * [script.fn_get_sorgente_controparte_sr_id](/dbzero/script/funzioni/fn_get_sorgente_controparte_sr_id) — la gemella: la controparte
> * [script.fn_sorgente_colonna_parte](/dbzero/script/funzioni/fn_sorgente_colonna_parte) — che cosa porta una colonna
> * [script.fn_sorgente_documento_richiesto](/dbzero/script/funzioni/fn_sorgente_documento_richiesto) — il preambolo comune: tipo, chiave, documento
> * [config.fn_email_destinatari_proposti](/dbzero/config/funzioni/fn_email_destinatari_proposti) — propone i loro contatti
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — chi fa che cosa
> * [Gestione Mail](/guide/gestione-mail) — i destinatari proposti

---

### 🎯 Scopo Principale

Le altre parti di un documento, quelle che non sono la controparte: il vettore della bolla, l'agente dell'ordine.
Una riga per ogni colonna dichiarata nel catalogo e valorizzata sul documento, col nome della colonna e il ruolo che
porta.

---

### ⭐ Destinatari possibili, non la controparte

Le altre parti sono destinatari possibili di una comunicazione sul documento, e non decidono di chi è: lo dice la
controparte. Le colonne si **dichiarano** nel catalogo delle sorgenti, non si scrivono in un elenco nella funzione.
Nessuna riga se il tipo non ne dichiara o se il documento le ha vuote.

---

### Come giudica

Tipo, chiave e documento li giudica il preambolo comune, prima delle colonne: di un documento che non esiste si dice
sempre la stessa cosa. Ogni colonna dichiarata deve portare un ruolo, anche attraverso la sua specializzazione; se
non esiste o porta altro, il catalogo è incoerente.

Lavora coi diritti del proprietario: i documenti hanno la row level security.

---

### Codici errore

* `E_SORG_CONF` — tipo mancante, spento o senza tabella, o colonna dichiarata che non porta un ruolo.
* `E_SORG_KEY_MISSING` — nessuna chiave.
* `E_SORG_NOT_FOUND` — il documento non esiste.

---

### Test

* `db/pgtap/script/test-sorgente-controparte-v1.sql` — il vettore, l'agente, il tipo senza altre parti, i rifiuti.

---

{% include-markdown "signature-core.md" %}
