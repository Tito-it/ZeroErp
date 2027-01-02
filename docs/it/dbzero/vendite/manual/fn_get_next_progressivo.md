## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_next_progressivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori, e la regola che non li lascia arretrare
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la politica di azzeramento
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_pavimento_data_documento](/dbzero/vendite/funzioni/fn_get_pavimento_data_documento) — la prima data ammessa, e perché
> * [vendite.fn_blocca_sequenza_progressivo](/dbzero/vendite/funzioni/fn_blocca_sequenza_progressivo) — la fila della sequenza, in una sede sola
> * [vendite.fn_seme_secchio_progressivo](/dbzero/vendite/funzioni/fn_seme_secchio_progressivo) — da che numero parte un contatore nuovo
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — chi numera una fattura
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — chi numera gli altri documenti
> * [vendite.trgfn_registri_fatturazione_progressivi_guard_non_arretra](/dbzero/vendite/funzioni/trgfn_registri_fatturazione_progressivi_guard_non_arretra) — il guard della tabella, che prende la stessa fila
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — il motore dei registri

---

### 🎯 Scopo Principale

Consegna il prossimo numero di un registro e di una serie, e lo rifiuta se la data del documento è troppo vecchia.

Sono due mestieri nello stesso atto, sotto lo stesso lucchetto: il **contatore** e il **cancello** sulla data. È il motore
unico, per le fatture e per ogni altra famiglia di documento.

---

### Che cosa si manda

| Argomento | Significato |
| --- | --- |
| registro | il sezionale che numera |
| data | la data del documento: decide l'anno del contatore e si confronta col cancello |
| competenza | il mese di competenza, per il limite di emissione. Obbligatorio da passare; vuoto vuol dire «non la so», e si ripiega sul mese della data |
| serie | **già risolta** da chi chiama |
| documento | l'id del documento, solo per il bersaglio dell'errore. Il nome del parametro dice «fattura», ma vale per ogni famiglia |
| famiglia | la famiglia del documento. Se non si passa è la fattura. Cambia solo gli errori |

⚠️ **La serie arriva già risolta.** Qui vuota vuol dire «la serie vuota», non «quella del registro».
[vendite.fn_get_pavimento_sequenza](/dbzero/vendite/funzioni/fn_get_pavimento_sequenza) si comporta all'opposto, ed è
voluto: lì vuota vuol dire «quella del registro».

---

### L'anno del contatore non è l'anno del documento

Lo decide la politica del registro: con l'azzeramento annuale è l'anno della data, con la numerazione continua è zero, cioè
un contatore solo che attraversa gli anni. L'anno del documento è invece sempre quello solare, e lo calcola
[vendite.fn_get_anno_registro](/dbzero/vendite/funzioni/fn_get_anno_registro). Si chiamano uguale e sono due cose.

---

### ⭐ Il cancello

Un numero non si consegna a un documento la cui data è sotto il **pavimento**. Il pavimento lo dà
`vendite.fn_get_pavimento_data_documento`, che dice anche quale delle due regole ha deciso:

| Regola | Su chi vale | Codice |
| --- | --- | --- |
| la data è anteriore all'ultima già numerata sulla sequenza | le famiglie che presidiano la data, oggi la fattura | `E_FATTURA_DATA_ANTERIORE_ULTIMO_NUMERO`, o `E_DOCUMENTO_DATA_ANTERIORE_ULTIMO_NUMERO` per le altre famiglie |
| la data è troppo vecchia perché il documento sia ancora emettibile | la sola fattura | `E_FATTURA_DATA_OLTRE_LIMITE_EMISSIONE` |

* ✅ **La stessa data è ammessa.** Due fatture dello stesso giorno sono il caso più comune.
* ⭐ **Perché qui.** È l'unico punto da cui passa ogni strada che consuma un numero. E un controllo letto prima del
  lucchetto sarebbe soggetto a corsa: due numerazioni leggerebbero la stessa ultima data e passerebbero entrambe.
* **Il pavimento si legge dal contatore**, non dalle fatture. Le fatture hanno le regole di visibilità per riga: chi ne
  vede una parte leggerebbe un massimo vuoto, e il cancello direbbe «via libera» proprio quando non sa.
* **La sequenza è (registro, serie)**, non il solo registro: due serie dello stesso registro non si fermano a vicenda.

---

### 🔴 La fila non porta l'anno

