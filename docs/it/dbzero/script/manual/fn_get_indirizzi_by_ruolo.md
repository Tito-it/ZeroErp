## 📘 Documentazione Concettuale – Funzione `script.fn_get_indirizzi_by_ruolo`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — gli indirizzi del layer ruolo, generici o per istanza
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_resolved_base](/dbzero/anagrafiche/views/vw_indirizzi_resolved_base) — la vista che compone l'indirizzo, da cui la funzione proietta
>
> Approfondimento funzioni:
>
> * [script.fn_get_indirizzo](/dbzero/script/funzioni/fn_get_indirizzo) — la risoluzione con la cascata, che la usa per il layer ruolo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — i due layer e la policy di risoluzione

---

### 🎯 Scopo Principale

Restituisce gli indirizzi del layer ruolo di un soggetto-ruolo, già composti, con un filtro facoltativo per istanza
utility. Non scende al layer soggetto e non applica la catena fra tipi.

---

### Una proiezione della vista, filtrata sul ruolo

La funzione non compone niente: legge `anagrafiche.vw_indirizzi_resolved_base` sulle righe del layer ruolo del
soggetto-ruolo chiesto e ne rende le colonne. Indirizzo leggibile, geolocalizzazione e gerarchia geografica sono quelli
della vista, con le sue regole di priorità (il civico normalizzato prima dell'indirizzo libero).

La colonna `tipo_indirizzo` porta il **codice** del tipo, cioè l'etichetta a video di `config.tipi_indirizzi`, non il
codice interno: per riconoscere un tipo si legge `tipo_indirizzo_id`.

---

### Il filtro per istanza tiene anche i generici

* Senza istanza: tutti gli indirizzi del ruolo, generici e di ogni istanza.
* Con l'istanza: quelli di quell'istanza **più** quelli generici, che valgono per tutte le istanze.

Le righe escono ordinate per tipo, con quelle d'istanza prima delle generiche. Scegliere fra l'indirizzo d'istanza e il
generico è compito di chi chiama: lo fa `script.fn_get_indirizzo`.

---

### Chi la usa

`script.fn_get_indirizzo`, per i due livelli del layer ruolo della sua cascata. Nessun altro oggetto del database né il
backend la chiama direttamente.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-fallback.sql` — il risultato coincide con la vista base sul layer ruolo.
* `db/pgtap/anagrafiche/test-indirizzi-istanza-cascata.sql` — senza istanza dà tutto, con l'istanza dà l'istanza più i
  generici.

---

{% include-markdown "signature-core.md" %}
