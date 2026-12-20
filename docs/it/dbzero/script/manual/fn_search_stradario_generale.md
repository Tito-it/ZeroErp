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

* Il testo è obbligatorio e lungo almeno due caratteri, tolti gli spazi in testa e in coda.
* Si può restringere a un toponimo (solo le «Via», solo le «Piazza»).
* Solo le vie di un toponimo **attivo**.
* Il testo si cerca dentro la forma normalizzata della via (`indirizzo_normalizzato`), senza
  distinguere maiuscole e minuscole; ordinate per forma normalizzata, al massimo il numero di righe
  richiesto (30 se non si dice).

Rispetto a `script.fn_search_stradario` lavora un livello sopra: la via senza località, non la via
di un comune.

---

### ⚠️ Che cosa oggi non copre

* **Il testo cercato non passa dalla regola che ha scritto la colonna.** La colonna è senza accenti
  e con la punteggiatura cambiata in spazio, il testo cercato no: una via con apostrofo o accento
  non si trova scrivendola come si scrive («sant'angelo» non trova niente, «sant angelo» sì). La
  stessa cosa vale per `script.fn_search_stradario`.
* I caratteri `%` e `_` nel testo valgono come caratteri jolly.
* Nessun pgTAP la prova.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — testo assente o più corto di due caratteri, oppure un id di toponimo zero
  o negativo.

---

{% include-markdown "signature-core.md" %}
