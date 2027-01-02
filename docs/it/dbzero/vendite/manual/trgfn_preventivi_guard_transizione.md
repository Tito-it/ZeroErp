## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_guard_transizione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
> * [config.transizioni_stati_preventivi](/dbzero/config/tabelle/transizioni_stati_preventivi) — la matrice dei passaggi
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — quale stato è l'emissione, quale l'accettazione
>
> Approfondimento funzioni:
>
> * [script.fn_check_preventivo_emettibile](/dbzero/script/funzioni/fn_check_preventivo_emettibile) — i motivi che impediscono di emettere
> * [script.fn_check_preventivo_accettabile](/dbzero/script/funzioni/fn_check_preventivo_accettabile) — i motivi che impediscono di accettare
> * [vendite.trgfn_preventivi_guard_annullamento](/dbzero/vendite/funzioni/trgfn_preventivi_guard_annullamento) — l'annullo, che parla prima
> * [vendite.fn_cambia_stato_preventivo](/dbzero/vendite/funzioni/fn_cambia_stato_preventivo) — il verbo di stato
> * [vendite.trgfn_ordini_guard_transizione](/dbzero/vendite/funzioni/trgfn_ordini_guard_transizione) — il gemello dell'ordine
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — stati e passaggi
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — emissione e passaggi, comuni ai documenti

---

### 🎯 Scopo Principale

Giudica ogni cambio di stato di un preventivo: il passaggio deve essere nella matrice, e verso l'emissione e l'accettazione devono valere le
loro condizioni.

Vale per ogni strada: un verbo, un processo, qualunque altro scrittore.

---

### Il passaggio deve essere nella matrice

La coppia stato di partenza e stato di arrivo deve esserci in `config.transizioni_stati_preventivi`, attiva. Il grafo non è scritto nella
funzione: è la **stessa** matrice da cui la capability propone i pulsanti. Così l'interfaccia non può proporre ciò che il database rifiuta,
né il contrario.

---

### Per emettere

* almeno una riga attiva. Conta la presenza: un preventivo a totale zero si emette;
* nessuna riga con un prezzo e senza aliquota IVA;
* nessun prezzo in attesa o rifiutato, su righe e componenti attivi;
* gli indirizzi sono del cliente del preventivo;
* la validità non è già finita.

---

### Per accettare

* la validità non è finita, anche se il giro notturno delle scadenze non è ancora passato;
* nessun prezzo in attesa o rifiutato. Un preventivo accettato è un impegno verso il cliente, e non si prende con un prezzo che nessuno ha
  autorizzato.

---

### ⭐ Le condizioni stanno sulla destinazione

Emissione e accettazione si riconoscono dalla marca nel vocabolario, non dal codice dello stato né da una coppia di stati. Una strada nuova
verso quello stato nasce già coperta, e spostare la marca sposta la regola con lei.

I motivi li elencano le stesse funzioni che spengono «Emetti» e «Accetta» nella capability: pulsante e guard non possono dissentire.
L'annullo non chiede niente di tutto questo: un preventivo con un prezzo rifiutato si può sempre annullare.

---

### ⚠️ Che cosa non fa, per scelta

Non dice se l'annullo si può fare: verifica solo che la strada **esista**. Che sia percorribile lo dice
`vendite.trgfn_preventivi_guard_annullamento`.

---

### ⚠️ Chi parla per primo

I trigger della tabella scattano in ordine di nome: prima il guard dell'annullo, poi questo. Un annullo vietato si ferma là, e qui non
arriva. Un test che aspetta l'errore della transizione va costruito su un caso che l'altro guard lascia passare.

---

### ⚠️ Che cosa oggi non copre

* **Non guarda se la revisione è superata.** Un preventivo emesso si accetta anche quando dello stesso numero esiste già una revisione più
  recente e viva (PR-4).
* **Una riga con quantità negativa e senza aliquota non ferma l'emissione.** Il controllo dell'aliquota guarda le stesse righe del riepilogo
  IVA, cioè quelle con quantità maggiore di zero (PR-1).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PREV_TRANSIZIONE_NON_AMMESSA` | il passaggio non è nella matrice, o è spento |
| `E_PREV_NESSUNA_RIGA_ATTIVA` | si emette senza righe attive |
| `E_PREV_RIGA_IVA_MANCANTE` | si emette con una riga che ha un prezzo e non ha l'aliquota |
| `E_PREV_EMISSIONE_VALIDITA_SCADUTA` | si emette con la validità già finita |
| `E_PREV_VALIDITA_SCADUTA` | si accetta con la validità finita |
| `E_DOC_PREZZO_PENDENTE` | si emette o si accetta con un prezzo in attesa |
| `E_DOC_PREZZO_RIFIUTATO` | si emette o si accetta con un prezzo rifiutato |

Il motivo sugli indirizzi è nella pagina di `script.fn_check_indirizzi_documento_cliente`. Se i motivi sono più d'uno la frase dice il
primo, e l'elenco intero sta nel contesto dell'errore.

---

### Test

* `db/pgtap/vendite/test-preventivi-guard-transizione-v1.sql` — la matrice, e la regola sulle righe che sta nel guard.
* `db/pgtap/vendite/test-preventivi-guard-emissione-iva.sql` — la riga senza aliquota.
* `db/pgtap/vendite/test-preventivo-scadenza-v1.sql` — la validità finita.
* `db/pgtap/script/test-fn-check-prezzi-autorizzati-v1.sql`, `db/pgtap/vendite/test-preventivi-approvazione-prezzo.sql` — i prezzi.
* `db/pgtap/vendite/test-preventivo-stati-dal-vocabolario-v1.sql` — la marca spostata nel vocabolario.

---

### Note di migrazione

* 2026-09-24 — assorbe il trigger che guardava i prezzi da approvare, ritirato col suo codice `E_PREVENTIVO_RIGHE_PRICING_PENDENTI`. Quello
  fermava solo l'accettazione, lasciava passare il prezzo rifiutato e contava anche righe e componenti spenti.
* 2026-10-25 — la regola «almeno una riga attiva» entra qui: prima stava nel verbo, e una scrittura diretta la aggirava.

---

{% include-markdown "signature-core.md" %}
