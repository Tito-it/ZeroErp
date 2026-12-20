## 📘 Documentazione Concettuale – Funzione `script.fn_get_indirizzo_by_soggetto`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi del layer soggetto
> * [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — la catena fra tipi della natura di dettaglio
>
> Approfondimento viste:
>
> * [anagrafiche.vw_indirizzi_resolved_soggetto](/dbzero/anagrafiche/views/vw_indirizzi_resolved_soggetto) — la sorgente, e il tipo di ritorno
>
> Approfondimento funzioni:
>
> * [script.fn_get_indirizzo](/dbzero/script/funzioni/fn_get_indirizzo) — la risoluzione a tre livelli, che la usa come ultimo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la policy di risoluzione master/fallback

---

### 🎯 Scopo Principale

Restituisce l'indirizzo di un soggetto per il tipo chiesto, seguendo la catena fra tipi configurata per la sua natura di
dettaglio quando quel tipo manca.

---

### La catena è quella della natura

La funzione legge la natura di dettaglio del soggetto e cerca nella vista `anagrafiche.vw_indirizzi_resolved_soggetto`
l'indirizzo del tipo chiesto. Se non c'è, prova il tipo di ripiego che `config.tipi_soggetto_dettaglio_tipi_indirizzo`
indica per quella natura e quel tipo (una riga attiva e valida nel giorno operativo), e così via finché trova un
indirizzo, finisce la catena o la catena torna su un tipo già visto.

Il soggetto ha al più un indirizzo per tipo, quindi la risposta è **una riga o nessuna**. Un soggetto che non esiste, un
tipo sconosciuto o una catena che non trova niente danno zero righe: la funzione non solleva errori.

Il tipo si riconosce **per id**: il codice interno chiesto si traduce nell'id del tipo, perché la vista espone il codice
a video, che per molti tipi è diverso dal codice interno.

---

### Chi la usa

`script.fn_get_indirizzo`, come terzo e ultimo livello della sua cascata. Nessun altro oggetto del database né il backend
la chiama direttamente.

---

### ⚠️ Che cosa oggi non copre

La stessa catena fra tipi è scritta anche due volte in `script.fn_get_indirizzo`, per i livelli del ruolo, con la
matrice del tipo di ruolo al posto di quella della natura.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzi-istanza-cascata.sql` — il ripiego sul soggetto quando il ruolo non ha
  l'indirizzo, attraverso `script.fn_get_indirizzo`. Nessun test la chiama da sola.

---

### Note di migrazione

* 2026-09-23 — il tipo si confronta per id. Prima si confrontava il codice interno chiesto con il codice a video della
  vista, e per i tipi in cui i due sono diversi la funzione non trovava mai niente.

---

{% include-markdown "signature-core.md" %}
