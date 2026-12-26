## 📘 Documentazione Concettuale – Funzione `script.fn_get_catasto_source_by_istanza`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.istanze_utilities](/dbzero/anagrafiche/tabelle/istanze_utilities) — la precedente, da `parent_istanza_id`
> * [anagrafiche.catasto_unita_immobiliari](/dbzero/anagrafiche/tabelle/catasto_unita_immobiliari) — l'unità che risponde
>
> Approfondimento funzioni:
>
> * [script.fn_clone_catasto_from_parent_by_istanza](/dbzero/script/funzioni/fn_clone_catasto_from_parent_by_istanza) — il clone, il suo unico chiamante
>
> Guide:
>
> * [Catasto delle istanze](/guide/catasto-delle-istanze) — il flusso del subentro

---

### 🎯 Scopo Principale

Trova l'unità catastale da copiare su un'istanza al subentro: quella agganciata all'istanza precedente. Non scrive
niente.

---

### La sorgente è solo la precedente diretta

La sorgente si cerca esclusivamente attraverso la precedente dell'istanza (`parent_istanza_id`), e da lì l'unità
agganciata a quella. Non si risale la catena, e non ci sono altre strade: né l'indirizzo, né il PDP. Una strategia
diversa sarebbe una funzione diversa.

La risposta è vuota (NULL) se l'istanza non ha una precedente o se la precedente non ha un'unità: decide il chiamante,
e il clone in quel caso non fa niente.

---

### ⚠️ Che cosa oggi non copre

* È dichiarata `VOLATILE` pur leggendo soltanto: la volatilità giusta per una lettura è `STABLE`. Non cambia il
  risultato, solo ciò che il pianificatore può ottimizzare.
* L'unico chiamante, il clone, ha già letto e bloccato la precedente dell'istanza; questa funzione la rilegge una
  seconda volta.

---

### Codici errore

* `E_ERRORE_PARAMETRI` — manca l'istanza (tecnico).

---

### Test

Nessun pgTAP la chiama da sola: la prova `db/pgtap/anagrafiche/test-simula-subentro.sql`, attraverso il clone.

---

{% include-markdown "signature-core.md" %}
