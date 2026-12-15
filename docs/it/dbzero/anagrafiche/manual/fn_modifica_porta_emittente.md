## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_modifica_porta_emittente`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — la porta che modifica
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda, su cui prende il lucchetto
>
> Approfondimento funzioni:
>
> * [script.fn_guard_super_admin](/dbzero/script/funzioni/fn_guard_super_admin) — il permesso
> * [script.fn_porta_url_canonico](/dbzero/script/funzioni/fn_porta_url_canonico) · [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — le due forme dell'indirizzo
> * [script.fn_url_porta_principale](/dbzero/script/funzioni/fn_url_porta_principale) — il link dell'azienda, che segue la principale
> * [anagrafiche.fn_chiave_lucchetto_porta_indirizzo](/dbzero/anagrafiche/funzioni/fn_chiave_lucchetto_porta_indirizzo) — il lucchetto dell'indirizzo, in comune coi due verbi
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) — l'altro verbo delle porte
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

`anagrafiche.fn_modifica_porta_emittente` è il verbo con cui il super admin corregge l'indirizzo di una porta, la
accende o la spegne, e ne decide il titolo di principale.

---

### Indirizzo e stato sempre, il titolo se serve

L'indirizzo e lo stato si passano tutti e due, anche quando cambia solo uno. Il titolo di principale è facoltativo:
vuoto lascia il titolo com'è, vero lo dà alla porta, falso lo toglie. Spegnere la porta le toglie il titolo, e
chiedere insieme una porta spenta e principale è una chiamata sbagliata.

Quando la porta prende il titolo, prima lo perde la principale di prima dell'azienda, poi lo prende questa: l'indice
che vuole una principale per azienda non vede mai due principali.

Senza differenze il verbo non scrive: niente riga nuova nello storico per un salvataggio che non cambia niente.

---

### I lucchetti nell'ordine dell'apertura

Il verbo legge l'azienda della porta, che non cambia, e blocca prima l'azienda, poi la porta, poi l'indirizzo
nuovo con un lucchetto di transazione nella forma della chiave del confronto
(`anagrafiche.fn_chiave_lucchetto_porta_indirizzo`), prima del controllo dell'occupato. È l'ordine del verbo che
apre, così i due non si aspettano a vicenda; e due porte di aziende diverse portate insieme sullo stesso indirizzo
si mettono in fila: la seconda riceve `E_PORTA_INDIRIZZO_OCCUPATO`.

⚠️ Una modifica che lascia un indirizzo lo tiene fino al suo COMMIT: un'apertura concorrente di quell'indirizzo lo
vede ancora occupato, e riceve `E_PORTA_INDIRIZZO_OCCUPATO`. Il rifiuto è prudente: riprovata dopo, passa.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non è il super admin, o non c'è nessuno in sessione.
* `E_SCRIPT_CHIAMATA_NON_VALIDA` — porta, indirizzo o stato mancanti; una porta spenta e principale insieme; una
  porta che non c'è (le porte non si cancellano: nessun modulo manda un id che non esiste).
* `E_PORTA_INDIRIZZO_NON_VALIDO` — l'indirizzo non ha la forma di un indirizzo web.
* `E_PORTA_INDIRIZZO_OCCUPATO` — l'indirizzo è di un'altra porta, accesa o spenta.

---

### Test

* `db/pgtap/anagrafiche/test-porte-emittente-v1.sql` (6, 13, 14, 17) — `SECURITY DEFINER` e dell'app; la modifica
  cambia l'indirizzo nella forma canonica e non prende quello di un'altra porta; spenta una porta, il risolutore
  risponde con la più corta.
* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` (5, 8, 9, 11-13) — una sola firma del verbo; il titolo
  che si sposta e il link che lo segue; spegnere la principale le toglie il titolo; riaccendere non lo ridà, e falso
  lo toglie; spenta e principale insieme; uno schema non web.
* `db/pgtap/anagrafiche/test-porte-lucchetto-indirizzo-v1.sql` (3) — il lucchetto dell'indirizzo viene dopo quello
  della porta e prima del controllo dell'occupato.

---

### Note di migrazione

* 2026-12-15 — prende il lucchetto dell'indirizzo dopo quello della porta e prima del controllo dell'occupato.
* 2026-12-04 — scrive l'url pubblico e decide il titolo di principale; una sola firma.
* 2026-12-03 — nasce.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
