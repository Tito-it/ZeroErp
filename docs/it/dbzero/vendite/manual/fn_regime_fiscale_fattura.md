## 📘 Documentazione Concettuale – Funzione `vendite.fn_regime_fiscale_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — l'intestazione congelata, che porta il regime
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — il regime di oggi dell'azienda
>
> Approfondimento funzioni:
>
> * [script.fn_regime_fiscale_documento](/dbzero/script/funzioni/fn_regime_fiscale_documento) — la regola: il congelato se c'è, altrimenti quello di oggi
> * [vendite.fn_esigibilita_iva_fattura](/dbzero/vendite/funzioni/fn_esigibilita_iva_fattura) — l'esigibilità delle righe
> * [vendite.fn_annotazioni_fattura](/dbzero/vendite/funzioni/fn_annotazioni_fattura) — le annotazioni in stampa

---

### 🎯 Scopo Principale

Dice il **regime fiscale di una fattura**: quello congelato nella fotografia dell'intestazione se c'è, altrimenti quello di oggi dell'azienda
che emette.

---

### ⭐ Una sede per due lettori

L'esigibilità delle righe e le annotazioni in stampa leggono il regime da qui. Così l'annotazione non può guardare un regime diverso da quello
con cui le righe sono state calcolate.

---

### Vuoto vuol dire «non noto», e non è un errore

Per una fattura inesistente, o fuori dal perimetro di chi legge, la risposta è vuota. La funzione non rifiuta nemmeno un parametro sbagliato: la
chiama anche il trigger di riga, con l'id di una chiave esterna. Il controllo sul parametro sta sul punto d'ingresso,
`vendite.fn_annotazioni_fattura`.

---

### Test

* `db/pgtap/vendite/test-annotazioni-fattura-v1.sql` — il regime congelato e quello di oggi.

---

### Note di migrazione

* 2026-10-02 — nasce per unire i due lettori (brief-db-esigibilita-iva-per-cassa-emittente).

---

{% include-markdown "signature-core.md" %}
