## 📘 Documentazione Concettuale – Funzione `script.fn_get_stato_testata_documento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — i codici dei documenti con cui si sceglie la testata
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — il blocco delle righe fuori bozza, il consumatore principale
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — il guard della cancellazione della testata, che ne legge stato ed etichetta
> * [script.fn_get_testata_id_di_riga](/dbzero/script/funzioni/fn_get_testata_id_di_riga) — il lettore gemello: dalla riga alla testata, per le tabelle nipoti
> * [script.fn_doc_stato_modello](/dbzero/script/funzioni/fn_doc_stato_modello) — la mappa del modello, che dice per regclass testata, colonna di stato e vocabolario
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — fuori dalla bozza il documento è fermo

---

### 🎯 Scopo Principale

Risponde a una domanda sola, senza passare dalla RLS: la testata di questo documento esiste ancora, e in che stato è?

Restituisce lo stato (il codice interno), l'etichetta che l'operatore legge nei messaggi e se la testata è nata nella transazione corrente. Il documento si sceglie col codice della sorgente; c'è anche la bozza di una mail.

---

### Il contratto: zero righe vuol dire «non c'è»

* **Zero righe**: la testata non esiste (cancellata, o mai esistita). Il chiamante lo tratta come una cancellazione a cascata.
* **Una riga**: la testata c'è. Lo stato è obbligatorio su ogni testata e la chiave esterna garantisce la riga di stato, quindi se la testata c'è lo stato non è mai vuoto: l'assenza di riga è un segnale, non un'ambiguità.

Un id vuoto o non positivo non trova e basta: zero righe è già la risposta giusta. Solleva solo su un codice di documento che non conosce, l'unico caso in cui il chiamante ha sbagliato a chiamare e non a cercare.

---

### ⛔ Perché gira coi diritti del proprietario: «non c'è» e «non lo vedo» non coincidono

Le testate e le righe hanno la RLS. Un guard di riga che leggesse la testata sotto la policy, in un caso in cui la riga è raggiungibile e la testata no, leggerebbe «la testata non c'è più» e lascerebbe passare proprio chi sta fuori perimetro. Un guard che non distingue «non c'è» da «non lo vedo» non è più severo per chi sta fuori: è più permissivo.

Il perimetro resta stretto: legge poche colonne di una testata, non scrive, e non restituisce niente che chi chiama non possa già dedurre dalla riga che ha in mano. Il percorso di ricerca è fissato, con le tabelle temporanee ultime.

---

### ⭐ L'etichetta è una frase, non un id

È il testo che finisce nel messaggio letto da una persona: il tipo del documento e il suo numero (o il codice, per offerta e commessa). Senza numero, come in una bozza, ripiega sull'id. Il preventivo porta anche la revisione, perché le revisioni condividono il numero; la mail porta l'oggetto.

---

### Nata nella transazione

Vero se la testata è stata creata nella transazione corrente: lo dice la data d'inserimento, che il default scrive alla nascita e che nessuna modifica tocca. La legge il blocco delle righe per lasciar passare ciò che un trigger scrive alla nascita di un documento nato già fuori bozza.

---

### ⚠️ Che cosa oggi non copre

Per ogni documento, la funzione scrive a mano la testata, la colonna di stato e il vocabolario: è una seconda copia della mappa del modello, che dice la stessa terna per tabella. Un documento che entra nella mappa non entra qui da sé, e la fattura e il lotto di fatturazione, che sono nella mappa, qui non ci sono.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il codice del documento non è uno di quelli che la funzione conosce (errore tecnico del chiamante).

---

### Test

* `db/pgtap/vendite/test-delete-righe-documento-bozza-v1.sql` — la testata assente contro quella non visibile, e il rifiuto fuori bozza.
* `db/pgtap/dbops/test-security-definer-search-path-v1.sql` — il percorso di ricerca fissato.
* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` — la testata nata nella transazione.

---

### Note di migrazione

* 2026-08-26 — nasce per il guard che deve distinguere «la testata non c'è più» da «non la vedo».
* 2026-09-22 … 2026-10-12 — entrano contratto, bozza della mail, reso, offerta, preventivo e commessa; il 2026-10-11 la colonna «nata nella transazione».
* 2026-10-19 — il documento si sceglie col codice della sorgente (`DDT_VENDITA` al posto di `DDT`).

---

{% include-markdown "signature-core.md" %}
