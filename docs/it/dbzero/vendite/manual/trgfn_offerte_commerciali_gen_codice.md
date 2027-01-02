## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_offerte_commerciali_gen_codice`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la tabella su cui è montato
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la riga `offerta_commerciale`, che la fa nascere
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — il registro del lucchetto sul codice
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — il generatore dei codici
> * [script.trgfn_config_sistema_codici_sync_gen_codice](/dbzero/script/funzioni/trgfn_config_sistema_codici_sync_gen_codice) — scrive questa funzione dalla configurazione
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — il lucchetto
> * [vendite.trgfn_contratti_gen_codice](/dbzero/vendite/funzioni/trgfn_contratti_gen_codice) — la gemella del contratto

---

### 🎯 Scopo Principale

Dà il codice a un'offerta quando chi la scrive non lo indica, chiedendolo al generatore dei codici (`OFC-` e sette cifre). Un codice indicato non si tocca.

Ogni revisione è un'offerta con un codice suo.

---

### ⭐ Il codice non cambia mai

Il trigger scatta anche quando qualcuno scrive la colonna del codice, ma lì c'è un lucchetto che parla **prima**: il rifiuto è `E_CODICE_NON_MODIFICABILE`. Senza il lucchetto, svuotare il codice ne farebbe nascere uno nuovo, e l'offerta cambierebbe identità per chiunque la
citi, senza un errore.

⚠️ In manutenzione il lucchetto si può spegnere. In quel caso svuotare il codice **cambia davvero** l'identità dell'offerta.

---

### ⚠️ È generata: non si modifica a mano

La funzione, il suo trigger e la sequenza nascono da una riga di `config.sistema_codici`. Tutte le funzioni di questo tipo sono la stessa funzione, con un nome diverso. Di conseguenza:

* **una modifica fatta qui si perde** alla prima riscrittura, senza avvisare;
* **non si spegne cancellandola**, perché ricompare: si spegne dalla configurazione;
* **cambiare tabella o colonna nella configurazione sposta gli oggetti**: quelli vecchi si cancellano e si ricreano altrove.

---

### Codici errore

La funzione non ne ha di suoi: se manca la configurazione del codice lo dice il generatore (`E_SEQUENZA_NON_CONFIGURATA`).

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_offerte_commerciali_codice.sql` — la forma del codice, e quello indicato da chi scrive.
* `db/pgtap/vendite/offerte_commerciali/test-offerte-commerciali-codice-lock.sql` — il lucchetto.

---

### Note di migrazione

* 2026-08-21 — arriva il lucchetto sul codice. Mancava solo qui, fra le tabelle con un codice generato: era una dimenticanza.

---

{% include-markdown "signature-core.md" %}
