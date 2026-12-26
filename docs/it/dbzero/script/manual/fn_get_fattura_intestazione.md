## 📘 Documentazione Concettuale – Funzione `script.fn_get_fattura_intestazione`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura, sotto row security
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account da cui viene il cliente
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_sistemazioni_guard_dati](/dbzero/pagamenti/funzioni/trgfn_sistemazioni_guard_dati) — il guard che confronta le due fatture di un atto di sistemazione
> * [pagamenti.fn_crea_sistemazione](/dbzero/pagamenti/funzioni/fn_crea_sistemazione) — il verbo che ricava emittente e cliente dalla fattura d'origine
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — il controllo di scope, che è un'altra domanda
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — gli atti di sistemazione

---

### 🎯 Scopo Principale

Dice di chi è e a chi è una fattura, fuori dalla row security: risponde con l'emittente e il cliente della fattura, nient'altro.

---

### 🔴 Chi risolve non è chi applica

`vendite.fatture` ha la row security. Un guard gira coi diritti di chi chiama e, leggendo la fattura da sé, **non distingue «è di un altro cliente» da «non la vedo»**: giudica su un vuoto. A seconda di come è scritto il confronto, o rifiuta nominando la causa sbagliata, o lascia passare. Un guard che confrontasse i clienti di due fatture leggendole da sé direbbe «non sono dello stesso cliente» anche quando lo sono, perché una delle due non si vede.

Per questo il fatto si chiede a questa funzione, che gira coi diritti del proprietario. Che poi l'utente possa scrivere su quei documenti lo decide il controllo di scope, che è un'altra domanda e ha un'altra risposta.

---

### ⚠️ Non allarga nessun perimetro

Risponde con due soggetti su una fattura che il chiamante ha **già nominato**: nessuna riga esce, nessun elenco si popola, nessun dato del documento viene raccontato. Due soggetti da soli non dicono niente di usabile: non un numero, non un importo, non un nome.

---

### Regole

* Nessuna risposta se la fattura non esiste: chi chiama decide che farne, ed è l'unico che sa quale messaggio dare.
* Il percorso di ricerca degli oggetti è fisso, come per ogni funzione che gira coi diritti del proprietario.
* ⚠️ Funziona perché sulle fatture e sui billing account la row security è abilitata e **non forzata**: il proprietario la salta. Con la row security forzata va rivista, come le altre funzioni che leggono un fatto fuori dal perimetro (`fn_resolve_emittente_fiscale_id`, `fn_check_scadenza_di_fattura`).

---

### Chi la usa

* Il guard dei dati degli atti di sistemazione, per entrambe le fatture dell'atto.
* Il verbo che crea un atto di sistemazione: emittente e cliente non li riceve, li prende dalla fattura d'origine, la stessa regola che il guard pretende.

---

### Test

`db/pgtap/pagamenti/test-porta-pagamenti-verbi-v1.sql`.

---

### Note di migrazione

* 2026-08-22 — nasce per il guard degli atti di sistemazione, che leggendo le fatture da sé confondeva «di un altro cliente» con «non la vedo».

---

{% include-markdown "signature-core.md" %}
