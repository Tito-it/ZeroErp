## 📘 Documentazione Concettuale – Funzione `vendite.fn_emit_attivita_fatturabili_da_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe da emettere
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività fatturabili prodotte
> * [vendite.commesse_sorgenti](/dbzero/vendite/tabelle/commesse_sorgenti) — la sorgente ROOT, obbligatoria
>
> Approfondimento viste:
>
> * [vendite.vw_commesse_attivita_emittibilita](/dbzero/vendite/views/vw_commesse_attivita_emittibilita) — la classe d'emittibilità di ogni riga
>
> Approfondimento funzioni:
>
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — il cancello prima: quali commesse visitare
> * [vendite.fn_classe_emittibilita_per_giro](/dbzero/vendite/funzioni/fn_classe_emittibilita_per_giro) — la classe vista dal lotto che gira
> * [vendite.fn_lotto_da_emit_batch](/dbzero/vendite/funzioni/fn_lotto_da_emit_batch) — il lotto, dal marchio del giro
> * [vendite.fn_gruppo_fatturabile_key_di_attivita](/dbzero/vendite/funzioni/fn_gruppo_fatturabile_key_di_attivita) — la chiave dei gruppi richiesti
> * [vendite.fn_select_attivita_fatturabili](/dbzero/vendite/funzioni/fn_select_attivita_fatturabili) — il passo dopo: che cosa il lotto fattura
> * [vendite.fn_riga_documento_dell_attivita](/dbzero/vendite/funzioni/fn_riga_documento_dell_attivita) — la riga di documento da cui vengono le note
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il giro di fatturazione
> * [Righe del documento](/guide/righe-del-documento) — descrizione e note lungo la catena

---

### 🎯 Scopo Principale

Emette le righe di una commessa: per ognuna crea, o aggiorna, la sua attività fatturabile, e segna la riga `EMESSA`. È il primo
passo del giro di fatturazione, il «pull».

Restituisce quante righe erano candidate, quante attività ha inserito e quante ha aggiornato. Una prova a secco conta senza scrivere.

---

### Una attività fatturabile per riga di commessa

L'attività punta la sua riga di commessa con una chiave obbligatoria e unica, e la sua provenienza è quella della riga: non ha una
provenienza propria.

⭐ La riga già emessa si ritrova da quel legame, non dalla chiave del push, che può cambiare forma sotto una riga già emessa. Un
secondo giro aggiorna l'attività invece di crearne un'altra. Se l'attività è già in una fattura, l'emissione si ferma.

---

### Quali righe prende

La classe di ogni riga la dice `vendite.vw_commesse_attivita_emittibilita`; qui non si riscrive il criterio.

* `PRONTA` entra.
* `TRATTENUTA` **soltanto dal lotto che sta girando** entra: è il suo documento di un tentativo fallito, da riprendere al rilancio.
  Trattenuta da un altro lotto in gioco, resta fuori.
* `NON_APPROVATA` e `RIFIUTATA` entrano solo se chi chiama lo chiede.

⭐ L'eccezione per il proprio lotto sta in `vendite.fn_classe_emittibilita_per_giro`, la stessa che legge la scoperta delle commesse.
Senza un giro dichiarato nessuna eccezione si applica, e le righe trattenute restano tutte fuori: è la risposta prudente.

Che la commessa sia in uno stato emittibile non lo controlla questa funzione: lo guarda la scoperta, che sceglie quali commesse
visitare.

---

### Il marchio del giro

Ogni attività emessa riceve il marchio del giro che la consegna (`emit_batch_id`), anche quando c'era già e si aggiorna. È ciò che la
selezione cerca: un lotto fattura solo ciò che il **suo** pull ha consegnato.

⚠️ Non è il lucchetto (`lock_batch_id`). Il lucchetto dice chi la sta lavorando e si azzera quando l'attività si libera; il marchio
dice chi l'ha consegnata, e sopravvive. Un aggiornamento senza giro tiene il marchio di prima.

---

### L'emissione mirata

Chi chiama può restringere l'emissione a un elenco di gruppi fatturabili. La commessa tiene insieme documenti diversi: chiedere
«fattura solo il preventivo» senza questo filtro porterebbe fuori da «Da emettere» anche le righe del contratto.

Nessun elenco vuol dire nessuna restrizione; un elenco vuoto non prende niente; una chiave che non esiste non prende niente e non è
un errore.

⚠️ **Filtrare qui non basta.** Le attività **già esistenti**, rimaste da un altro giro, le filtra
`vendite.fn_select_attivita_fatturabili`. I due filtri lavorano su cose diverse e servono entrambi.

---

