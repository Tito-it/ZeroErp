## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — le righe obbligatorie della natura, col ripiego
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi del soggetto che le soddisfano
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_indirizzi_obbligatori_natura](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_natura) — il requisito della natura: i tipi richiesti e il loro ripiego
> * [anagrafiche.fn_guard_indirizzi_obbligatori_soggetto](/dbzero/anagrafiche/funzioni/fn_guard_indirizzi_obbligatori_soggetto) — il guard, che la legge sulla natura del soggetto
> * [anagrafiche.fn_crea_indirizzi_soggetto](/dbzero/anagrafiche/funzioni/fn_crea_indirizzi_soggetto) — la copia degli obbligatori, che la legge per sapere che cosa manca
> * [anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli) — la lettura del form, sulla natura proposta
> * [anagrafiche.fn_indirizzi_obbligatori_mancanti_ruolo](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_mancanti_ruolo) — la gemella del livello ruolo

---

### 🎯 Scopo Principale

`anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto` restituisce gli indirizzi obbligatori che mancano a un
soggetto su una natura data, in un giorno dato: le righe del requisito della natura per cui il soggetto non ha
né un indirizzo del tipo né uno del ripiego.

---

### La natura è un parametro

Come la gemella del ruolo, giudica la natura **passata**, non quella del soggetto: il guard le passa quella che
il soggetto ha, la lettura del form quella che un cambio propone. Che cosa la natura chiede, tipo e ripiego, lo
dice la sede unica, `anagrafiche.fn_indirizzi_obbligatori_natura`: una riga conta se è obbligatoria, attiva e
valida nel giorno dato. Questa funzione non legge la matrice, la confronta con gli indirizzi del soggetto. Un soggetto che non esiste, o una natura assente, non hanno mancanti. Le righe sono
ordinate per tipo: la prima è quella che il guard solleva.

---

{% include-markdown "it/dbzero/anagrafiche/_indirizzi-obbligatori.md" %}

---

### Il ripiego vale solo se la natura lo ammette

Il ripiego lo porta il requisito: vale, e si restituisce, solo se è un tipo diverso da quello richiesto e la natura
lo ammette nel giorno dato. Altrimenti esce vuoto, e la riga si soddisfa col solo tipo:
la frase del rifiuto non propone un ripiego che il guard del tipo
([trgfn_indirizzi_soggetti_guard_tipo_indirizzo](/dbzero/anagrafiche/funzioni/trgfn_indirizzi_soggetti_guard_tipo_indirizzo))
non lascerebbe scrivere.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-mancanti-v1.sql` — il guard che legge questa funzione; il
  soggetto completo, il tipo chiesto dalla natura proposta, il ripiego riportato, la natura assente e il
  soggetto che non esiste (niente).
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-requisito-nuovo-v1.sql` (8) — un ripiego che la natura vieta
  non si propone: il mancante ha il ripiego vuoto.

---

### Note di migrazione

* 2026-11-17 — nasce estraendo dal guard la domanda «che cosa manca», per darla anche al form del cambio di
  natura.
* 2026-11-24 — gli obbligatori vengono da `anagrafiche.fn_tipo_indirizzo_obbligatorio_per_natura`, e il ripiego
  conta solo se la natura lo ammette: prima valeva com'era scritto nella riga, anche quando la natura lo vietava.
* 2026-11-29 — tipo e ripiego vengono da `anagrafiche.fn_indirizzi_obbligatori_natura`: il calcolo del ripiego esce
  da qui, risultato identico.

---

{% include-markdown "signature-core.md" %}
