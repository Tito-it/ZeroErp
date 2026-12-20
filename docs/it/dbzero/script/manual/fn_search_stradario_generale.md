## 📘 Documentazione Concettuale – Funzione `script.fn_search_stradario_generale`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario_generale](/dbzero/config/tabelle/stradario_generale) — le vie senza località: è ciò che restituisce
> * [config.toponomastica](/dbzero/config/tabelle/toponomastica) — il toponimo, solo se attivo
>
> Approfondimento funzioni:
>
> * [script.fn_search_stradario](/dbzero/script/funzioni/fn_search_stradario) — la ricerca delle vie di un comune, con CAP
> * [script.fn_norm_via](/dbzero/script/funzioni/fn_norm_via) — la regola che scrive la colonna su cui si cerca
> * [script.fn_norm_testo](/dbzero/script/funzioni/fn_norm_testo) — la stessa regola, applicata al testo cercato
> * [script.fn_like_letterale](/dbzero/script/funzioni/fn_like_letterale) — il testo cercato come letterale
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — stradario e stradario generale

---

### 🎯 Scopo Principale

Cerca le vie di `config.stradario_generale`, senza comune né CAP, per l'autocompletamento di una
via nuova: l'utente trova la via, poi sceglie comune e CAP a parte.

---

### Il percorso della via nuova

1. L'utente scrive nel campo di ricerca della via, e il backend chiama questa funzione.
2. Sceglie una via: la maschera riceve la via generale e il suo toponimo.
3. Sceglie comune e CAP, e il backend trova o crea la via del comune e poi il civico.

---

### Che cosa propone

* Il testo è obbligatorio e lungo almeno due caratteri, contati dopo la normalizzazione (sotto).
* Si può restringere a un toponimo (solo le «Via», solo le «Piazza»).
* Solo le vie di un toponimo **attivo**.
* Il testo si cerca dentro la forma normalizzata della via (`indirizzo_normalizzato`), e passa
  prima dalla stessa regola che ha scritto la colonna (`script.fn_norm_testo`): una via con
  apostrofo o accento si trova scritta com'è. È un letterale (`script.fn_like_letterale`): `%` e `_`
  sono caratteri, non jolly. Ordinate per forma normalizzata, al massimo il numero di righe
  richiesto (30 se non si dice).

Rispetto a `script.fn_search_stradario` lavora un livello sopra: la via senza località, non la via
di un comune.

---

### Test

* `db/pgtap/script/test-fn-search-stradario.sql` (test 12) — una via con l'apostrofo, costruita, si
  trova scritta com'è. Gli altri casi della ricerca li prova la sorella `script.fn_search_stradario`.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — testo assente o più corto di due caratteri, oppure un id di toponimo zero
  o negativo.

---

### Note di migrazione

* 2026-12-20 — il testo passa dalla normalizzazione della colonna e diventa un letterale: prima una
  via con apostrofo o accento non si trovava scritta com'è, e `%` e `_` facevano da jolly.

---

{% include-markdown "signature-core.md" %}