### Che cosa l'attività eredita dalla riga

* **Il prezzo e la sua storia**: il prezzo, il blocco, il prezzo di partenza, la variazione applicata, la promozione, il contratto,
  la riga di listino, le categorie del cliente in quel momento. Così si sa da dove viene il prezzo anche a livello di fattura.
  Finché l'attività non è fatturata, una nuova emissione li riallinea alla riga.
* **La natura e la riga rettificata.** ⭐ La natura deve arrivare fino alla testata della fattura: se si fermasse qui, fatture e note di
  credito finirebbero sullo stesso documento. Una nuova emissione rimette la natura della commessa, e toglie quella che il segno
  del documento aveva deciso.
* **Il tipo di movimento**, che tiene oneri e rettifiche fuori dal conto della merce.
* **La descrizione e il nome del kit**, come li porta la riga di commessa.

---

### Le note di riga

Le note stampate e non stampate della riga di documento da cui l'attività nasce si copiano sull'attività. Da lì le porta in fattura
`vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura`.

* Il pezzo di un kit cita la riga del kit ma non **è** quella riga: le note del kit le porta come note del kit, e in fattura vanno
  sulla sua testa.
* Una riga senza riga di documento (un consumo, un onere a mano, una rettifica) non ha note da portare.

⭐ Le note si fermano all'emissione. Una nuova emissione toglie quelle che l'attività aveva e le ricopia come sono in quel momento sul
documento: una nota aggiunta a mano sull'attività si perde.

---

### ⚠️ Che cosa oggi non copre

* **Consegna al lotto anche righe che quel lotto non può fatturare.** Prende tutte le righe pronte della commessa, senza guardare il
  tipo di documento del lotto, la sua competenza né il posticipo. La selezione invece li guarda: le righe di un altro tipo, di un
  mese successivo o rimandate restano `EMESSA`, col marchio di un lotto che non le fattura, e nessun altro giro le cerca. Si
  recuperano a mano con «Riporta da emettere» (CO-1).
* **Non ricontrolla la riga prima di marcarla.** Le righe di commessa si leggono senza bloccarle, e il passaggio a `EMESSA` non
  chiede che siano ancora `NON_EMESSA`. Una riga annullata o ritirata nel frattempo viene emessa lo stesso (CO-3).
* **Una commessa coi soli oneri non si emette.** Serve una sorgente `ROOT`, che nasce solo da un documento. Il rifiuto è
  `E_VALORE_MANCANTE`, e non spiega il rimedio (CO-7).
* **La commessa che non si vede** risponde `E_VALORE_MANCANTE`, «dato obbligatorio», e non che non è stata trovata (CO-6).
* **Il contatore delle righe saltate vale sempre zero**: nessun ramo lo aumenta (CO-14).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — manca la commessa.
* `E_VALORE_MANCANTE` — la commessa non c'è o non si vede, oppure non ha la sorgente `ROOT`.
* `E_RIGA_GIA_FATTURATA` — una riga da emettere ha l'attività già in una fattura.

---

### Test

* `db/pgtap/vendite/test-pull-non-prende-trattenuti-v1.sql` — le righe trattenute da altri, le proprie al rilancio, il percorso
  intero dalla scoperta all'emissione.
* `db/pgtap/vendite/test-emissione-mirata-gruppi-fatturabili-v1.sql` — i gruppi richiesti.
* `db/pgtap/vendite/test-af-emit-batch-marchio-v1.sql` — il marchio del giro.
* `db/pgtap/vendite/test-fn-emit-attivita-propaga-audit-pricing-v1.sql` — la storia del prezzo.
* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` e `test-righe-catena-kit-v1.sql` — descrizione, note e kit.

---

### Note di migrazione

* 2026-07-27 — arriva l'emissione mirata (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-08-18 — propaga natura e riga rettificata (brief-design-note-credito-resi).
* 2026-09-04 — nasce il marchio del giro: prima un lotto prendeva tutto ciò che era libero, anche le righe di una commessa che il
  suo pull aveva respinto (brief-residuo-fatturabili-e-bandiere-esito-parziale).
* 2026-09-12 — l'eccezione per il proprio lotto passa all'helper condiviso con la scoperta: le due copie si erano sfilate, e al
  rilancio la scoperta scartava i propri documenti (brief-db-rilancio-step-non-rivede-le-proprie-commesse).
* 2026-11-07 — l'attività perde la provenienza propria, e si ritrova dalla riga di commessa
  (brief-db-sorgente-documento-e-riga).
* 2026-12-10 — porta il nome e le note del kit sui suoi pezzi.

---

{% include-markdown "signature-core.md" %}
