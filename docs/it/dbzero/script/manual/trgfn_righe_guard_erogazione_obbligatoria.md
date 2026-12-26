## 📘 Documentazione Concettuale – Trigger function `script.trgfn_righe_guard_erogazione_obbligatoria`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — una delle due tabelle su cui è montato
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'altra
>
> Approfondimento funzioni:
>
> * [script.trgfn_righe_default_erogazione_da_articolo](/dbzero/script/funzioni/trgfn_righe_default_erogazione_da_articolo) — gira prima: la riga vuota eredita l'erogazione dall'articolo
> * [script.trgfn_righe_guard_esclusione_senza_dati](/dbzero/script/funzioni/trgfn_righe_guard_esclusione_senza_dati) — sull'esclusione l'erogazione è vuota
> * [vendite.fn_list_contratti_da_pushare](/dbzero/vendite/funzioni/fn_list_contratti_da_pushare) — chi legge l'erogazione a valle
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — come il contratto si addebita: una tantum e canoni

---

### 🎯 Scopo Principale

Rifiuta una riga di contratto o di offerta che si fattura senza dire come si eroga. Si fattura ogni riga che non è un'esclusione: l'adesione, il prezzo forzato e l'articolo aggiunto.

La fattura deve sapere se contare la riga come canone, una tantum, a ore o a consumo: senza
l'erogazione il sistema dovrebbe indovinarlo. L'esclusione non si fattura, e lì l'erogazione è
vuota come gli altri dati di vendita.

---

### Che cosa rifiuta

Un inserimento, o un aggiornamento dell'erogazione o del tipo di riga, che lascia vuota
l'erogazione su una riga che non è `ESCLUSIONE` → `E_RIGA_EROGAZIONE_OBBLIGATORIA`, sul campo
`tipo_erogazione`.

* La regola è scritta come «tutto tranne l'esclusione», non come elenco dei tipi: un tipo di
  riga aggiunto domani nasce vincolato.
* Gira dopo i default: una riga che arriva senza erogazione la eredita prima dall'articolo, e
  il guard parla solo quando nemmeno l'articolo la dice.
* Dietro il guard ci sono i vincoli `chk_contrighe_erogazione_per_tipo_eccezione` e
  `chk_offerte_eccezioni_erogazione_per_tipo_eccezione`, con la stessa regola: il guard parla
  prima e dice quale campo correggere, il vincolo copre le strade che il trigger non percorre.

---

### Una sola regola ai due capi

Una funzione sola per le due tabelle gemelle: l'offerta passa la sua erogazione al contratto,
e la regola deve essere la stessa ai due capi. L'argomento del trigger è la colonna del
documento padre (`contratto_id`, `offerta_id`), che entra solo nel contesto dell'errore.

Non c'è una `fn_check_*`: la regola non spegne un pulsante, segnala un campo mancante in un
form. Gli obblighi della periodicità e della quantità per fonte hanno guard fatti allo stesso
modo, ognuno col suo predicato, il suo codice e il suo campo.

---

### Codici errore

* `E_RIGA_EROGAZIONE_OBBLIGATORIA` — la riga si fattura e non ha erogazione. Campo
  `tipo_erogazione`; il contesto porta la riga, il documento padre, l'articolo e il tipo di
  riga.

---

### Test

* `db/pgtap/vendite/test-righe-erogazione-obbligatoria-v1.sql` — i vincoli e il montaggio
  sulle due tabelle; la riga senza erogazione che la eredita dall'articolo, l'esclusione che
  passa senza, l'aggiornamento che la toglie rifiutato col codice e col campo.

---

### Note di migrazione

* 2026-10-04 — nasce, insieme alla regola che l'esclusione non porta dati di vendita.

---

{% include-markdown "signature-core.md" %}
