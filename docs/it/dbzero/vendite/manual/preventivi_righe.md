## 📘 Documentazione Concettuale – Tabella `vendite.preventivi_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la testata
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — i componenti, se la riga è un kit
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
> * [config.nature_vendita](/dbzero/config/tabelle/nature_vendita) — merce o servizio, e dove va la riga
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_dettaglio](/dbzero/vendite/views/vw_preventivi_righe_dettaglio) — le righe da mostrare
> * [vendite.vw_preventivi_smistamento_righe](/dbzero/vendite/views/vw_preventivi_smistamento_righe) — dove è finita ogni riga
>
> Approfondimento funzioni:
>
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — dalla quantità dell'operatore a quella di base
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — la natura, copiata e congelata
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — la riga ferma in attesa del prezzo
> * [script.trgfn_righe_default_posizione_descrizione](/dbzero/script/funzioni/trgfn_righe_default_posizione_descrizione) — posizione e descrizione
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — il controllo sui prezzi prima di emettere e accettare
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — le righe del preventivo
> * [Le righe del documento](/guide/righe-del-documento) — le regole comuni a tutti i documenti
> * [Gestione listini](/guide/gestione-listini) — il prezzo e la sua approvazione

---

### 🎯 Scopo Principale

Sono le voci del preventivo: articolo, quantità, prezzo, sconto e IVA, con ciò che serve a sapere dove andrà la riga e da dove viene il suo
prezzo.

---

### La natura decide la destinazione

La riga copia la **natura di vendita** dall'articolo quando nasce, o quando l'articolo cambia, e poi la tiene ferma: non si scrive a mano, e
se domani l'articolo cambia natura la riga già scritta non si muove.

* Merce: va in un **ordine**.
* Servizio una tantum: va in **commessa**.
* ⛔ Servizio ricorrente: qui non entra, serve un'offerta commerciale. Non entrano nemmeno un articolo che si vende solo dentro un kit e un
  kit senza componenti.

Una riga senza natura, di prima che la natura esistesse, si tratta come un servizio.

---

### ⭐ La quantità si scrive in un verso solo

L'operatore scrive la quantità **nell'unità che ha scelto** (due scatole). Il database ne ricava quella di base (dodici pezzi) col fattore di
conversione, e fotografa il fattore sulla riga: se il catalogo cambia, la riga non si muove.

⚠️ La quantità di base non si calcola da nessun'altra parte. Se anche il chiamante moltiplicasse per il fattore, la quantità risulterebbe
moltiplicata due volte.

La quantità dell'operatore è sempre obbligatoria: un preventivo non aspetta una quantità da una lettura o da un consumo.

Può essere **negativa**, per uno storno; vietato è solo lo zero. ⚠️ Non tutti la contano: vedi in fondo.

---

### Posizione e descrizione

La posizione la assegna il database, in coda, anche se chi scrive ne passa una; è unica nel preventivo, e dopo una cancellazione le righe si
rinumerano. Si cambia solo scambiando due righe vicine.

La descrizione c'è sempre: una riga che nasce senza prende quella dell'articolo.

---

### Il prezzo porta la sua storia

Accanto al prezzo ci sono l'origine, la versione e la riga di listino e il contesto con cui è stato trovato. Se il prezzo cambia e nessuno
dichiara una provenienza nuova, quella vecchia decade e il prezzo diventa `MANUALE`: non si può far passare per prezzo di listino un prezzo
ritoccato.

Sulla riga di un kit il prezzo è la somma dei componenti attivi, e lo riscrive il trigger: l'origine è `COMPONENTI`.

---

### Il prezzo fuori dai limiti

Un prezzo oltre i limiti dell'operatore può chiedere l'approvazione: la riga porta lo stato e la pratica.

* **In attesa**, la riga è ferma: si possono toccare solo la posizione, i dati liberi e l'approvazione stessa. Il responsabile decide sulla
  riga esatta che gli è stata proposta.
* **In attesa o rifiutato**, su una riga attiva, ferma tutto il preventivo: non si emette e non si accetta.

---

### La data chiesta dal cliente

È solo la richiesta: su un preventivo non c'è ancora niente da confermare. Non può venire prima della data del preventivo. Viaggia con la
riga nella revisione e nell'ordine, tranne quando è già passata: lì arriva vuota.

---

### ⚠️ La riga si ricopia in due posti

La revisione e lo smistamento verso l'ordine copiano la riga con un elenco esplicito di colonne. Una colonna nuova su questa tabella non
passa finché non la si nomina, e si perde senza un errore. Per la revisione lo presidia un test, che vuole ogni colonna copiata o
dichiarata esclusa.

---

### Da dove viene la riga

Una riga nata da una revisione dichiara la revisione e la riga da cui è stata copiata. Una riga scritta a mano non dichiara niente. Un
preventivo le cui righe sono l'origine di altre non si cancella.

---

### Spegnere non è cancellare

Una riga spenta resta nel preventivo ma non conta: né nei totali, né all'emissione, né nello smistamento. ⛔ Non si spegne una riga che ha
ancora note, componenti attivi o una riga d'ordine nata da lei. Un componente obbligatorio non si spegne da solo: la riga di un kit che ne ha si
cancella, non si spegne.

Le righe si toccano solo finché il preventivo è in bozza.

---

### ⚠️ Che cosa oggi non copre

* **La riga con quantità negativa è viva per alcuni e inesistente per altri.** Si salva, si vede col suo importo e conta come riga attiva
  all'emissione. Ma non entra nel riepilogo IVA e nei totali (PR-1), non passa nella revisione e non arriva in commessa (PR-2). Se è merce,
  ferma la generazione dell'ordine, che vuole quantità positive.
* **Lo sconto non arriva in commessa.** L'invio porta il prezzo unitario della riga senza lo sconto; l'ordine invece lo riceve (TR-1).

---

### Codici errore

I più frequenti fra quelli che la tabella solleva.

| Codice | Quando |
| --- | --- |
| `E_VENDITA_RIGA_RICORRENTE_USA_OFFERTA` | l'articolo è un servizio ricorrente |
| `E_RIGA_NATURA_VENDITA_IMMUTABILE` | si scrive a mano la natura di vendita |
| `E_RIGA_PREZZO_PENDENTE` | si modifica una riga col prezzo in attesa |

Gli altri (lucchetto fuori bozza, data di consegna, conversione mancante) sono nelle pagine dei rispettivi guard.

---

### Test

* `db/pgtap/vendite/test-refactor-qta-operativa-preventivi-v1.sql` — la quantità derivata in un verso solo.
* `db/pgtap/vendite/test-righe-natura-vendita-congelata-v1.sql`, `db/pgtap/vendite/test-preventivi-righe-guard-natura-ricorrente-v1.sql` —
  la natura.
* `db/pgtap/vendite/test-fn-crea-revisione-preventivo-riga-completa-v1.sql` — l'elenco delle colonne copiate.
* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — la provenienza del prezzo.
* `db/pgtap/vendite/test-preventivi-approvazione-prezzo.sql` — il prezzo in attesa.
* `db/pgtap/vendite/test-righe-posizione-in-coda-v1.sql` — la posizione.

---

### Note di migrazione

* 2026-05-31 — la quantità si deriva solo nel trigger: prima anche il backend moltiplicava per il fattore.
* 2026-09-14 — la data chiesta dal cliente e le marche di approvazione sopravvivono alla revisione.
* 2026-12-08 — la posizione la assegna il database; prima era un numero libero, senza unicità.

---

{% include-markdown "signature-core.md" %}
