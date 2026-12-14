## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_get_emittente_distinta`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta di cui dice l'emittente
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — il canale, da cui l'emittente si risale per il conto di incasso
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — gli emittenti, e il soggetto-ruolo che la funzione restituisce
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_emittente) — il trigger che la applica a ogni scrittura della testata
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block della nascita, che la chiama per la chiave di riuso
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — il risolutore con cui legge il canale e l'emittente dato
> * [script.fn_resolve_emittente_for_user](/dbzero/script/funzioni/fn_resolve_emittente_for_user) — l'emittente dell'operatore in sessione
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — chi agisce

---

### 🎯 Scopo Principale

Dice di chi è una distinta contabile e restituisce il soggetto-ruolo del suo emittente. È la
sede unica di questa risposta: la applica il trigger della testata a ogni scrittura, e la chiama
il building block che trova o crea la distinta, che deve conoscere l'emittente prima di cercarla.

Solleva quando non può rispondere senza inventare.

🔐 L'applicazione non la esegue: è una funzione interna della nascita della distinta, che si
raggiunge dal trigger della testata e dal building block.

---

### I livelli, in ordine

| Livello | Se… | Allora |
| --- | --- | --- |
| 0 | l'emittente dato non è il soggetto-ruolo di un emittente fiscale | rifiuto tecnico: lo produce solo un chiamante rotto |
| 1 | l'emittente è dato | è quello; se c'è anche il canale, il canale dev'essere suo, altrimenti rifiuto |
| 2 | c'è solo il canale | l'emittente del canale, per la catena canale → conto di incasso → soggetto-ruolo → emittente |
| 3 | c'è un operatore in sessione | l'emittente di chi agisce, compreso quello scelto da un amministratore come emittente attivo |
| 4 | niente | rifiuto parlante: l'emittente lo deve scegliere chi crea la distinta |

⛔ **Nessun «default dell'installazione».** Dichiarare di un emittente il denaro di un altro è
l'attribuzione che la numerazione per emittente esiste per impedire.

⚠️ **Un canale che non porta a un emittente non ricade sulla sessione.** Un canale inesistente,
o col conto intestato a un soggetto che non è un emittente, è una configurazione rotta, e si
dice: attribuire il denaro di quel canale a chi agisce sarebbe un'invenzione.

---

### ⚠️ Il canale si legge dal risolutore

La funzione gira con i diritti di chi la chiama, e i canali hanno la row security: letto
direttamente, «il canale è di un altro» diventerebbe «il canale non esiste». Per questo il
canale, e l'emittente dato, si leggono solo attraverso il risolutore comune, che gira come
proprietario. Il codice del canale nella frase del rifiuto si legge invece sotto la row
security, e quando non si vede la frase porta l'id.

---

### Codici errore

* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — livello 0: il soggetto-ruolo dato non è un emittente
  fiscale (tecnico).
* `E_CONTABILE_CANALE_DI_ALTRO_EMITTENTE` — livello 1: emittente dato e canale appartengono a
  emittenti diversi.
* `E_CONFIG_MANCANTE` — il canale non porta a nessun emittente.
* `E_CONTABILE_EMITTENTE_OBBLIGATORIO` — livello 4: né emittente, né canale, né operatore in
  sessione che ne risolva uno.

---

### Test

* `db/pgtap/pagamenti/test-distinta-numerazione-registro-v1.sql` — l'emittente dal canale,
  dalla sessione senza canale, il rifiuto senza canale e senza emittente in sessione, il rifiuto
  di un emittente col canale di un altro, alla nascita e spostando il canale.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — l'applicazione non la esegue.

---

### Note di migrazione

* 2026-09-15 — nasce insieme alla colonna dell'emittente sulla distinta e alla numerazione sul
  registro dell'emittente.
* 2026-12-14 — l'applicazione perde l'esecuzione.

---

{% include-markdown "signature-core.md" %}
