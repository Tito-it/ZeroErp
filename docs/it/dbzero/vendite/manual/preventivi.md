## 📘 Documentazione Concettuale – Tabella `vendite.preventivi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
> * [vendite.preventivi_indirizzi](/dbzero/vendite/tabelle/preventivi_indirizzi) — gli indirizzi congelati
> * [vendite.preventivi_riepiloghi_iva](/dbzero/vendite/tabelle/preventivi_riepiloghi_iva) — da dove vengono i totali
> * [config.stati_doc_preventivi](/dbzero/config/tabelle/stati_doc_preventivi) — gli stati
> * [config.transizioni_stati_preventivi](/dbzero/config/tabelle/transizioni_stati_preventivi) — i passaggi ammessi
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda che emette
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi](/dbzero/vendite/views/vw_preventivi) — quale revisione è quella valida
> * [vendite.vw_preventivi_lista](/dbzero/vendite/views/vw_preventivi_lista) — la lista
>
> Approfondimento funzioni:
>
> * [vendite.fn_cambia_stato_preventivo](/dbzero/vendite/funzioni/fn_cambia_stato_preventivo) — il verbo di stato
> * [vendite.fn_annulla_preventivo](/dbzero/vendite/funzioni/fn_annulla_preventivo) — l'annullo
> * [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo) — la revisione
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — la merce verso l'ordine
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — il preventivo dall'inizio alla fine
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — le regole comuni a tutti i documenti
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — perché ogni istanza ha il suo billing account

---

### 🎯 Scopo Principale

È la testata del preventivo: l'offerta fatta a un cliente, con le sue condizioni, la validità, lo stato e i totali.

---

### Dove va un preventivo accettato

Ogni riga va da una parte sola, secondo la sua natura di vendita:

* la **merce** in un ordine;
* i **servizi una tantum** in una commessa.

Quando non resta niente da smistare il preventivo diventa `EVASO`; se un annullo a valle libera una riga, torna accettato. ⚠️ Dal preventivo
non nasce una fattura: la fattura nasce dalle attività fatturabili della commessa, o dal ciclo ordine e bolla.

---

### Lo stato passa da una porta

* Un preventivo nasce nello **stato iniziale** del vocabolario. Chi lo inserisce può tacerlo; se ne indica un altro, l'inserimento è rifiutato
  (`E_DOC_STATO_INIZIALE_NON_VALIDO`).
* ⛔ Lo stato non si scrive con un aggiornamento diretto: lo scrive solo un verbo, attraverso la porta comune dei documenti.
* I passaggi manuali li fa `vendite.fn_cambia_stato_preventivo`, e l'annullo `vendite.fn_annulla_preventivo`. La scadenza e l'andata e
  ritorno fra accettato ed evaso li fanno dei processi.
* Che il passaggio sia ammesso, e a quali condizioni, lo dicono i guard della tabella, per qualunque strada.

---

### Che cosa si ferma fuori bozza

| Che cosa | Quando si può cambiare |
| --- | --- |
| numero, utility, emittente | mai, nemmeno in bozza |
| cliente, istanza, data, valuta, termine di pagamento, validità | solo in bozza |
| mese di competenza, dati liberi | anche da emesso e da accettato |
| fatturazione immediata | finché il preventivo non è in una commessa aperta |

Mese di competenza e fatturazione immediata restano aperti perché si decidono all'accettazione, non in bozza.

Righe, componenti e indirizzi seguono la stessa regola: si toccano solo in bozza.

---

### Cliente, istanza e utility: una terna sola

Il preventivo è intestato a un billing account, e tutti e tre i valori sono obbligatori. Il billing account deve essere **quello della
coppia** istanza e utility: lo garantisce una chiave esterna sui tre valori insieme. Prima di lei parla un guard che sa dire il motivo, se
quella coppia non ha un billing account.

In un'attività senza forniture l'istanza c'è lo stesso: è un contenitore tecnico.

In bozza il cliente si può cambiare dentro la stessa utility. Gli indirizzi presi dall'anagrafica del cliente di prima si tolgono da soli,
e quello di default si riprende dal nuovo.

---

### L'azienda che emette

Se chi inserisce non la indica, è l'azienda su cui l'operatore sta lavorando. Chi lavora su «tutte le aziende», o scrive fuori da una
sessione, deve indicarla: altrimenti l'inserimento si ferma.

