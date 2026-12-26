## 📘 Documentazione Concettuale – Funzione `script.fn_primo_registro_chiuso`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — la primitiva: un articolo, un magazzino, un giorno
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la bolla, che la legge
> * [script.fn_check_reso_merce](/dbzero/script/funzioni/fn_check_reso_merce) — il reso, che la legge
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — i documenti interni, che la leggono su uno o due magazzini
> * [script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato) — come il documento veste il motivo che torna
>
> Guide:
>
> * [Gestione magazzino](/guide/gestione-magazzino) — i giorni che un inventario ha già contato

---

### 🎯 Scopo Principale

Trova il primo articolo di un documento il cui giorno è già chiuso da un inventario registrato, e ne restituisce il
motivo.

Un documento che muove merce porta una data, e la merce si scrive a quel giorno. Se un inventario ha già contato
l'articolo a quella data o dopo, il registro non accetta più movimenti fino a lì. Bolla, reso e documenti interni
fanno questa domanda per tutti i loro articoli prima di accendere il pulsante; la risposta è la stessa per tutti.

---

### L'ordine è quello del documento

Gli articoli si guardano nell'ordine in cui il chiamante li passa, e per ogni articolo i magazzini nel loro ordine.
Il chiamante passa gli articoli nell'ordine della loro prima riga: il motivo nomina l'articolo che l'operatore trova
per primo scorrendo il documento. Il trasferimento passa due magazzini, la partenza e l'arrivo, perché scrive in
tutti e due.

Si esce alla prima coppia chiusa, e la primitiva si chiede una volta per coppia.

---

### Che cosa restituisce

Il motivo della primitiva così com'è: il codice dell'errore del registro chiuso, la reason, la chiave, il dettaglio
(magazzino, articolo, giorno, l'inventario che lo ha chiuso e la data fino a cui conta) e i valori della frase. Il
documento lo veste poi col suo nome e la sua riga.

Se il giorno è aperto per tutti, o se il documento non ha articoli, non restituisce niente. Un giorno o un articolo
assente dentro le coppie lo rifiuta la primitiva: una domanda incompleta non è un giorno aperto.

---

### Test

* `db/pgtap/magazzino/test-inventario-alla-data-v1.sql` — l'ordine degli articoli e dei magazzini, l'articolo aperto
  ovunque e gli elenchi vuoti; il giorno chiuso su trasferimento, bolla e reso, coi valori della primitiva.

---

### Note di migrazione

* 2026-12-22 — nasce, dalla stessa domanda scritta nella bolla, nel reso e nei documenti interni, che chiedevano la
  primitiva due volte per articolo chiuso.

---

{% include-markdown "signature-core.md" %}
