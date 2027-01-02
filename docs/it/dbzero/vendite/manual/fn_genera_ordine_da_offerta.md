## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_ordine_da_offerta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta accettata
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine generato
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — le sue righe, con la provenienza dall'eccezione
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe che l'ordine riceve
> * [vendite.fn_offerta_documenti_vivi](/dbzero/vendite/funzioni/fn_offerta_documenti_vivi) — se l'offerta è già stata trasformata
> * [script.fn_check_righe_offerta_in_ordine](/dbzero/script/funzioni/fn_check_righe_offerta_in_ordine) — se le righe possono stare in un ordine
> * [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init) — i componenti dei kit
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — le note di riga
> * [vendite.fn_push_offerta_a_contratto](/dbzero/vendite/funzioni/fn_push_offerta_a_contratto) — il verbo gemello, che genera il contratto
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — l'ordine come alternativa al contratto
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine e il suo ciclo

---

### 🎯 Scopo Principale

Genera un ordine in bozza da un'offerta commerciale accettata, con le righe e i prezzi dell'offerta, e ne restituisce l'id.

È la strada della vendita una volta sola: l'offerta si consegna invece di diventare un contratto. È tutto in una transazione.

---

### Un'offerta genera al più un documento vivo

* **Solo da un'offerta accettata** (`E_ORD_ORIGINE_NON_CONVERTIBILE`).
* **Ordine e contratto sono alternativi.** Se c'è già un ordine vivo, o un contratto vivo, il verbo si ferma; l'errore porta il documento che occupa il posto. Un documento annullato
  non conta.
* ⭐ **I due verbi si mettono in fila sull'offerta**: la bloccano prima di cercarne i documenti. Se due operatori generano insieme, il secondo aspetta e vede il documento del primo.

---

### Le righe si giudicano prima di scrivere

Il verbo chiede se ogni riga può stare in un ordine, con lo **stesso** controllo che spegne il pulsante «Genera ordine» (`E_DOC_RIGA_NON_AMMESSA`). I controlli sulle righe dell'ordine restano
come rete.

---

### Che cosa passa all'ordine

* **Testata**: cliente, azienda e valuta dell'offerta. Numero, data e stato li mette l'ordine.
* **Indirizzo**: quello predefinito dall'anagrafica del cliente, come per ogni ordine nuovo. Gli indirizzi scelti sull'offerta **non** passano.
* **Righe**: il listino dell'offerta con la variazione globale e le eccezioni già applicate, nell'ordine in cui l'offerta le espande. Gli articoli esclusi non ci sono. Una riga che l'offerta non
  tocca ha quantità uno.
* **Prezzi**: quelli dell'offerta, ciascuno con la sua provenienza.
* **Note di riga**: quelle delle eccezioni, col loro flag di stampa. Quelle di testata restano all'offerta.

Testata e righe dichiarano di nascere dall'offerta; ogni riga dice anche da quale eccezione, tranne quelle che vengono solo dal listino.

---

### Il kit prende il prezzo dai suoi componenti

La riga di un kit nasce a zero, e il suo prezzo è la somma dei componenti che si scrivono subito dopo. I componenti vengono dalla distinta in vigore alla data dell'ordine, coi prezzi dell'offerta.

---

### ⚠️ Che cosa oggi non copre

* **Le scelte sugli opzionali di un kit si perdono.** All'ordine passano solo i componenti accesi e con un prezzo diverso da zero; gli altri si riscrivono da capo, **accesi e al prezzo di
  listino**. Un opzionale che l'offerta aveva spento torna, e uno regalato si paga: il kit costa più di quanto il cliente ha accettato, senza un avviso. Se il listino non ha un prezzo per
  quel componente la generazione si ferma con un errore, mentre il pulsante era acceso (OC-2). Il contratto non ha il difetto, perché copia i componenti uno per uno.

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | l'offerta non è indicata |
| `E_OFFERTA_NON_TROVATA` | l'offerta non c'è, o è fuori perimetro |
| `E_ORD_ORIGINE_NON_CONVERTIBILE` | l'offerta non è accettata |
| `E_ORD_OFFERTA_GIA_CONVERTITA` | l'offerta ha già un ordine vivo |
| `E_OFFERTA_CONTRATTO_GIA_GENERATO` | l'offerta ha già un contratto vivo |
| `E_DOC_RIGA_NON_AMMESSA` | una riga non può stare in un ordine |

Passano col loro codice anche i rifiuti delle regole dell'ordine.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-offerta-ordine-v1.sql` — righe, kit e provenienza del prezzo.
* `db/pgtap/vendite/offerte_commerciali/test-push-offerta-lucchetti-v1.sql` — i due verbi in fila sull'offerta.
* `db/pgtap/vendite/offerte_commerciali/test-righe-ammesse-ai-passi-e-annullo-v1.sql` — le righe che l'ordine non ammette.
* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — le note di riga.
* `db/pgtap/vendite/test-sorgente-testate-ordini-contratti-v1.sql` e `test-sorgente-righe-vendita-v1.sql` — la provenienza.

---

### Note di migrazione

* 2026-10-21 — nasce: prima l'ordine lo componeva il backend, un passo alla volta (brief-db-offerta-emissione-ed-erogazione).
* 2026-11-06 — la testata scrive la provenienza nel modello comune (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
