## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_riga_scambia`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) · [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) · [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) · [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) — le righe che si spostano
>
> Approfondimento funzioni:
>
> * [script.fn_check_documento_riga_scambiabile](/dbzero/script/funzioni/fn_check_documento_riga_scambiabile) — se la riga si può spostare, e perché no
> * [script.fn_documento_riga_vicina](/dbzero/script/funzioni/fn_documento_riga_vicina) — qual è la riga vicina
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — articoli prima, oneri dopo
> * [script.fn_righe_posizioni_applica](/dbzero/script/funzioni/fn_righe_posizioni_applica) — scrive le posizioni
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le righe si toccano solo in bozza
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — la posizione della riga e le frecce

---

### 🎯 Scopo Principale

Sposta una riga di un documento di un posto, in su o in giù, scambiandola con la vicina, e restituisce la posizione finale della riga.

È il verbo delle frecce «Sposta su» e «Sposta giù», su preventivo, ordine, bolla e reso. È l'unico modo di spostare una riga: la
posizione la decide il database, e chi chiama indica solo la riga e il verso.

---

### ⭐ La vicina è quella che si vede

La vicina è la riga prima o dopo nell'ordine in cui il documento si mostra e si stampa: prima la sezione, poi la posizione. Gli articoli
stanno prima degli oneri, e una riga **non attraversa la sezione**: un articolo non scavalca un onere, né il contrario.

Contano tutte le righe, anche quelle spente.

---

### ⭐ Si scambiano due posti, i buchi restano

Le due righe si scambiano il numero di posizione, e le altre non si muovono. Se la numerazione ha dei buchi, restano dove sono. Per questo
non si passa una posizione: su righe numerate 1, 5 e 6, portare la prima al posto 2 non cambierebbe niente a video.

---

### La freccia spenta e il rifiuto sono la stessa regola

Al bordo della sezione non c'è una vicina, e il verbo rifiuta. La verifica è la stessa che spegne la freccia nelle viste di
dettaglio delle righe, col suo motivo: già in cima, già in fondo.

Che le righe si tocchino solo **in bozza** non lo ripete questa funzione: lo dice il blocco delle righe, che lo scambio attraversa come
ogni altra modifica.

---

### Chi può, e su che cosa

Serve il livello pieno (`TUTTO`) sul documento, lo stesso che chiede la modifica delle righe, e si controlla prima di leggere qualunque cosa. Una
riga di un'azienda fuori dal perimetro dell'utente è una riga **non trovata**: il messaggio non rivela che esiste.

Il verbo blocca la testata prima di cercare la vicina: due spostamenti sullo stesso documento si mettono in fila, e ognuno lavora
sulle posizioni del momento.

---

### Codici errore

* `E_VALIDAZIONE` — un documento le cui righe non si spostano, la riga mancante, un verso diverso da `SU` e `GIU`.
* `E_PERMESSO_NEGATO` — l'utente non ha il livello sul documento.
* `E_PREVENTIVO_RIGA_NON_TROVATA`, `E_ORDINE_RIGA_NON_TROVATA`, `E_DDT_RIGA_NON_TROVATA`, `E_RESO_RIGA_NON_TROVATA` — la riga non c'è, o è
  fuori perimetro.
* `E_RIGA_SPOSTAMENTO_AL_BORDO` — la riga è già in cima o in fondo alla sua sezione.
* Dal blocco delle righe: `E_RIGA_DOC_NON_BOZZA`.

---

### Test

* `db/pgtap/vendite/test-righe-scambio-vicina-v1.sql` — la vicina, le sezioni, i bordi, le frecce delle viste.
* `db/pgtap/vendite/test-righe-scambio-buchi-v1.sql` — lo scambio sopra i buchi della numerazione.

---

### Note di migrazione

* 2026-12-09 — prende il posto del verbo che portava la riga a una posizione data.

---

{% include-markdown "signature-core.md" %}
