## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_indirizzi_obbligatori_natura`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — le righe obbligatorie della natura, col ripiego
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_tipo_indirizzo_ammesso_per_natura](/dbzero/anagrafiche/funzioni/fn_tipo_indirizzo_ammesso_per_natura) — il tipo ammesso dalla natura
> * [anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_mancanti_soggetto) — il requisito confrontato con gli indirizzi del soggetto
> * [anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura](/dbzero/anagrafiche/funzioni/fn_tipo_indirizzo_obbligatorio_per_natura) — la domanda su un tipo solo
> * [anagrafiche.fn_indirizzi_obbligatori_ruolo](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_ruolo) — la gemella del livello ruolo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la regola R9, gli indirizzi obbligatori

---

### 🎯 Scopo Principale

`anagrafiche.fn_indirizzi_obbligatori_natura` calcola il requisito degli indirizzi obbligatori di una natura di
soggetto, in un giorno dato: una riga per ogni tipo richiesto, col ripiego che lo sostituisce quando vale.

---

### Che cosa restituisce

* **`tipo_indirizzo_id`** è un tipo che la natura chiede: una riga della sua matrice col flag `obbligatorio`, il cui
  tipo la natura ammette quel giorno (la riga è attiva e valida).
* **`ripiego_tipo_indirizzo_id`** è il tipo che basta al posto del richiesto: il ripiego della riga, se è un tipo
  diverso che la natura ammette quel giorno; vuoto altrimenti, e la riga chiede il solo tipo.

Le righe sono ordinate per tipo richiesto. Con la natura vuota non c'è nessuna riga: un soggetto senza natura non
deve avere niente. La funzione non legge né soggetti né indirizzi: dice che cosa una natura chiede, e chi la chiama
lo confronta con ciò che c'è. Il giorno è un parametro, come per la gemella del ruolo.

---

### ⚠️ La forma del ruolo, non il suo comportamento

Ha la firma e le colonne di `fn_indirizzi_obbligatori_ruolo`, ma risponde a una domanda più semplice. Il ruolo legge
due matrici (la sua e quella della natura) e, quando la natura non ammette il tipo, chiede il ripiego da solo. Qui la
matrice è una sola: una riga spenta o scaduta non chiede niente, nemmeno il ripiego.

---

### ⭐ La sede unica del requisito della natura

Nessun altro oggetto legge le righe obbligatorie della matrice della natura. La leggono attraverso questa funzione
i mancanti del soggetto (e quindi il guard, la copia degli obbligatori e il form del cambio di natura) e la domanda su
un tipo solo (e quindi i picker e i builder dei pgTAP). Il presidio pgTAP verifica che sia la sola a leggere il flag
`obbligatorio` della matrice.

---

{% include-markdown "it/dbzero/anagrafiche/_indirizzi-obbligatori.md" %}

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-natura-v1.sql` — su una natura costruita, il ripiego ammesso, il
  ripiego senza riga o con la riga spenta, la riga spenta, scaduta e non obbligatoria, la natura vuota e quella senza
  righe; i due lettori che leggono il requisito e non la matrice.
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-requisito-nuovo-v1.sql` (2) — la sola funzione che legge
  «obbligatorio» dalla matrice della natura.

---

### Note di migrazione

* 2026-11-29 — nasce come sede unica del requisito della natura: prima il ripiego si calcolava dentro i mancanti
  del soggetto, e chi voleva il requisito lo ricomponeva.

---

{% include-markdown "signature-core.md" %}
