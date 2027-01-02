## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ddt_guard_cliente_sorgente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_vincoli_cliente](/dbzero/vendite/funzioni/fn_ddt_vincoli_cliente) — la regola: da dove viene il cliente della bolla
> * [vendite.trgfn_ddt_normalize](/dbzero/vendite/funzioni/trgfn_ddt_normalize) — eredita il cliente dall'ordine, prima di questo guard
> * [vendite.trgfn_ordini_ful_guard_consistenza](/dbzero/vendite/funzioni/trgfn_ordini_ful_guard_consistenza) — la stessa regola sulla riga che evade un ordine
> * [vendite.trgfn_resi_guard_cliente_ddt](/dbzero/vendite/funzioni/trgfn_resi_guard_cliente_ddt) — la stessa regola sul reso
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il documento d'origine esiste
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — cliente e destinatario

---

### 🎯 Scopo Principale

Una bolla ha il cliente del documento da cui nasce: il guard rifiuta quella che ne dichiara un altro.

---

### ⭐ Perché

Ordine, bolla, reso e fattura sono anelli di una catena. Se due anelli parlano di clienti diversi, la merce di uno finisce nella fattura di un altro. Il cliente, qui, è il **billing account**: la fornitura precisa.

---

### La regola

* La bolla da un **ordine** ha il cliente dell'ordine.
* La bolla da un **reso** ha il cliente del reso, anche quando è vuoto.
* La bolla che **evade già righe d'ordine** non cambia più cliente, nemmeno in bozza: quelle righe sono di quel cliente.

La regola la dice `vendite.fn_ddt_vincoli_cliente`, la stessa da cui il form spegne il campo; qui si solleva soltanto. Gira quando la bolla nasce e quando cambiano il suo cliente o il documento d'origine.

Una bolla che nasce da un documento di un altro tipo resta fuori.

---

### ⚠️ Un documento d'origine che non si trova è un errore

Il guard legge ordine e reso con i permessi di chi scrive. Un documento dichiarato e non trovato ferma la bolla (`E_DOC_SORGENTE_NON_TROVATA`): uno che non esiste e uno di un'altra azienda rispondono allo stesso modo.

Se passasse come «niente da confrontare», la bolla di un'azienda potrebbe dichiarare come origine l'ordine di un'altra, con un cliente proprio. Il controllo fra azienda e cliente non lo vedrebbe, perché confronta la bolla col **suo**
cliente, non col documento d'origine.

Non è un doppione del guard della provenienza. Quello parla quando si scrive l'origine; questo anche quando cambia il solo cliente.

---

### Codici errore

* `E_DOC_CLIENTE_DIVERSO_DA_SORGENTE` — il cliente non è quello del documento d'origine, o cambia su una bolla che evade ordini.
* `E_DOC_SORGENTE_NON_TROVATA` — il documento d'origine non esiste, o non è visibile.

---

### Test

* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — la bolla che eredita, quella di un altro cliente, quella che evade ordini, l'ordine che non c'è e quello di un'altra azienda.

---

### Note di migrazione

* 2026-10-10 — il documento non trovato diventa un errore; prima passava (brief-db-esecutivi-ba-coppia).
* 2026-10-11 — la regola passa in una funzione letta anche dal form (brief-db-testata-dopo-emissione).

---

{% include-markdown "signature-core.md" %}
