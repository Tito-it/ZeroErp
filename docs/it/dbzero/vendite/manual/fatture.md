## 📘 Documentazione Concettuale – Tabella `vendite.fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i criteri di numerazione
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe, ognuna con le attività che aggrega
> * [vendite.fatture_riepiloghi_iva](/dbzero/vendite/tabelle/fatture_riepiloghi_iva) — i riepiloghi IVA
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — il piano rate
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio
> * [vendite.fatture_rettifiche](/dbzero/vendite/tabelle/fatture_rettifiche) — quale fattura corregge una nota di credito
> * [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il saldo degli arrotondamenti
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — il vocabolario degli stati
> * [config.nature_doc_fiscale](/dbzero/config/tabelle/nature_doc_fiscale) — fattura, nota di credito, nota di debito
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — il canale
> * [config.modalita_pagamento](/dbzero/config/tabelle/modalita_pagamento) · [config.termini_pagamento](/dbzero/config/tabelle/termini_pagamento) — come e quando si paga
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il pagante
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — il reseller
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — l'azienda del billing account, che emette la fattura
>
> Approfondimento viste:
>
> * [vendite.vw_fatture_lista](/dbzero/vendite/views/vw_fatture_lista) — la lista delle fatture
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_fattura_header](/dbzero/vendite/funzioni/fn_get_or_create_fattura_header) — crea la testata
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — i totali, l'arrotondamento, la fattura di minimo
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — assegna il numero
> * [vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto) — cambia la data, e rifà il piano rate
> * [vendite.trgfn_fatture_guard_numero_fiscale](/dbzero/vendite/funzioni/trgfn_fatture_guard_numero_fiscale) · [vendite.trgfn_fatture_guard_data_numerata](/dbzero/vendite/funzioni/trgfn_fatture_guard_data_numerata) · [vendite.trgfn_fatture_numerata_non_annulabile](/dbzero/vendite/funzioni/trgfn_fatture_numerata_non_annulabile) — che cosa si ferma quando c'è un numero
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — la fattura è emessa dall'azienda del suo cliente
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il processo, dalla commessa al documento
> * [Legami della fattura](/guide/legami-della-fattura) — che cosa può stare attaccato a una fattura
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — il canale d'origine e le vesti di chi legge

---

### 🎯 Scopo Principale

La **testata del documento fiscale di vendita**: fattura, nota di credito o nota di debito. Porta l'identità fiscale (registro, anno, serie,
numero), lo stato, chi emette e chi paga, le condizioni di pagamento e i totali, e raccoglie righe, riepiloghi IVA, rate e indirizzi.

`uid` è l'identificativo applicativo del documento, univoco.

---

### Come nasce e come avanza

1. **Nasce in bozza**, dalla pipeline a lotti, una per chiave di documento: la crea solo
   `vendite.fn_get_or_create_fattura_header`. Lo stato iniziale lo mette un trigger, letto dal vocabolario.
2. **Si riempie**: righe, riepiloghi IVA, totali, rate, e le fotografie di indirizzi e intestazione.
3. **Prende il numero**, se il documento è coerente.
4. **Esce**: i tentativi di invio dicono se è partita e se è inviata.

Gli stati sono in `config.stati_doc_fiscale`; i passaggi ammessi in una matrice, e li scrivono solo i verbi.

---

### Il numero, e che cosa si ferma quando c'è

Il registro dice i criteri di numerazione. Registro, anno, serie e numero sono univoci insieme, **solo** quando il numero c'è: le bozze non
ne hanno.

⭐ **Il discriminante è «ha un numero», non lo stato.** Il numero si assegna mentre la fattura è ancora emessa, e lo stato definitivo arriva
dopo: una soglia scritta sugli stati lascerebbe una finestra in cui il documento ha un numero fiscale ed è ancora modificabile.

Una fattura numerata:

* **non si cancella** e non cambia registro, anno, serie o numero. Una sola porta, la procedura di recupero dei numeri, può riportare il
  numero a vuoto;
* **non si annulla**;
* **non cambia data.**

