## 📘 Documentazione Concettuale – Funzione `script.fn_get_indirizzo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — il layer ruolo, generico o per istanza
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — il layer soggetto, l'ultimo ripiego
> * [config.tipi_ruolo_tipi_indirizzo](/dbzero/config/tabelle/tipi_ruolo_tipi_indirizzo) — la catena fra tipi sul layer ruolo
> * [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — la catena fra tipi sul layer soggetto
>
> Approfondimento funzioni:
>
> * [script.fn_get_indirizzi_by_ruolo](/dbzero/script/funzioni/fn_get_indirizzi_by_ruolo) — la lettura del layer ruolo
> * [script.fn_get_indirizzo_by_soggetto](/dbzero/script/funzioni/fn_get_indirizzo_by_soggetto) — il livello del soggetto, con la sua catena
> * [script.fn_resolve_indirizzo_documento](/dbzero/script/funzioni/fn_resolve_indirizzo_documento) — la strada dei documenti, che sceglie in un altro modo
> * [script.fn_get_search_detail](/dbzero/script/funzioni/fn_get_search_detail) — il dettaglio della ricerca, che la chiama
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la policy di risoluzione master/fallback

---

### 🎯 Scopo Principale

Dato un soggetto-ruolo, un tipo d'indirizzo e, se c'è, un'istanza utility, restituisce l'indirizzo di quel tipo
scendendo da istanza a ruolo generico a soggetto, e seguendo a ogni livello la catena configurata fra tipi. Restituisce
la riga ricca: indirizzo leggibile, geolocalizzazione, gerarchia geografica.

---

### Tre livelli, dal più specifico

1. **Istanza** — solo se l'istanza è indicata: l'indirizzo del ruolo per quell'istanza.
2. **Ruolo generico** — l'indirizzo del ruolo senza istanza, che vale per tutte.
3. **Soggetto** — l'indirizzo del soggetto, letto da `script.fn_get_indirizzo_by_soggetto`.

Il primo livello che trova un indirizzo vince e la funzione si ferma. Le unicità delle due tabelle (un indirizzo per
tipo e istanza, un generico per tipo, uno per tipo sul soggetto) fanno sì che la risposta sia **una riga o nessuna**.
Il soggetto-ruolo che non esiste dà zero righe; la funzione non solleva errori.

---

### A ogni livello, la catena fra tipi

Se il tipo chiesto non c'è, il livello prova il tipo di ripiego configurato per quel tipo, e così via finché trova un
indirizzo, finisce la catena o la catena torna su un tipo già visto. Sui due livelli del ruolo la catena è quella del
tipo di ruolo (`config.tipi_ruolo_tipi_indirizzo`), sul soggetto quella della sua natura di dettaglio
(`config.tipi_soggetto_dettaglio_tipi_indirizzo`); vale una riga di matrice attiva e valida nel giorno operativo. Ogni
livello riparte dal tipo chiesto.

Il tipo si riconosce **per id**: il codice interno chiesto si traduce nell'id del tipo, e si confronta con
`tipo_indirizzo_id`. La colonna `tipo_indirizzo` della risposta porta invece il codice a video del tipo trovato, che
dopo un ripiego non è quello chiesto.

---

### ⚠️ Che cosa oggi non copre

* **Due strade scelgono l'indirizzo in modo diverso.** Gli indirizzi che si congelano sui documenti (fatture, DDT,
  preventivi) li sceglie `script.fn_resolve_indirizzo_documento`: anche lei scende da istanza a ruolo generico a
  soggetto, ma **senza** la catena fra tipi delle due matrici. Quando per un tipo è configurato un ripiego, questa
  funzione può trovare un indirizzo dove il documento non ne trova nessuno, o uno di tipo diverso.
* **La riga non dice da quale layer viene.** Al livello del soggetto `indirizzo_id` è la chiave di
  `anagrafiche.indirizzi_soggetti`, non di `anagrafiche.indirizzi`, e il `soggetto_ruolo_id` restituito è quello
  chiesto. Chi usa `indirizzo_id` per altro che la lettura può scambiare un indirizzo del soggetto con quello del ruolo
  che ha lo stesso numero. L'unico chiamante di oggi legge solo l'indirizzo composto e il comune.
* La stessa catena fra tipi è scritta tre volte: nei due livelli del ruolo qui e in
  `script.fn_get_indirizzo_by_soggetto`.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-istanza-cascata.sql` — la cascata istanza, ruolo generico, soggetto.
* `db/pgtap/anagrafiche/test-indirizzi-fallback.sql` — la catena fra tipi sul ruolo (`SEDEOP` che ripiega su
  `SEDELEG`).

---

### Note di migrazione

* 2026-09-23 — il tipo si confronta per id. Prima si confrontava il codice interno chiesto con il codice a video della
  vista: si incontravano solo per i tipi in cui i due coincidono, e per gli altri nessun livello trovava niente.

---

{% include-markdown "signature-core.md" %}
