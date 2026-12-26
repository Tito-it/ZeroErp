## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_provenienza`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi: il codice si cerca in `codice_interno`
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_chiave](/dbzero/script/funzioni/fn_sorgente_chiave) — la chiave da scrivere e la verifica del documento
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard che verifica la riga scritta
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga

---

### 🎯 Scopo Principale

La porta che usano i verbi per scrivere la provenienza: dal **codice** del tipo di documento e da una
sua chiave qualsiasi, la terna da scrivere su una riga nata da quel documento (il tipo, e la sola
chiave che il tipo dichiara).

È la forma comoda di `script.fn_sorgente_chiave` per chi conosce il tipo per nome e non per id: un
verbo che genera un ordine da un'offerta, una bolla da un ordine, un movimento di magazzino da un
documento la chiama una volta per documento, e scrive la terna su tutte le righe che ne nascono.

---

### Il codice si risolve qui, il resto in `fn_sorgente_chiave`

La funzione fa un passo solo: cerca il tipo per `codice_interno` nel catalogo. Un codice che non è un
tipo è un errore di configurazione del chiamante, e solleva. Il tipo trovato, insieme alla chiave,
passa a `script.fn_sorgente_chiave`, che sceglie la colonna, traduce la chiave dell'altra specie e
verifica che il documento esista e sia visibile a chi scrive.

La riga e il dettaglio del documento non passano di qui: `sorgente_riga` la mette il verbo, riga per
riga, e il guard unico verifica che appartenga al documento.

⭐ Cercare il tipo per codice è **fail-closed**: un codice scritto male, o rinominato, ferma il verbo
invece di produrre una provenienza vuota.

---

### Codici errore

* `E_SORG_CONF` — il codice non è un tipo del catalogo.
* Gli errori di `script.fn_sorgente_chiave`: tipo spento o senza tabella, chiave mancante o
  malformata, uid che non si traduce, documento assente o non visibile.

---

### Test

Nessun pgTAP la prova da sola: la provano i test dei verbi che generano documenti, attraverso la
provenienza che scrivono, e `db/pgtap/script/test-sorgente-documento-e-chiave-v1.sql` prova la
funzione su cui poggia.

---

### Note di migrazione

* 2026-11-06 — nasce come porta unica dei verbi, che prima cercavano il tipo e componevano la
  chiave ciascuno per conto suo.

---

{% include-markdown "signature-core.md" %}
