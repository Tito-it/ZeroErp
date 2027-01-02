## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_lotto_fatture_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — la riga della fattura nel lotto
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture che seguono il lotto
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — le correzioni aperte
>
> Approfondimento funzioni:
>
> * [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato) — il verbo che cambia lo stato di una fattura
> * [vendite.fn_chiudi_correzione_fattura](/dbzero/vendite/funzioni/fn_chiudi_correzione_fattura) — riporta avanti la fattura corretta
> * [vendite.fn_guard_lotto_fatture_stato_coerente](/dbzero/vendite/funzioni/fn_guard_lotto_fatture_stato_coerente) — il presidio che rifiuta un lotto disallineato
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — lo stato documentale della fattura

---

### 🎯 Scopo Principale

Porta le fatture di un lotto allo stato fiscale del lotto, o a quello indicato, e aggiorna le loro righe nel lotto.

⭐ Chi muove un lotto la chiama nella stessa transazione: a fine transazione un lotto con le fatture rimaste altrove
viene rifiutato.

---

### Le fatture passano dal loro verbo

Lo stato di una fattura non si scrive con un aggiornamento diretto: la funzione chiama
`vendite.fn_fattura_proietta_stato` una fattura per volta, nell'ordine degli identificativi. Così ogni passaggio lo
giudicano le regole della fattura. Il lotto resta bloccato mentre la funzione lavora.

---

### Chi resta fermo

* **La fattura critica**: è in errore, e avanzerebbe un documento sbagliato.
* **La fattura con una correzione aperta**: la riporta avanti la chiusura della correzione.

Il resto del lotto prosegue. Sono le stesse eccezioni che l'invariante fra lotto e fatture ammette.

---

### La riga nel lotto si riscrive per tutte

Ogni fattura del lotto, anche quella rimasta ferma, aggiorna la copia del proprio stato fiscale **vero** e lo stato
d'esecuzione: `ERRORE` se è critica, `COMPLETED` altrimenti.

---

### Il lotto giornaliero inviato si chiude

Quando lo stato d'arrivo è `INVIATA` e il lotto è giornaliero, lo stato operativo del lotto diventa `CHIUSO`. Il lotto
massivo non si chiude da qui.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto non indicato o non positivo, o stato indicato non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o chi chiama non lo vede.
* Dal verbo della fattura, se un passaggio non è ammesso.

---

### Test

* `db/pgtap/vendite/test-sync-lotto-fatture-stato.sql` — la fattura sana e quella critica, e le loro righe nel lotto.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la fattura in correzione resta ferma.
* `db/pgtap/vendite/test-guard-lotto-fatture-stato-coerente.sql` — dopo il riallineamento il presidio non rifiuta.

---

### Note di migrazione

* 2026-10-27 — le fatture seguono il lotto dal verbo della fattura, non più con un aggiornamento in blocco
  (brief-modello-documento-vendita §15).

---

{% include-markdown "signature-core.md" %}
