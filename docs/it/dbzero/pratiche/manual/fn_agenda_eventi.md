## 📘 Documentazione Concettuale – Funzione `pratiche.fn_agenda_eventi`

> **Ultimo aggiornamento**: 28 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.eventi_agenda](/dbzero/pratiche/tabelle/eventi_agenda) — gli eventi
> * [config.unita_organizzative](/dbzero/config/tabelle/unita_organizzative) — l'albero dei reparti
>
> Approfondimento funzioni:
>
> * [pratiche.fn_agenda_contesto](/dbzero/pratiche/funzioni/fn_agenda_contesto) — chi guarda, e la vista
> * [pratiche.fn_evento_occorrenze](/dbzero/pratiche/funzioni/fn_evento_occorrenze) — in quali giorni cade una serie
> * [script.fn_scope_evento_agenda](/dbzero/script/funzioni/fn_scope_evento_agenda) — chi legge un evento
> * [pratiche.fn_salta_data_evento_agenda](/dbzero/pratiche/funzioni/fn_salta_data_evento_agenda) — toglie una data da una serie
> * [pratiche.fn_agenda_voci](/dbzero/pratiche/funzioni/fn_agenda_voci) — il lavoro a una scadenza, che gli eventi non sono
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — l'agenda dell'operatore

---

### 🎯 Scopo Principale

Gli eventi che toccano almeno un giorno del periodo chiesto, una riga per occorrenza, già in ordine: per giorno, prima quelli a
giornata intera, poi per ora. Il periodo è al massimo un anno.

È separata da `fn_agenda_voci` perché quella rende **tutto** il lavoro aperto, e una serie senza fine non ha un «tutto». Gli eventi non
entrano nei conteggi.

---

### Le due viste

* `PERSONALE`: i propri e quelli condivisi con chi guarda.
* `REPARTO`: i soli condivisi. Chiede l'azione `vedi_agenda_reparto`, come il resto dell'agenda.

---

### Che cosa sapere per usarla

* `giorno` è quello in cui l'occorrenza **comincia**, ed è la chiave per saltarla. Può cadere prima del periodo chiesto, se l'evento dura
  più giorni.
* `inizio`, `fine`, `giorno_dal` e `giorno_al` sono dell'**occorrenza**. Le colonne `serie_*` sono quelle scritte sull'evento: è quelle
  che si rimandano a `fn_salva_evento_agenda`, o la serie ricomincerebbe dall'occorrenza aperta.
* `mio` dice se chi guarda lo può cambiare.
* `collegato_leggibile` falso: il collegamento c'è, ma chi guarda non può leggerlo. Codice e descrizione sono vuoti. L'id lo riceve
  solo il proprietario, che salvando lo deve rimandare per non perderlo.
* Quali eventi si leggono lo decide la row level security. Non serve l'area `pratiche`.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il periodo manca, è rovesciato o supera l'anno; oppure la vista non esiste.
* `E_PERMESSO_NEGATO` — la vista del reparto senza la sua azione, o nessun utente in sessione.

---

### Test

* `pratiche/test-eventi-agenda-v1`

---

### Note di migrazione

* 2026-12-28 — nasce con gli eventi dell'agenda (brief-db-agenda-operatore-e-avvisi).

---

{% include-markdown "signature-core.md" %}
