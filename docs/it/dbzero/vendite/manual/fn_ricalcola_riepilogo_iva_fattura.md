## 📘 Documentazione Concettuale – Funzione `vendite.fn_ricalcola_riepilogo_iva_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe che riallinea e aggrega
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — i riepiloghi che riscrive
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — la soglia del congelamento
>
> Approfondimento funzioni:
>
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — esigibilità e scissione di una riga
> * [config.fn_get_aliquota_iva](/dbzero/config/funzioni/fn_get_aliquota_iva) — l'aliquota, con l'eccezione per stato
> * [vendite.fn_ricalcola_riepiloghi_iva_lotto](/dbzero/vendite/funzioni/fn_ricalcola_riepiloghi_iva_lotto) — la stessa cosa per un lotto
> * [vendite.trgfn_fatture_guard_stato](/dbzero/vendite/funzioni/trgfn_fatture_guard_stato) — il cancello che ferma una riga senza codice IVA

---

### 🎯 Scopo Principale

Ricostruisce i riepiloghi IVA di una fattura dalle sue righe: cancella quelli che ci sono e li riscrive. Risponde con quante righe di
riepilogo ha tolto e quante ne ha scritte.

---

### Solo un documento ancora vivo

La soglia è un dato, `config.stati_doc_fiscale.congela_fiscale`, e non una lista di stati scritta nella funzione: una lista e una
colonna sono due verità sullo stesso fatto, e divergono in silenzio al primo stato nuovo.

⛔ **Nel dubbio non si ricalcola**: una fattura senza stato, o con uno stato che non si risolve, è rifiutata.

---

### ⭐ Prima di aggregare, le righe si riallineano

La riga deriva il suo trattamento IVA quando viene scritta. Dopo possono cambiare l'aliquota a catalogo, il regime dell'emittente, la
scissione o la partita IVA del cliente. La funzione rimette quindi sulle righe:

* **l'aliquota** che vale adesso;
* **esigibilità e scissione**, col regime che la testata stampa: quello congelato nell'intestazione, se c'è.

Su un documento che può ancora cambiare, la risposta giusta è la configurazione corrente: è la stessa regola del trigger di riga. Lo
snapshot diventa una fotografia quando il documento **smette di essere scritto**, non perché qualcuno smette di leggerlo.

Il passo della pipeline che la chiama, nella fase EMESSA, è l'ultimo prima del congelamento: lascia righe e testata sullo stesso regime.

Si toccano solo le righe che cambiano davvero.

---

### Il calcolo

Le righe si raggruppano per codice IVA, natura, esigibilità e scissione. Per ogni gruppo l'imponibile è la somma delle righe a due
decimali, e l'imposta si calcola **su quell'imponibile già arrotondato**, a due decimali. Ciò che l'imponibile ha perso nell'arrotondamento
resta scritto accanto.

L'aliquota dipende dal codice IVA e dallo stato dell'emittente, con l'eventuale eccezione, e si scrive **anche sul riepilogo**: chi
ristampa il documento non deve ricalcolarla.

---

### ⭐ Una riga senza codice IVA non rompe il riepilogo

Entra nel riepilogo della bozza con l'aliquota vuota e l'imposta a zero. La fattura però **non si emette**: la ferma il guard di
transizione, con `E_FATTURA_RIGA_IVA_MANCANTE` e la riga nel messaggio.

⛔ La tolleranza esiste solo insieme al cancello: da sola sarebbe uno zero muto su un documento fiscale.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — id mancante o non positivo; e anche **documento congelato**. ⚠️ Il secondo sarebbe un conflitto di stato e non
  un parametro sbagliato: chi legge il codice non distingue i due casi, il messaggio sì.
* `E_FATTURA_NON_TROVATA` — la fattura non c'è, o è fuori dal perimetro.
* `E_VALORE_MANCANTE` — la fattura non ha uno stato.

---

### Test

* `db/pgtap/vendite/test-ricalcola-riepiloghi-iva.sql` — l'imposta, l'eccezione di stato, la riesecuzione.
* `db/pgtap/vendite/test-esigibilita-iva-per-cassa-v1.sql` — il riallineamento di esigibilità e scissione.
* `db/pgtap/vendite/test-fattura-cancello-iva-v1.sql` — la riga senza codice IVA.
* `db/pgtap/config/test-stati-doc-fiscale-congela-fiscale.sql` — la soglia.

---

### Note di migrazione

* 2026-08-29 — la soglia si legge da `congela_fiscale`; il riepilogo porta la sua aliquota, e le righe si riallineano prima di essere
  aggregate.
* 2026-10-01 — si riallineano anche esigibilità e scissione (brief-db-esigibilita-iva-per-cassa-emittente).
* 2026-10-22 — la riga senza codice IVA entra nel riepilogo; prima fermava il ricalcolo con un errore tecnico.

---

{% include-markdown "signature-core.md" %}