Il lucchetto è su registro e serie. Il cancello legge l'ultima data **attraverso gli anni**: con l'anno nella chiave, due
numerazioni in anni diversi prenderebbero lucchetti diversi e passerebbero entrambe, proprio nel caso del documento
retrodatato all'anno scorso.

> ⭐ La regola vale oltre questa funzione: il perimetro del lucchetto deve coincidere con quello del controllo che ci sta
> dentro.

La stessa fila la prendono il guard della tabella, il recupero dei numeri, e la numerazione e la correzione di una
fattura. Per questo la chiave sta in una sede sola: una copia cambiata da una parte darebbe due lucchetti che non si
fermano.

---

### Che cosa dice il rifiuto

* La frase porta solo **la data da cui ripartire**, ed è quella del pavimento effettivo. Nominare l'altro pavimento
  farebbe scegliere una data che verrebbe rifiutata di nuovo.
* Il contesto accende il campo della data nel dialogo.
* Il **bersaglio** porta il documento da numerare. Sul ramo della sequenza, e solo per la fattura, porta anche l'ultima
  numerata, se chi opera la vede. Si cerca **per data** e non per numero: così è quella che la frase nomina. Dietro il
  limite di emissione invece non c'è niente da aprire, e un pulsante verso il nulla è peggio di nessun pulsante.

⚠️ Quando la competenza manca, il ripiego sul mese della data non distingue un 31 luglio davvero di luglio da uno che in
realtà è di giugno. Il controllo stretto sta dove la competenza si conosce, cioè quando l'operatore dichiara la data del
lotto ([vendite.fn_imposta_data_documento_lotto](/dbzero/vendite/funzioni/fn_imposta_data_documento_lotto)). La competenza
non si legge dal lotto qui dentro: un lotto invisibile a chi opera aprirebbe il cancello.

---

### Il contatore

Se per registro, anno e serie non c'è ancora, nasce dal suo **seme** e non da zero. Con l'azzeramento annuale il seme
dell'anno nuovo è di norma zero, e il primo numero è 1.

L'ultima data si aggiorna tenendo la più alta: la memoria della sequenza non arretra mai. ⚠️ Il motore non guarda se il
registro o il contatore sono accesi: lo fa chi sceglie il registro.

**Nessun buco da un annullamento.** Il contatore è una riga, non una sequenza di PostgreSQL: se la transazione torna
indietro, il numero torna indietro col documento.

Va chiamata quando il documento si numera davvero, mai per un'anteprima: ogni chiamata consuma un numero.

---

### ⚠️ Che cosa oggi non copre

* **Il contatore ritrovato.** Il seme si chiede solo per un contatore che nasce. Se un registro cambia politica di
  azzeramento e poi torna a quella di prima, il contatore esiste già e riparte da dove era rimasto: può consegnare numeri
  già dati dall'altro contatore. Nello stesso anno il documento viene rifiutato per il numero doppio; in un anno diverso
  può passare senza errore (NU-1). Il caso intero è nella pagina del
  [registro](/dbzero/vendite/tabelle/registri_fatturazione).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — registro assente o non positivo, oppure data assente.
* `E_CONFIG_MANCANTE` — il registro non esiste: lo solleva il pavimento di sequenza.
* I tre codici del cancello, nella tabella qui sopra.

---

### Test

* `db/pgtap/vendite/test-registri-progressivi.sql` — il contatore, l'azzeramento annuale, le date ammesse e rifiutate,
  anche a cavallo d'anno. ⚠️ Non può provare che il cancello stia **sotto** il lucchetto: un test ha una sessione sola, e
  resterebbe verde comunque. Quella posizione si controlla rileggendo.
* `db/pgtap/vendite/test-limite-emissione-v1.sql` — il ramo del limite di emissione.
* `db/pgtap/vendite/test-registri-motore-trasloco-v1.sql` — due aziende che ripartono ciascuna da 1.
* `db/pgtap/vendite/test-chiave-contatore-assi-dichiarati-v1.sql` — la numerazione continua.
* `db/pgtap/vendite/test-secchio-nuovo-seme-v1.sql` — il seme al primo cambio di politica.

---

### Note di migrazione

* 2026-08-25 — nasce il cancello. Prima l'unicità del numero non diceva niente sulle date, e sui registri c'erano numeri
  in ordine inverso.
* 2026-08-31 — il motore serve ogni famiglia di documento, non più le sole fatture.
* 2026-12-22 — la fila e il seme escono in due funzioni, che usa anche il guard della tabella.

---

{% include-markdown "signature-core.md" %}
