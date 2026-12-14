## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_lotti_guard_emittente`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_lotti](/dbzero/pagamenti/tabelle/vendite_contabili_lotti) — dove è montato
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, un lato del legame
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto di fatturazione, l'altro lato
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — chi scrive il legame quando riceve un lotto
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la distinta del fondo, legata al lotto della fattura figlia
> * [pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione) — l'altro guard del legame

---

### 🎯 Scopo Principale

Un legame fra distinta contabile e lotto di fatturazione unisce due oggetti della **stessa
azienda**. Il guard scatta alla nascita del legame e quando ne cambia la distinta o il lotto, e
rifiuta un legame fra due aziende diverse.

Il legame dice che gli incassi della distinta vengono da quel lotto: fra due aziende non è
vero.

---

### ⭐ L'unico presidio dell'azienda del legame

Il legame lo scrivono solo funzioni del proprietario (il building block della nascita e il
sync del fondo): l'applicazione legge la tabella e non la scrive. Il proprietario non è
filtrato dalla row security, quindi nessuna policy nasconde un lotto di un'altra azienda a chi
scrive il legame, e la chiave esterna verso il lotto non guarda l'azienda. Il guard è l'unico
punto che lo controlla.

Legge l'azienda del lotto e quella della distinta per id, e le confronta. Un lotto o una
distinta che non esistono li rifiuta prima il trigger dei padri.

Il trigger è `trg_vendite_contabili_lotti_a10_guard_emittente_ins_upd`, su `INSERT` e su
`UPDATE OF lotto_id, contabile_id`.

---

### Codici errore

* `E_CONTABILE_LOTTO_ALTRA_AZIENDA` — il lotto e la distinta sono di due aziende diverse.
  Classe tecnica: nessun gesto dell'operatore scrive un legame. La frase nomina la distinta e
  il lotto; il contesto dell'errore porta le due aziende.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — il legame di una distinta col lotto di
  un'altra azienda.

---

### Note di migrazione

* 2026-12-14 — nasce, quando la tabella diventa di sola lettura per l'applicazione. Fino ad
  allora la distinta di un'azienda si legava anche al lotto di un'altra.

---

{% include-markdown "signature-core.md" %}
