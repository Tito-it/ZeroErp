## 📘 Documentazione Concettuale – Trigger function `config.trgfn_email_log_guard_registro`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — dove è montato
>
> Approfondimento funzioni:
>
> * [script.fn_email_esito_finale](/dbzero/script/funzioni/fn_email_esito_finale) — quando un esito non cambia più
> * [config.fn_email_log_scrivi_esito](/dbzero/config/funzioni/fn_email_log_scrivi_esito) — la scrittura dell'esito, che passa da qui
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — il registro non si riscrive

---

### 🎯 Scopo Principale

Il guard del registro delle mail: una riga è ciò che è stato spedito, e non si riscrive né si cancella.

---

### Che cosa cambia di una riga

* **L'esito** (stato, errore, tentativi, prossimo tentativo, data d'invio, account), e solo finché la riga non ha un
  esito finale: una mail consegnata non torna fallita, e una fallita a tentativi esauriti non diventa consegnata.
* **Il legame con la bozza**, da vuoto a un valore, una volta.
* **I due id dell'utente**, quando li scrive la cascata della loro chiave esterna: il guard la riconosce dal trovarsi
  annidato in un altro trigger.

Ogni altra colonna non si modifica, e la riga non si cancella. Il salvataggio che riscrive la riga uguale passa.

---

### ⭐ Vale per ogni strada

Anche per i verbi che lavorano coi diritti del proprietario: la garanzia non dipende da chi scrive.

⚠️ Limite dichiarato: il riconoscimento della cascata dall'annidamento lascia passare anche un altro trigger del
database che scrivesse quelle due colonne.

---

### Codici errore

* `E_EMAIL_LOG_IMMUTABILE` — una colonna che non si modifica, coi nomi nel contesto.
* `E_EMAIL_LOG_ESITO_CHIUSO` — l'esito di una riga che ne ha già uno finale.
* `E_EMAIL_LOG_DELETE_VIETATA` — la cancellazione.

---

### Test

* `db/pgtap/config/test-email-log-registro-immutabile-v1.sql` — le colonne ferme, l'esito chiuso, la cancellazione,
  la cascata dell'utente.
* `db/pgtap/dbops/test-immutabilita-parla-per-prima-v1.sql` — il guard parla prima degli altri.

---

{% include-markdown "signature-core.md" %}
