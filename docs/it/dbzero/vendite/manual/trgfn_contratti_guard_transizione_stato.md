## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_guard_transizione_stato`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la tabella su cui è montato
> * [config.stati_doc_contratti](/dbzero/config/tabelle/stati_doc_contratti) — che cosa significa ogni stato
> * [config.transizioni_stati_contratti](/dbzero/config/tabelle/transizioni_stati_contratti) — la matrice dei passaggi
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_contratto](/dbzero/script/funzioni/fn_available_actions_contratto) — spegne «Attiva» con gli stessi motivi
> * [vendite.trgfn_contratti_freeze_listino_versione](/dbzero/vendite/funzioni/trgfn_contratti_freeze_listino_versione) — il listino all'attivazione, che parla prima
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — il verbo della cessazione, che scrive la data di fine
> * [script.fn_check_prezzi_autorizzati](/dbzero/script/funzioni/fn_check_prezzi_autorizzati) — i prezzi in attesa o rifiutati
> * [script.fn_check_indirizzi_documento_cliente](/dbzero/script/funzioni/fn_check_indirizzi_documento_cliente) — gli indirizzi che non sono del cliente
> * [script.fn_check_righe_documento](/dbzero/script/funzioni/fn_check_righe_documento) — le righe che non sono più ammesse
> * [script.fn_check_contratto_sovrapposto](/dbzero/script/funzioni/fn_check_contratto_sovrapposto) — il contratto sovrapposto
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il ciclo del contratto
> * [Linee guida SQL](/linee-guida-sql) — il ciclo di stato con la finestra di validità (§7c)

---

### 🎯 Scopo Principale

Giudica ogni cambio di stato di un contratto: se il passaggio esiste e se il contratto è pronto per farlo.

Lo stato lo scrivono solo i verbi del contratto; qui si decide se il passaggio si può fare, chiunque lo chieda.

---

### ⭐ Nessun codice di stato nel corpo

Quali passaggi esistono lo dice la matrice. Che cosa **significa** lo stato d'arrivo lo dicono le marche del vocabolario: emissione è l'attivazione, cessazione è la fine. Spostata una marca, le regole la seguono. I codici servono solo ai messaggi.

---

### Le regole

1. **Il passaggio è nella matrice**, acceso. Altrimenti `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA`.
2. **Verso la cessazione** la data di fine c'è ed è arrivata: oggi o prima. Altrimenti lo stesso errore.
3. **Verso l'attivazione** solleva il primo motivo, in quest'ordine:
   * un prezzo in attesa o rifiutato, su una riga o su un componente acceso;
   * un indirizzo d'anagrafica che non è del cliente del contratto;
   * una riga che le regole di oggi non ammettono più;
   * un contratto vincolante che si sovrappone.

I motivi sono gli stessi, nello stesso ordine, che spengono il pulsante: pulsante e guard non possono dissentire.

---

### Perché si ricontrollano cose già controllate

Cliente e righe sono già stati giudicati quando si sono scritti. Ma il cliente si cambia in bozza, un indirizzo può passare a un'altra fornitura, e se una riga è ammessa dipende dal listino e dal catalogo di oggi. L'attivazione è l'ultimo momento in cui si può ancora
correggere.

---

### ⚠️ Una data futura è una cessazione programmata

La scrive il verbo della cessazione, che lascia il contratto attivo. Lo stato lo cambierà la chiusura per scadenze quando la data arriva. Questo guard chiede la data arrivata **a chiunque** scriva lo stato.

Non rifiuta invece una data passata: quella la rifiuta il verbo, perché qui arrivano anche i contratti scaduti da giorni che il giro automatico chiude.

---

### La sovrapposizione si giudica sulle date nuove

Se nella stessa scrittura cambiano stato e date, valgono quelle nuove. Il vincolo della tabella resta la difesa dura, ma non saprebbe dire **quale** contratto è in conflitto: l'errore parlante viene da qui.

---

### ⚠️ Che cosa oggi non copre

* Il rifiuto di un passaggio non ammesso mostra l'id del contratto invece del numero (OC-10).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA` | il passaggio non è nella matrice, o si cessa senza una data arrivata |
| `E_DOC_PREZZO_PENDENTE`, `E_DOC_PREZZO_RIFIUTATO` | si attiva con un prezzo in attesa, o rifiutato |
| `E_INDIRIZZO_DOC_NON_DEL_CLIENTE` | si attiva con un indirizzo di un altro cliente |
| `E_DOC_RIGA_NON_AMMESSA` | si attiva con una riga non più ammessa |
| `E_CONTRATTO_OVERLAP_ESISTENTE` | si attiva su un periodo già occupato |

---

### Test

* `db/pgtap/vendite/test-contratti-guard-transizione-stato-v1.sql` — la matrice e la data della cessazione.
* `db/pgtap/vendite/test-contratto-stati-dal-vocabolario-v1.sql` — le regole seguono le marche.
* `db/pgtap/vendite/test-contratto-attiva-spento-se-sovrapposto-v1.sql` — il sovrapposto, nel guard e nel pulsante.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — gli indirizzi.

---

### Note di migrazione

* 2026-10-26 — i passaggi si leggono dalla matrice; la cessazione chiede la data arrivata a chiunque, senza eccezioni per il giro automatico (brief-modello-documento-vendita).
* 2026-11-14 — le condizioni si legano al significato dello stato e non al codice (brief-db-stati-documento-dal-vocabolario).

---

{% include-markdown "signature-core.md" %}