⚠️ La fotografia dell'intestazione (le due parti) si ferma invece col **congelamento**, che dipende dallo stato. Il congelamento sulla testata
copre **solo** quelle due colonne: i totali non sono protetti da un trigger.

---

### Canale e natura sono due cose diverse

* **Canale** (`tipo_doc_fiscale_id`): front office e back office sono **solo un esempio**. Ogni azienda può usare quel campo per un asse suo
  (area, marchio, mandante), e nessuna logica deve dedurne qualcosa.
* **Natura** (`natura_doc_id`): fattura, nota di credito, nota di debito. È la legge, non una scelta dell'azienda. Il vocabolario è neutro: il
  tipo di documento della fattura elettronica sta nei metadati della natura.

⛔ **La natura non si cambia dopo la nascita**: è nella chiave che decide quali attività stanno insieme. Prima della numerazione si verifica
che vada d'accordo col segno: una nota di credito non ha un **totale del documento** positivo, gli altri documenti non lo hanno negativo.

**Il legame fra nota di credito e fattura corretta** sta su due livelli: da riga a riga, che è la fonte da cui si copiano sconto, IVA e
periodo; e da documento a documento (`vendite.fatture_rettifiche`), che è una **proiezione** del legame di riga e non una seconda
verità.

---

### Chi emette e chi paga

* **L'emittente è sempre l'azienda del billing account.** Lo tiene lo stesso guard degli altri documenti di vendita, quando la fattura nasce o
  cambia conto o emittente, anche in bozza: un'azienda diversa è rifiutata con `E_DOC_EMITTENTE_BA_INCOERENTE`, che nomina la fattura e le
  due aziende. Anche il registro dev'essere del suo emittente, se ne ha uno.
* **Il billing account** è quello di fatturazione: in una gerarchia è il padre.
* **La utility** viene dal conto dell'attività, quindi non si ricava dal billing account della testata.
* **Il reseller**, facoltativo, è quello del billing account di fatturazione.

---

### La data del documento

La scrivono due funzioni, e nessun'altra: la creazione della testata, e `vendite.fn_imposta_data_documento_lotto` quando l'operatore la
ridichiara. Il valore viene dalla politica del registro, che una data dichiarata sul lotto può scavalcare.

⚠️ Il default della colonna è la data operativa. È **inerte** sul percorso reale, dove la data si passa sempre; serve perché la tabella non
dichiari una cosa diversa da quella che succede, e chi scrive una fixture lo usa davvero.

⚠️ **Cambiare la data significa rifare il piano rate.** Le scadenze si calcolano da lì, prima del numero. La coerenza chiesta alla
numerazione guarda la **somma** delle rate, che non cambia: una data nuova con rate vecchie passerebbe in silenzio. ⭐ Per questo la data si
ridichiara **solo** dal suo verbo, che rigenera le rate, e mai con un aggiornamento diretto.

`competenza_mese` è il mese di competenza del documento: si scrive alla nascita e non si insegue.

---

### Le condizioni di pagamento

Termine e modalità arrivano dalla catena unica delle condizioni, e sono nella chiave del documento: attività con condizioni diverse
finiscono su due fatture. `termine_pagamento_snapshot` conserva i **valori** del termine applicato, scritti insieme alle rate.

---

### I totali

Li scrive `vendite.fn_ricalcola_totali_fattura`, dai riepiloghi IVA e dai fondi.

* **Totale documento**: imponibile più imposta. Dice il segno del documento.
* **Totale a pagare**: totale documento, più fondi, più arrotondamento precedente e attuale. È ciò che si chiede al cliente, e può scendere
  sotto zero senza che cambi la natura del documento.
* **Arrotondamento precedente** è il riporto delle altre fatture dell'ambito, **attuale** è ciò che serve a rendere tondo il totale a pagare.
  Insieme sono il contributo della fattura al saldo dell'ambito. Le funzioni che leggono e scrivono il saldo non lo bloccano: non si
  chiamano da sole.

