## 📘 Documentazione Concettuale – Funzione `script.fn_trova_indirizzo`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — gli indirizzi del ruolo, generici o di un'istanza
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi del soggetto
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — i tipi, riconosciuti dal codice interno
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — l'indirizzo di un tipo, pronto per un documento
> * [script.fn_get_search_detail](/dbzero/script/funzioni/fn_get_search_detail) — il dettaglio della ricerca, che chiede un elenco di tipi
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la policy di risoluzione

---

### 🎯 Scopo Principale

Dice quale indirizzo d'anagrafica risponde a un **elenco ordinato di tipi** per un soggetto-ruolo e, se c'è, una sua
istanza utility. È la sola sede della regola: chi ha bisogno di un indirizzo passa da qui, direttamente o attraverso le
funzioni che ci stanno sopra.

---

### Prima il tipo, poi il livello

```text
per ogni tipo dell'elenco, nell'ordine dato:
   1. ISTANZA    l'indirizzo del ruolo per l'istanza chiesta
   2. RUOLO      l'indirizzo generico del ruolo
   3. SOGGETTO   l'indirizzo del soggetto
il primo che c'è vince
```

Un tipo si cerca su tutti i livelli prima di passare al successivo. Un ripiego sostituisce un indirizzo che **non c'è**,
non uno scritto altrove: se il cliente ha la fatturazione sul soggetto e il domicilio fiscale sul ruolo, chi chiede la
fatturazione col ripiego del domicilio fiscale riceve la fatturazione.

Per ogni tipo i candidati sono al massimo tre, uno per livello: lo garantiscono i vincoli di unicità delle due tabelle.
La scelta è quindi sempre la stessa, a parità di dati.

---

### I tipi li dichiara chi chiama

La funzione non conosce ripieghi: prova i tipi che riceve, nell'ordine. Il ripiego di uno slot di un documento è un dato
di `config.tipi_indirizzi_allowed`, e lo applica `script.fn_resolve_indirizzo_slot`. Le matrici dei tipi per ruolo e per
natura non c'entrano: dicono quali tipi si possono scrivere e con quale tipo si soddisfa un obbligatorio.

---

### Che cosa restituisce

Una riga, o nessuna se nessun tipo ha un indirizzo. Che un indirizzo mancante sia un problema lo decide chi chiama.

* `livello`: `ISTANZA`, `RUOLO` o `SOGGETTO`;
* `tipo_indirizzo_id`: il tipo trovato, che può non essere il primo chiesto;
* `indirizzo_id`: l'id in `anagrafiche.indirizzi`, per i primi due livelli;
* `indirizzo_soggetto_id`: l'id in `anagrafiche.indirizzi_soggetti`, per il terzo.

⚠️ Gli id stanno in due colonne perché sono di due tabelle: lo stesso numero può esistere in tutte e due.

---

### Codici errore

* `E_VALIDAZIONE` — ruolo assente o non positivo, istanza non positiva, elenco vuoto o con un codice vuoto.
* `E_CONFIG_MANCANTE` — un codice dell'elenco non è fra i tipi d'indirizzo, anche se un altro avrebbe risposto.

* `E_SOGGETTO_RUOLO_NON_TROVATO` — il ruolo è di un cliente che chi chiama non vede (`script.fn_ruolo_in_perimetro`). Un
  ruolo nascosto sembrerebbe un ruolo senza indirizzi, e il ripiego darebbe quello del soggetto senza dirlo.

Un ruolo che non esiste dà zero righe.

---

### Test

* `db/pgtap/script/test-catena-indirizzo-unica-v1.sql` — l'ordine fra tipi e livelli, le due colonne degli id, gli
  errori.
* `db/pgtap/anagrafiche/test-indirizzi-istanza-cascata.sql` — l'istanza e il generico.
* `db/pgtap/rls/test-rls-figli-del-ruolo-v1.sql` — il ruolo nascosto è un errore, non il ripiego.

---

### Note di migrazione

* 2026-12-25 — nasce al posto di due catene che a parità di domanda potevano dare indirizzi diversi:
  `script.fn_get_indirizzo`, ritirata, seguiva i ripieghi delle matrici ed esauriva quelli del ruolo prima di guardare
  il soggetto.

---

{% include-markdown "signature-core.md" %}
