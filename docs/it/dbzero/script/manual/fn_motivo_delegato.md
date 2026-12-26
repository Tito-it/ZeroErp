## 📘 Documentazione Concettuale – Funzione `script.fn_motivo_delegato`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la merce della bolla, che la legge
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — la merce del reso, che la legge
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — l'annullo del reso, che la legge col codice suo
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — la registrazione dei documenti interni, che la legge
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino), [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso), [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — le primitive i cui motivi si vestono
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — chi solleva il motivo vestito
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — i documenti che muovono merce e le loro check
> * [Messaggi di errore e gestione log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il codice, la frase e i suoi valori

---

### 🎯 Scopo Principale

Veste il motivo di una check primitiva da motivo del documento che la chiama.

Una check di documento, per sapere se una riga o una merce passano, chiede alla stessa primitiva che il verbo userà
quando scrive. Il motivo che torna parla della riga; il pulsante del documento deve parlare del documento. Questa
funzione fa il cambio in un posto solo, così le check che delegano danno tutte lo stesso motivo.

---

### Che cosa resta della primitiva e che cosa cambia

* **Il codice e i valori** restano della primitiva: la frase dell'errore che l'operatore legge è quella che darebbe la
  primitiva, con i suoi numeri.
* **La reason e la sua chiave** vengono dall'etichetta del documento: il suggerimento sul pulsante dice per esempio
  «ci sono righe da sistemare», non il motivo della singola riga.
* **Il dettaglio** è quello della primitiva, poi le chiavi del documento, poi la reason e la chiave della primitiva,
  in `riga_reason` e `riga_reason_key`. A parità di chiave vince l'ultima: la chiave del documento prevale su quella
  della primitiva, e la traccia della primitiva prevale su tutte. Chi apre il dettaglio sa sempre da quale motivo si è
  partiti.

Se l'etichetta porta un codice, vince sul codice della primitiva. È il caso del motivo che ha una frase sua e
riempie i segnaposto coi valori della primitiva, come l'annullo del reso quando la merce caricata è già ripartita.

Un motivo assente torna assente: decide il chiamante che cosa fare quando la primitiva non ha niente da dire.

---

### L'etichetta si scrive con la chiave in chiaro

L'etichetta è un oggetto con la reason e la chiave, scritto dal chiamante con la chiave per esteso accanto al nome
`reason_key`. È la forma in cui il controllo delle chiavi i18n trova la chiave nei corpi delle funzioni e la cerca
nei file di traduzione. Una chiave passata in un altro modo resterebbe invisibile al controllo, e un pulsante grigio
uscirebbe col suggerimento vuoto senza che nessuno se ne accorga.

---

### Che cosa non fa

Non sceglie il motivo e non lo solleva. Il primo motivo lo sceglie la check, coi suoi controlli in ordine, e lo
solleva `script.fn_raise_primo_motivo_se_presente`. Non serve al motivo che resta lo stesso cambiando la sola chiave
per un altro gesto, come l'eliminazione di una fattura dal lotto: quello non cambia reason né dettaglio. E non serve
al motivo che la check compone da sé, come il seriale fuori posto dei documenti interni: lì non c'è un motivo di
partenza, e `riga_reason` non avrebbe niente da dire.

---

### Test

* `db/pgtap/script/test-motivo-delegato-v1.sql` — la tavola: l'etichetta senza codice e col codice, l'ordine in cui si
  fonde il dettaglio, il motivo senza dettaglio né valori, il motivo assente; e il presidio che nessuna funzione fonde
  più a mano il dettaglio di un motivo d'altri.
* I casi costruiti sulle check: `magazzino/test-inventario-alla-data-v1` (il giorno chiuso su trasferimento, bolla e
  reso), `magazzino/test-documenti-interni-merce-e-identita-v1` (la merce del documento interno, e il seriale, che
  non passa di qui),
  `vendite/test-check-reso-annullabile-v1` (l'annullo del reso, col codice suo).

---

### Note di migrazione

* 2026-12-22 — nasce, dalle dieci copie dello stesso gesto nelle check di bolla, reso, annullo del reso e documento
  interno; le copie non erano d'accordo sulla traccia della primitiva nel dettaglio, ora c'è sempre.

---

{% include-markdown "signature-core.md" %}