⚠️ **`minimo` non è un'opzione che qualcuno accende**: è calcolato, confrontando il totale a pagare con le due soglie dell'azienda per
l'utility. Dice quali documenti si riportano sulla fattura successiva, e ci rientrano **anche i piccoli crediti**.

---

### Da quale documento nasce: di norma da nessuno

La testata ha le colonne del modello della provenienza, ma **di norma sono vuote**: una fattura aggrega le attività di più documenti, e
l'origine si legge dalla catena delle sue **righe**, attraverso le attività che ogni riga aggrega e la riga di commessa di ciascuna
(`vendite.fn_fattura_origini`). La provenienza della testata non è una chiave d'idempotenza: non c'è un vincolo unico.

---

### Canale di origine, e che cosa vede il cliente

`canale_origine` dice da dove nasce il documento e non cambia mai (`E_CANALE_ORIGINE_IMMUTABILE`). Le fatture della pipeline nascono come
`ADMIN`, il default. Il negozio emette **ricevute**, in una tabella sua ([shop.ricevute](/dbzero/shop/tabelle/ricevute)).

Il canale **non decide chi vede la fattura**. L'operatore vede quelle delle sue aziende; il cliente quelle dei suoi conti, e solo se sono
**inviate**: è la stessa regola con cui esce il PDF.

---

### Errori bloccanti e storico

* **`critical`** dice che la fattura ha errori gravi ancora aperti nel suo registro. Una fattura così resta indietro quando il lotto avanza.
* **Storico**: modifiche e cancellazioni lasciano una versione, dall'emissione in poi.

---

### ⚠️ Che cosa oggi non copre

* **I totali di una fattura congelata.** Nessun trigger li ferma, e la funzione che li ricalcola non guarda la soglia (FA-1).
* **Colonne che nessuno riempie.** Il bollo e la data di contabilizzazione si mostrano, ma nessuna funzione del database li calcola. Il
  cambio si scrive sempre a 1.

---

### Codici errore

* `E_FATTURA_NUMERATA_NON_CANCELLABILE`, `E_FATTURA_NUMERO_NON_MODIFICABILE`, `E_FATTURA_NON_ANNULLABILE`,
  `E_FATTURA_DATA_NON_MODIFICABILE` — la fattura ha un numero.
* `E_DOC_EMITTENTE_BA_INCOERENTE`, `E_FATTURA_REGISTRO_EMITTENTE_INCOERENTE` — l'azienda non è quella del conto, o il registro è di un'altra.
* `E_COLONNA_NON_MODIFICABILE` — la natura del documento.
* `E_CANALE_ORIGINE_IMMUTABILE` — il canale d'origine.

---

### Test

* `db/pgtap/vendite/test-fatture-guard-emittente-ba-v1.sql` — l'azienda del cliente, anche in bozza.
* `db/pgtap/vendite/test-data-documento-v1.sql` — la politica della data, e la data ferma dopo il numero.
* `db/pgtap/vendite/test-testata-dopo-emissione-v1.sql` — la testata dopo l'emissione.

---

### Note di migrazione

* 2026-04-20 — arriva `canale_origine`.
* 2026-07-31 — si ritirano `giorni_pagamento` e `fine_mese`: il termine di pagamento è l'unico meccanismo.
* 2026-08-18 — arriva `natura_doc_id`, con la nota di credito dichiarata dalla natura e non dal
  canale (brief-design-note-credito-resi).
* 2026-08-25 — la data la scrive il calcolo della politica del registro, il default passa dalla data di sessione alla data operativa, e
  la data di una fattura numerata si ferma (brief-db-numerazione-data-documento-e-sequenza).
* 2026-11-07 — la provenienza della testata passa al modello: la chiave testuale
  diventa la coppia tipizzata `sorgente_id` / `sorgente_uid` col guard unico; l'indice
  univoco che la presentava come chiave d'idempotenza non c'è più
  (brief-db-sorgente-documento-e-riga).
* 2026-11-26 — la fattura monta il guard dell'azienda del billing account; prima era l'unico documento di
  vendita senza.

---

{% include-markdown "signature-core.md" %}
