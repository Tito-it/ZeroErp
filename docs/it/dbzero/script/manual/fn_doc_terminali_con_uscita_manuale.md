## 📘 Documentazione Concettuale – Funzione `script.fn_doc_terminali_con_uscita_manuale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — un vocabolario che dichiara `terminale`
> * [config.stati_doc_reso](/dbzero/config/tabelle/stati_doc_reso) — un vocabolario che dichiara `terminale`
>
> Approfondimento funzioni:
>
> * [script.trgfn_doc_terminale_senza_uscita_manuale](/dbzero/script/funzioni/trgfn_doc_terminale_senza_uscita_manuale) — il trigger che fa rispettare la regola con questa lettura
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — dove stanno vocabolario e matrice di una testata
>
> Guide:
>
> * [Il modello del documento di vendita — stati e passaggi](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — il vocabolario e la matrice

---

### 🎯 Scopo Principale

Restituisce gli stati terminali di un documento da cui la matrice fa ancora uscire un passaggio a mano, ciascuno con la sua destinazione: nessuna riga vuol dire che la configurazione rispetta la regola del terminale.

---

### Che cosa vuol dire `terminale`

Uno stato è terminale quando da lì non esce nessun passaggio a mano: l'operatore non ha più niente da fare sul documento. Il sistema può ancora spostarlo con un passaggio di processo, come la revisione annullata che riporta emessa l'offerta precedente. Per questo chi legge `terminale` lo rilegge ogni volta, e non lo copia.

È un'implicazione, non un'equivalenza: uno stato senza uscite a mano può non essere terminale. L'ordine parzialmente evaso, per esempio, non ha pulsanti di stato, ma restano le bolle da fare.

---

### Come si conta un'uscita

* A mano vuol dire una riga della matrice dichiarata manuale; un passaggio di processo non conta.
* Una riga spenta della matrice non è un'uscita.
* Il filtro della mappa vale anche qui: in una matrice condivisa contano solo le righe del documento.

La usa il trigger differito montato sui vocabolari che hanno la colonna e sulle loro matrici: giudica la configurazione a transazione finita, quindi l'ordine in cui si scrivono vocabolario e matrice non conta.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — la tabella non è nella mappa, o il suo vocabolario non ha la colonna `terminale`.

---

### Test

* `db/pgtap/config/test-terminale-senza-uscita-manuale-v1.sql` — i casi costruiti sulla matrice del reso (un passaggio a mano da uno stato terminale, lo stesso di processo, spento e riacceso), la configurazione vera dei documenti che hanno la colonna, e un'offerta superata che torna emessa quando la sua revisione si annulla.

---

### Note di migrazione

* 2026-11-13 — nasce con la colonna `terminale` sui vocabolari degli stati.

---

{% include-markdown "signature-core.md" %}
