## 📘 Documentazione Concettuale – Funzione `script.fn_identita_di_sessione`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) · [script.fn_ruolo_applicativo_di_sessione](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) — le sedi sorelle: l'utente e la veste
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — il perimetro del cliente, che parte dall'identità
> * [script.fn_get_identita_sr_perimetro](/dbzero/script/funzioni/fn_get_identita_sr_perimetro) — il perimetro del fornitore
> * [script.fn_current_identita_context](/dbzero/script/funzioni/fn_current_identita_context) — veste, identità e soggetto in una riga
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — il rifiuto, a nome di chi legge
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — le identità: una riga per veste di una credenziale
>
> Guide:
>
> * [Contratto GUC `app.*`](/guide/contratto-guc-app) — chi scrive e chi legge i valori di sessione

---

### 🎯 Scopo Principale

Dà l'identità con cui la sessione sta lavorando: l'id della riga di `anagrafiche.identita_digitali`
che il backend scrive nella sessione (`app.current_identita_id`) a ogni chiamata autenticata. Una
credenziale può avere più identità (operatore, cliente di un'azienda, cliente di un'altra): questa è
quella scelta per la sessione. Le policy del cliente e del fornitore partono da qui per calcolare
che cosa la sessione vede.

---

### Che cosa risponde

* **L'id dell'identità**, se la sessione ne porta uno.
* **Niente** (`NULL`) se la sessione non ha un'identità. Il perimetro di «nessuna identità» è vuoto:
  le policy che lo ricevono non mostrano righe.
* **Un errore** se la sessione porta qualcosa che non è un id: lettere, segni, spazi, zero, zeri in
  testa, un numero oltre il massimo.

---

### Il rifiuto nomina chi leggeva

Chi la chiama passa il proprio nome: la funzione, oppure la policy con la sua tabella
(`schema.tabella.policy`). Prima la conversione era scritta in ogni policy, e un valore sbagliato
dava un errore grezzo di PostgreSQL a ogni lettura della tabella, senza dire da dove venisse.

---

### Che cosa non fa

Non controlla che l'identità **esista**, sia accesa o sia della credenziale in sessione: sono
controlli del backend, prima di scriverla, e delle funzioni di perimetro, che per un'identità spenta
o inesistente rispondono con un perimetro vuoto.

---

### Nelle policy, una volta per istruzione

Come le sorelle, sta dentro una sottoquery non correlata della policy, insieme alla funzione di
perimetro a cui passa l'identità: il database la valuta una volta per istruzione.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la sessione porta un valore che non è l'id di un'identità.

---

### Test

`db/pgtap/script/test-sedi-veste-e-identita-di-sessione-v1.sql`: la forma, le risposte, i valori
rifiutati, il nome di chi legge, e il presidio del catalogo (nessuna funzione, vista o policy legge
il valore da sé).

---

### Note di migrazione

* 2026-12-24 — nasce dalle conversioni di `app.current_identita_id` scritte nelle policy del cliente
  e del fornitore e in `script.fn_current_identita_context`, che passano qui nello stesso giro
  (`20261224-23`, `-28`, `-32 … -41`).

---

{% include-markdown "signature-core.md" %}
