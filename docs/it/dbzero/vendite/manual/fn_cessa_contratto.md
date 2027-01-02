## 📘 Documentazione Concettuale – Funzione `vendite.fn_cessa_contratto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto e la sua data di fine
>
> Approfondimento funzioni:
>
> * [vendite.fn_cessa_contratti_scaduti](/dbzero/vendite/funzioni/fn_cessa_contratti_scaduti) — chiude le cessazioni programmate quando la data arriva
> * [vendite.fn_cambia_stato_contratto](/dbzero/vendite/funzioni/fn_cambia_stato_contratto) — il verbo di stato
> * [vendite.fn_chiudi_contratto_per_successione](/dbzero/vendite/funzioni/fn_chiudi_contratto_per_successione) — la fine scritta per fare posto a un contratto nuovo
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — la cessazione e gli storni

---

### 🎯 Scopo Principale

Cessa un contratto attivo alla data indicata dall'operatore. Restituisce lo stato di prima, quello di dopo, e se la cessazione è solo programmata.

---

### La data decide che cosa succede

| La data è | Che cosa succede |
| --- | --- |
| oggi | si scrive la data e il contratto è cessato subito |
| futura | cessazione **programmata**: si scrive solo la data, e il contratto resta attivo; lo cessa la chiusura per scadenze, il giorno dopo la data |
| passata | rifiutata (`E_CONTRATTO_VALIDO_AL_RETROATTIVO`): non si riscrive la storia del contratto |
| mancante | rifiutata (`E_CONTRATTO_CESSAZIONE_SENZA_DATA`) |

La data è l'ultimo giorno del contratto, compreso.

---

### Il permesso vale anche per la cessazione programmata

Serve l'azione `emetti_contratto` in tutti e due i casi: programmare la fine è la stessa decisione che cessare oggi.

---

### Solo un contratto attivo

Una bozza non si cessa, nemmeno con una data futura: si annulla. Il controllo sulla matrice sta in questo verbo perché la cessazione programmata non cambia lo stato, e il guard di transizione non la vedrebbe. Un contratto già
cessato risponde che lo è (`E_DOC_GIA_NELLO_STATO`).

---

### Chi altro scrive la data di fine

Questo verbo è quello della cessazione, ma non è l'unico che tocca la data: la successione la scrive da sé, e finché il contratto è attivo si cambia anche dalla sua scheda. La regola «niente date passate» vale **solo qui**.

---

### Il perimetro

Un contratto che l'operatore non vede è come inesistente. La funzione gira coi diritti del proprietario, e per questo controlla da sé il perimetro di chi chiama.

---

### ⚠️ Che cosa oggi non copre

* Il rifiuto di un passaggio non ammesso mostra l'id del contratto invece del numero (OC-10).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — il contratto non è indicato.
* `E_CONTRATTO_CESSAZIONE_SENZA_DATA` — manca la data.
* `E_CONTRATTO_NON_TROVATO` — il contratto non c'è, o è fuori perimetro.
* `E_DOC_GIA_NELLO_STATO` — il contratto è già cessato.
* `E_PERMESSO_NEGATO` — manca l'azione `emetti_contratto`.
* `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA` — dallo stato di oggi non si cessa.
* `E_CONTRATTO_VALIDO_AL_RETROATTIVO` — la data è nel passato.
* `E_CONFIG_MANCANTE` — il vocabolario non marca uno stato di cessazione.

Una data di fine prima dell'inizio la rifiuta la tabella (`E_DATA_AL_MINORE_DAL`).

---

### Test

* `db/pgtap/vendite/test-contratto-al-modello-v1.sql` — oggi, futura, passata, il permesso.
* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — gli storni dopo la cessazione.

---

### Note di migrazione

* 2026-10-26 — nasce: prima la scelta fra cessazione di oggi e programmata la faceva il backend (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
