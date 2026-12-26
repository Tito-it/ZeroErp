## 📘 Documentazione Concettuale – Funzione `script.fn_doc_stato_modello`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_doc_passaggio](/dbzero/script/funzioni/fn_doc_passaggio) — la riga del passaggio, letta dalla matrice che dice la mappa
> * [script.fn_doc_scrivi_stato](/dbzero/script/funzioni/fn_doc_scrivi_stato) — la scrittura dello stato, nella colonna che dice la mappa
> * [script.fn_stato_per_colonna_id](/dbzero/script/funzioni/fn_stato_per_colonna_id) — gli stati con un significato, letti dal vocabolario che dice la mappa
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) — una seconda mappa, per codice della sorgente
>
> Guide:
>
> * [Il modello del documento di vendita — stati e passaggi](/guide/modello-documento-di-vendita#4-stati-e-passaggi-il-vocabolario-e-la-matrice) — il vocabolario e la matrice

---

### 🎯 Scopo Principale

È la mappa dei documenti: per una testata dice quale colonna porta lo stato, qual è il vocabolario degli stati e quale matrice ne elenca i passaggi.

Nessuna riga: la tabella non è un documento con una matrice.

---

### Che cosa dice la mappa

* La colonna della testata che porta lo stato, e il vocabolario degli stati.
* La matrice dei passaggi, con i nomi delle sue colonne «da», «a» e «passaggio vivo»: le matrici non li chiamano tutte allo stesso modo.
* Un filtro in più per la fattura e il lotto di fatturazione, che condividono la stessa matrice e ne leggono ciascuno la sua parte.

Ci sono i documenti di vendita, la fattura e il lotto di fatturazione, e la versione di listino.

---

### ⭐ Codice, non configurazione

Una testata nuova entra riscrivendo la funzione: la mappa dice nomi di tabelle e colonne, che altrove finiscono in una lettura dinamica, e non si prendono da un dato modificabile.

Su questa mappa stanno tutti i lettori del modello: la traduzione fra id e codice dello stato, lo stato iniziale, gli stati con un significato, la riga del passaggio, i passaggi permessi, la scrittura attraverso la porta e la porta stessa, la grammatica dei blocchi fuori bozza, la regola del terminale, lo storico dall'emissione e la fixture dei test. I lettori che ricevono una testata, se non è nella mappa, sollevano `E_SCRIPT_CHIAMATA_NON_VALIDA` da sé.

---

### Test

* `db/pgtap/script/test-doc-verbo-comune-e-porta-v1.sql` — la porta montata su ogni testata della mappa, e il documento fuori mappa rifiutato.
* `db/pgtap/config/test-stati-raggiungibili-v1.sql` — ogni stato attivo di ogni vocabolario della mappa si raggiunge.

---

### Note di migrazione

* 2026-10-25 — nasce col verbo comune: prima la mappa stava solo dentro la fixture dei test, e la copia si ritira.
* 2026-10-28 — entra la versione di listino.

---

{% include-markdown "signature-core.md" %}
