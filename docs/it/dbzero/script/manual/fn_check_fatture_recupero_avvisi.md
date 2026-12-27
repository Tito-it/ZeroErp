## 📘 Documentazione Concettuale – Funzione `script.fn_check_fatture_recupero_avvisi`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati_eventi](/dbzero/documenti/tabelle/documenti_generati_eventi) — la storia di un PDF
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro del plafond
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — la chiama e riporta gli avvisi
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — ciò che invece ferma
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Dice che cosa l'operatore deve sapere prima di confermare il recupero di un gruppo di fatture. Questa funzione non
ferma niente. ⚠️ Con il primo avviso, però, il verbo `vendite.fn_recupera_numeri_fatture` pretende una dichiarazione.

---

### I due avvisi

1. **Il PDF è già uscito** (`PDF_USCITO`). Il documento di una fattura è stato scaricato, oppure spedito per posta
   elettronica con esito buono. Qualcuno può averlo in mano col numero che si sta per liberare. Un invio fallito non
   conta. Non conta nemmeno l'uscita precedente a un recupero della stessa fattura, letta dalla sua traccia
   (`vendite.recuperi_numeri_fatture`): portava un numero già liberato. Una stampa superata solo da una correzione
   conta, perché porta ancora il numero della fattura.
2. **Il plafond resterebbe sopra il tetto** (`PLAFOND_SOPRA_IL_TETTO`). Il recupero toglie i movimenti di plafond
   delle fatture del gruppo, consumi e restituzioni. Se fra questi c'è la restituzione di una nota di credito,
   l'utilizzato risale: l'avviso scatta quando, tolti i movimenti, supererebbe il plafond del titolo. Un titolo senza
   plafond non dà avviso.

---

### La forma

Un elenco, vuoto se non c'è niente da dire. Ogni avviso ha un codice (`avviso`), una chiave per la traduzione
(`avviso_key`), un conteggio e il dettaglio: le fatture per il primo, i titoli con l'utilizzato di oggi e di dopo
per il secondo.

Un avviso non ha un codice d'errore, perché non si solleva mai.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — l'invio per posta fallito non avvisa, il PDF scaricato sì, e non
  diventa un motivo.
* `vendite/test-recupera-numeri-fatture-v1.sql` — l'uscita di prima di un recupero non conta, quella di dopo sì, e così
  quella di una stampa superata da una correzione.

⚠️ L'avviso sul plafond non ha ancora un caso costruito: manca la fixture di un titolo coi suoi movimenti.

---

### Note di migrazione

* 2026-12-23 — nasce, con la domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
