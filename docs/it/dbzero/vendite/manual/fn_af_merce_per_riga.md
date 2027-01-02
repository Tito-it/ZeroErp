## 📘 Documentazione Concettuale – Funzione `vendite.fn_af_merce_per_riga`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa, con la loro chiave di segmento
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le quantità che conta
>
> Approfondimento viste:
>
> * [vendite.vw_af_merce_per_riga](/dbzero/vendite/views/vw_af_merce_per_riga) — la stessa cosa, senza filtro: qui si spiega che cosa misura il conto
>
> Approfondimento funzioni:
>
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — come si compone una chiave di segmento
> * [vendite.fn_partite_merce](/dbzero/vendite/funzioni/fn_partite_merce) — la partita di merce, che la chiama per le sue righe
> * [vendite.fn_situazione_merce_ordine](/dbzero/vendite/funzioni/fn_situazione_merce_ordine) — la situazione per riga d'ordine, che la chiama allo stesso modo
> * [script.fn_get_stato_push_segment](/dbzero/script/funzioni/fn_get_stato_push_segment) — la stessa ricerca, per una chiave sola

---

### 🎯 Scopo Principale

Il contatore delle attività fatturabili per riga di documento: di una riga d'ordine o di bolla dice quanti pezzi sono entrati nella corsia
della fatturazione, per le sole righe che le si chiedono.

È lo stesso conto di `vendite.vw_af_merce_per_riga`, che ne è la proiezione senza filtro: un corpo solo. Che cosa misura il conto,
come tratta i kit e quando si dichiara non misurabile lo spiega la pagina della vista.

---

### ⭐ Perché si chiede per chiave

Le attività fatturabili crescono con le fatture e non si svuotano mai. Chi vuole la partita di una bolla sola non deve pagare tutta la
storia della fatturazione, e con una vista la pagherebbe, perché una vista non ha un parametro.

---

### Il seme: le chiavi di segmento delle righe

Si passano le chiavi delle righe di documento, composte da `script.fn_segment_key`: il codice del tipo di documento, l'uid del documento e
l'id della riga.

```text
DDT_VENDITA:<uid della bolla>:R:<id della riga di bolla>
ORDINE_VENDITA:<uid dell'ordine>:R:<id della riga d'ordine>
```

Di ciascuna entrano nel conto la chiave **esatta** e tutte quelle che la portano con un **suffisso**: la rettifica (`#RET:<n>`), il componente
di un kit (`#CMP:<id>`), anche insieme. La base di una chiave è ciò che precede il primo `#`.

| Argomento | Risposta |
| --- | --- |
| vuoto (`NULL`) | tutte le righe: è la vista |
| elenco senza elementi | nessuna riga: «nessuna» non è «tutte» |
| chiavi | il conto delle sole righe di quelle chiavi |

Le chiavi si riducono alla base e si contano una volta: una chiave ripetuta, o passata col suffisso accanto alla sua base, non raddoppia la
somma.

⛔ **Le chiavi non si scrivono a mano.** Una chiave che nessuno ha non dà un errore: dà zero righe, che si legge come «niente di
fatturato».

---

### Che cosa conta e che cosa no

* Contano le righe di commessa che vengono da un ordine o da una bolla di vendita. Preventivi, contratti e consumi non sono merce che si muove.
* Una riga di commessa **annullata** non conta: dalla corsia è uscita e non ci rientra.
* Una riga non ancora emessa, o tornata tale dopo l'annullo di un lotto, conta se la sua attività fatturabile esiste: è ancora nella corsia.

---

### ⛔ La forma della ricerca non è stile

La tabella delle righe di commessa è sotto la policy di riga. Sotto una policy il database porta dentro un indice solo le condizioni di cui
si fida, quelle che non possono far trapelare righe da nascondere. Il confronto «comincia per» scritto con `LIKE` non è fra queste:
funziona, ma legge la tabella intera, e valuta la policy riga per riga. Da proprietario del database non si vede, perché lì la policy non c'è.

Per questo la funzione entra dall'**uguaglianza sulla base della chiave**, una colonna calcolata e indicizzata, e poi filtra i suffissi con un
confronto per intervallo che prende esattamente «comincia per la chiave e `#`». Così la riga 1 non si porta dietro la riga 12.

L'uguaglianza serve anche alla stima: con il solo intervallo il pianificatore, che non conosce le chiavi in anticipo, credeva di leggere una
grossa fetta della tabella e la leggeva tutta.

⛔ **Niente `LIKE` qui dentro.** Chi cambia la forma della ricerca rilegge il piano come applicazione, non come proprietario. Le righe che
escono sarebbero le stesse: nessun test sul risultato se ne accorgerebbe.

---

### Chi non vede la commessa non vede il conto

Gira con i permessi di chi legge. Chi non ha la commessa nel suo perimetro riceve **nessuna riga**, non righe a zero.

---

### Test

* `db/pgtap/vendite/test-fn-af-merce-per-riga-chiusura-v1.sql` — la riga con la rettifica, il vicino di numero, il kit, le due corsie con lo
  stesso numero di riga, i duplicati, l'elenco vuoto, il perimetro, e la forma (la vista è la sua proiezione, i tipi).
* `db/pgtap/vendite/test-commesse-attivita-segment-base-v1.sql` — la base della chiave, e l'ingresso dall'uguaglianza.

---

### Note di migrazione

* 2026-09-21 — il conto passa dalla vista alla funzione, per chiave (brief-db-partita-merce-per-documento).
* 2026-10-10 — si entra dall'uguaglianza sulla base della chiave; prima solo dall'intervallo (brief-db-segment-base-commesse-attivita).
* 2026-10-20 — le chiavi portano il codice della sorgente, `DDT_VENDITA:` e `ORDINE_VENDITA:`; prima erano `DDT:` e `ORD:`
  (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