Deve essere la stessa azienda del billing account, e non si cambia più. ⛔ Nemmeno con una revisione, che la copia: se è sbagliata si annulla
il preventivo e se ne crea uno nuovo.

---

### ⭐ La revisione valida si calcola, non si scrive

Le revisioni hanno lo stesso numero e un `rev` diverso, e la coppia è unica. Quale sia quella valida **non è una colonna**: la calcola
`vendite.vw_preventivi`. Così, quando una revisione si annulla, la precedente torna valida da sola, senza un flag da riallineare.

Chi somma o conta preventivi deve guardare solo le revisioni valide, o conta due volte la stessa offerta.

---

### Validità

«Valido al» è l'**ultimo giorno valido**. Senza, il preventivo non scade mai. Con la validità finita non si emette e non si accetta, anche
prima che il giro notturno lo porti a `SCADUTO`.

---

### I totali sono una conseguenza

Li riscrive il trigger delle righe, dal riepilogo IVA. ⛔ Non si scrivono a mano.

---

### La fatturazione immediata

Dice su quale corsia va il preventivo una volta in commessa: fatturazione subito, o nel giro del mese di competenza. Su un preventivo già in
una commessa aperta il cambio non avrebbe più effetto, e si rifiuta. Il mese di competenza è sempre il primo giorno del mese.

---

### Quando si può cancellare

Solo una **bozza senza righe attive**. Un documento uscito dalla bozza si annulla e resta con la sua storia. Nemmeno una bozza vuota si
cancella se qualcosa dichiara di nascere da lei, per esempio una pratica collegata, un ordine o una stampa.

Modifiche e cancellazioni lasciano la versione di prima nello storico.

---

### ⚠️ Che cosa oggi non copre

* **Nessun guard guarda se la revisione è superata.** Con due revisioni emesse dello stesso numero, anche quella vecchia si può accettare,
  smistare e revisionare. Che sia superata lo dice solo la vista (PR-4).
* **I totali non contano le righe con quantità negativa**, che pure si possono salvare (PR-1).

---

### Codici errore

I più frequenti fra quelli che la tabella solleva. Quelli dei passaggi di stato sono nelle pagine dei guard.

| Codice | Quando |
| --- | --- |
| `E_EMITTENTE_NON_RISOLTO` | nessuna azienda indicata, e nessuna ricavabile dalla sessione |
| `E_DOC_EMITTENTE_IMMUTABILE`, `E_DOC_UTILITY_IMMUTABILE`, `E_CODICE_NON_MODIFICABILE` | si cambia l'azienda, la utility o il numero |
| `E_DOC_EMITTENTE_BA_INCOERENTE` | l'azienda non è quella del billing account |
| `E_PREV_UTILITY_ISTANZA_INCOERENTE` | istanza e utility non hanno un billing account insieme |
| `E_DOC_CLIENTE_FUORI_BOZZA`, `E_DOC_CONDIZIONI_FUORI_BOZZA`, `E_DOC_IDENTITA_FUORI_BOZZA`, `E_DOC_CHIUSO` | si cambia la testata fuori dagli stati ammessi |
| `E_FATT_IMMEDIATA_NON_MODIFICABILE` | il preventivo è già in una commessa aperta |
| `E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`, `E_SORG_ORIGINE_REFERENZIATA` | cancellazione non ammessa |

---

### Test

* `db/pgtap/vendite/test-trgfn-preventivi-default-emittente-e-guard-coerenza.sql` — emittente di default e coerenza della coppia.
* `db/pgtap/vendite/test-doc-emittente-utility-fermi-v1.sql` — utility ed emittente fermi, il cliente che si cambia in bozza.
* `db/pgtap/vendite/test-delete-testate-solo-bozza-vuota-v1.sql` — la cancellazione.
* `db/pgtap/rls/test-rls-preventivi-ef-whitelist-write.sql` — il perimetro delle aziende.

---

### Note di migrazione

* 2026-05-01 — istanza ed emittente diventano obbligatori.
* 2026-05-15 — sparisce il flag persistito della revisione attiva, col suo indice: la revisione valida si calcola.
* 2026-10-08 — il billing account diventa obbligatorio: istanza e billing account nascono insieme, e il preventivo a un cliente «non ancora
  cliente» non esiste più (brief-db-istanza-nasce-col-ba).
* 2026-10-24 — lo stato passa dalla porta comune dei documenti.

---

{% include-markdown "signature-core.md" %}
