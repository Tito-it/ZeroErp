## 📘 Documentazione Concettuale – Funzione `script.fn_resolve_controparte_ba_id`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto del cliente, la risposta
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) e [vendite.ordini](/dbzero/vendite/tabelle/ordini) — le testate che portano il conto in colonna
>
> Approfondimento funzioni:
>
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — la domanda di permesso, che la policy fa col conto ricevuto da qui
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — i conti che la veste cliente vede
> * [script.fn_scope_note_cliente_perimetro](/dbzero/script/funzioni/fn_scope_note_cliente_perimetro) — il perimetro delle note, che la chiama col modo della testata
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la gemella dal lato dell'azienda: di quale emittente è una riga
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — il perimetro della veste cliente
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls) — il perimetro calcolato una volta per istruzione

---

### 🎯 Scopo Principale

Dice di quale billing account è una riga del cliente che non porta il conto in colonna: dato un modo e una chiave, restituisce
l'id del conto, oppure niente se la chiave non porta a nessun conto.

È la metà «di fatto» del perimetro della veste cliente. La policy chiede qui *di quale conto è questa riga* e poi chiede a
`script.fn_scope_ba_perimetro` *se quel conto sta fra quelli che il cliente vede*. Le due domande restano separate, come dal lato
dell'azienda fanno `script.fn_resolve_emittente_fiscale_id` e `script.fn_scope_ef_perimetro`.

---

### I modi: la riga e la sua testata

Ogni modo dice da dove parte la chiave e quale testata porta il conto:

| Modo | La chiave è | Il conto è quello |
| --- | --- | --- |
| `fattura` | una fattura | della fattura |
| `fattura_sdi` | un invio allo SDI | della fattura a cui l'invio appartiene |
| `ordine` | un ordine | dell'ordine |
| `ordine_riga` | una riga d'ordine | dell'ordine della riga |

Le tabelle che portano già il conto in colonna (la fattura, l'ordine, il cliente) non passano di qui: la loro policy dà la
colonna direttamente a `script.fn_scope_ba_perimetro`. Passano di qui le figlie delle fatture e degli ordini (righe, scadenze,
riepiloghi IVA, indirizzi, invii SDI, note, i movimenti dei pagamenti) e il perimetro delle note del cliente.

Il canale da cui è nato il documento (pannello o negozio online) non conta: il perimetro della veste cliente è sui conti, e due
ordini dello stesso conto rispondono allo stesso modo.

---

### ⛔ Un modo sconosciuto è un errore, non un «nessun conto»

Una chiave vuota, o che non porta a nessuna riga, risponde niente: la policy allora non lascia vedere la riga. Un **modo** che
non esiste invece solleva `E_PARAMETRO_INVALIDO`. Se rispondesse niente, un errore di battitura nel testo di una policy la
chiuderebbe in silenzio, e nessuno se ne accorgerebbe fino al primo cliente che non vede le sue fatture.

---

### ⭐ Perché legge fuori dalla row security

Le strade passano da tabelle sotto RLS (la fattura, l'ordine). Lette dalla policy di una figlia con i permessi di chi chiede,
rieseguirebbero per ogni riga la policy della testata. La funzione gira quindi coi permessi del proprietario, con un
`search_path` bloccato, e risponde solo alla domanda di fatto: il permesso resta tutto nella policy che la chiama.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — il modo non è uno dei quattro ammessi.

---

### Test

* `db/pgtap/script/test-fn-resolve-controparte-ba-id-v1.sql` — il conto per ogni modo, l'ordine nato dal negozio che dà lo
  stesso conto, la chiave vuota o inesistente che risponde niente, il modo sconosciuto che solleva.
* `db/pgtap/rls/test-rls-cliente-perimetro-ordini-v1.sql` — il perimetro della veste cliente sugli ordini e sulle loro figlie.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma delle policy che la usano.

---

### Note di migrazione

* 2026-12-04 — prende il posto di `script.fn_resolve_controparte_sr_id`, che rispondeva col soggetto-ruolo del cliente: il
  perimetro della veste cliente è passato dal soggetto ai conti. Con lei sono usciti i modi del soggetto e del negozio online.

---

{% include-markdown "signature-core.md" %}
