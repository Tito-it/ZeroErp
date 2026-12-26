## 📘 Documentazione Concettuale – Funzione `script.fn_porta_url_canonico`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — l'`url` della porta, nella forma di questa funzione
>
> Approfondimento funzioni:
>
> * [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — la regola dei caratteri e della lunghezza
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) — l'apertura di una porta
> * [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — la modifica di una porta
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

Porta l'indirizzo pubblico di una porta, quello che si mette in un link, nella sua forma: schema, host, porta di
rete se serve, percorso. Rende niente se il risultato non è un indirizzo di porta.

---

### La forma dell'url pubblico

* **Schema**: `http` o `https`; senza schema, `https`; un altro schema non è un indirizzo di porta.
* **Host**: minuscolo e senza punto finale. Il «www.» resta: è l'indirizzo che il cliente vede.
* **Porta di rete**: resta, tranne quella dello schema (80 per `http`, 443 per `https`); fuori dall'intervallo
  delle porte, l'url non è valido.
* **Percorso**: tiene le maiuscole scritte dal super admin, e perde barre doppie, barra finale, query e frammento.

Che il risultato sia un indirizzo di porta lo dice `script.fn_porta_indirizzo_canonico`: la regola dei caratteri e
della lunghezza è una sola.

---

### Sede unica

La usano il controllo della tabella delle porte (l'`url` è nella sua forma canonica) e i due verbi che scrivono le
porte. Non legge tabelle, ed è `IMMUTABLE`.

---

### Test

* `db/pgtap/anagrafiche/test-porte-url-principale-v1.sql` — le forme buone, le forme senza porta (schema non web,
  credenziali, porta di rete fuori campo, segmenti «..», caratteri non ASCII), l'idempotenza.

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
