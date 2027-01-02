## 📘 Documentazione Concettuale – Tabella `vendite.fatturazione_lotti_esiti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatturazione_lotti_gruppi](/dbzero/vendite/tabelle/fatturazione_lotti_gruppi) — il perimetro: quali documenti il lotto deve lavorare
> * [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — il giornale: che cosa è successo, tentativo per tentativo
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_segnalazioni_summary](/dbzero/vendite/views/vw_lotti_segnalazioni_summary) — il verdetto «fermo», che conta gli esiti in errore
> * [vendite.vw_lotti_gruppi_azioni](/dbzero/vendite/views/vw_lotti_gruppi_azioni) — se il documento si può togliere dal giro
>
> Approfondimento funzioni:
>
> * [vendite.fn_segna_esito_gruppo_lotto](/dbzero/vendite/funzioni/fn_segna_esito_gruppo_lotto) — scrive l'esito di un documento
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — fa uscire un documento dal giro
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — fa uscire tutti i documenti di un lotto annullato
> * [vendite.trgfn_fatturazione_lotti_esiti_uscita](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_esiti_uscita) — il divieto di rientro e il timbro dell'uscita
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il lotto e le vie d'uscita

---

### 🎯 Scopo Principale

Dice com'è andato un documento dentro un lotto: una riga per lotto e documento, che nasce quando c'è qualcosa da
dire.

Il documento si nomina con la chiave del gruppo fatturabile (`gruppo_key`), la stessa del perimetro e del giornale.
Non è una chiave esterna: è una chiave di dominio calcolata.

---

### ⭐ Due domande, due tabelle

`vendite.fatturazione_lotti_gruppi` dice **quali** documenti il lotto deve lavorare, e lì «nessuna riga» vuol dire
«nessuna restrizione». Questa tabella dice **com'è andato** ciascuno.

Sui giri mirati le due coincidono. Sui giri di massa il perimetro è vuoto, e un documento fallito non avrebbe dove
comparire. ⛔ Scrivere il perimetro anche lì non è una via: trasformerebbe ogni giro schedulato in un giro mirato.

Per questo i documenti **presi in carico** si contano qui e non sul perimetro.

---

### Gli stati di un documento

| Stato | Che cosa dice |
| --- | --- |
| `PENDING` | preso in carico, non ancora concluso. Ci torna anche il documento la cui bozza è stata cancellata insieme a quella di un altro che usciva |
| `RUNNING` | in lavorazione |
| `COMPLETED` | concluso bene |
| `ERRORE` | l'ultimo tentativo è fallito: ferma il lotto |
| `ESCLUSO` | uscito dal giro. **Terminale** |

Un tentativo successivo sullo stesso lotto **sovrascrive**: la domanda è «com'è finita», non «quante volte ci abbiamo
provato». Lo storico dei tentativi sta nel giornale del lotto.

---

### Un errore e un'uscita devono parlare

* Un `ERRORE` senza né causa né frase non si scrive: un errore muto non si può correggere.
* Un `ESCLUSO` senza motivo non si scrive, nemmeno con un motivo di soli spazi: fra un mese nessuno saprebbe spiegarlo.

Il documento uscito **conserva** causa e frase dell'errore per cui è uscito: dicono perché era rotto, mentre il motivo
dice perché lo si è tolto.

---

### ⛔ Dal giro si esce, e non si rientra

`ESCLUSO` si raggiunge in due modi: l'operatore toglie il documento dal giro, oppure si annulla il lotto, e allora
escono tutti. Il ritorno è rifiutato: per fatturare tutto insieme si annulla il lotto, si corregge il documento e si
rigenera il giro.

Un documento uscito **non si marca, non si conta e non blocca**: il marcatore lo salta, il giornale non accetta più
avvisi e critiche che lo nominano, e le critiche già scritte smettono di fermare il lotto.

Quando è uscito e chi l'ha deciso li scrive il trigger dell'uscita, non il chiamante.

---

### Chi la legge

* **Il verdetto «fermo»**: un esito in `ERRORE` ferma il lotto, anche quando nessuna segnalazione è più viva. Un lotto
  che si dichiara a posto con un documento il cui ultimo fatto è un errore lo farebbe per sottrazione.
* **«Togli dal giro»**: si tolgono solo i documenti in errore, e senza una riga qui non c'è niente da togliere.
* **La competenza**: il cruscotto mostra, per documento, com'è finito l'ultimo tentativo.

Le righe seguono il lotto: cancellato il lotto, spariscono. Il perimetro di chi legge è quello del lotto.

---

### ⚠️ Che cosa oggi non copre

* **Il timbro dell'uscita si può riscrivere a mano.** Il trigger scatta quando si nomina lo stato. Una scrittura
  diretta che tocca solo le colonne del timbro passa, anche su un documento che non è uscito (LF-1).

---

### Codici errore

* `E_LOTTO_DOC_USCITA_IRREVERSIBILE` — dal trigger dell'uscita, quando si prova a riportare indietro un documento uscito.

---

### Test

* `db/pgtap/vendite/test-lotti-gruppi-esito.sql` — il vocabolario, l'errore muto, il secondo tentativo, il lotto senza
  perimetro.
* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — l'uscita, il timbro, il rientro rifiutato, il motivo.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-09-07 — nasce separando l'esito dal perimetro, che prima stavano nella stessa tabella
  (brief-db-esito-gruppo-lotto §15).
* 2026-09-08 — arriva `ESCLUSO`, col motivo e il timbro (brief-db-uscita-documento-dal-giro).

---

{% include-markdown "signature-core.md" %}
