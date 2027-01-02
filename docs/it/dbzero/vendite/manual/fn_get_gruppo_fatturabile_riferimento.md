## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_gruppo_fatturabile_riferimento`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_dash_competenza_gruppi](/dbzero/vendite/views/vw_dash_competenza_gruppi) — la stessa scala, scritta nella vista
>
> Approfondimento funzioni:
>
> * [vendite.fn_riferimento_gruppo_fatturabile](/dbzero/vendite/funzioni/fn_riferimento_gruppo_fatturabile) — il solo testo, per chi non ordina
> * [vendite.fn_list_lotto_segnalazioni](/dbzero/vendite/funzioni/fn_list_lotto_segnalazioni) — le segnalazioni di un lotto, ordinate per riferimento
> * [vendite.fn_split_gruppo_fatturabile_key](/dbzero/vendite/funzioni/fn_split_gruppo_fatturabile_key) — dalla chiave alla sorgente o alla commessa
> * [vendite.fn_get_sorgente_documento_ref](/dbzero/vendite/funzioni/fn_get_sorgente_documento_ref) — il documento e il suo numero
> * [vendite.fn_get_documento_progressivo](/dbzero/vendite/funzioni/fn_get_documento_progressivo) — anno, serie e progressivo
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — §4, il progressivo

---

### 🎯 Scopo Principale

Data la chiave di un gruppo fatturabile dice **come si chiama per una persona** e **ciò che ne dà l'ordine**: riferimento,
tipo, anno, serie e progressivo. È la sede della scala di ripiego del riferimento.

---

### La scala, e la terna che la segue

| Il riferimento è | Quando | Anno, serie e progressivo |
| --- | --- | --- |
| il **numero del documento** | il documento ce l'ha | del documento; vuoti se quel numero non viene da un registro |
| il **codice della commessa** | la chiave è `MAN:<commessa>`, oppure il documento non ha un numero (un consumo) | della commessa |
| la **chiave grezza** | non si risolve niente | vuoti |

⭐ La terna parla sempre **della stessa cosa che il testo nomina**. Prendere il testo della commessa e l'ordine del
documento, o il contrario, darebbe una lista che a video sembra disordinata.

Per un documento senza numero la commessa è quella che il chiamante dichiara (`p_commessa_id`); senza, quella aperta in cui
il documento sta oggi.

---

### Regole

* Restituisce **sempre una riga**. Per una chiave assente è tutta vuota: la segnalazione è del giro e non ha un documento.
* **Una chiave che non si riconosce non è un errore**: la chiama una lista. Resta senza tipo e tiene come testo se stessa.
* `tipo_gruppo` ha il vocabolario di `vw_dash_competenza_gruppi`: il codice della sorgente, oppure `ONERI_COMMESSA`.
* ⚠️ La vista dei gruppi fa la stessa scala senza chiamare questa funzione, per non risolvere due volte per riga. Che le
  due dicano la stessa cosa lo prova un test, su testo, tipo e terna.

---

### ⚠️ Che cosa oggi non copre

* **Una chiave `MAN:` con un numero fuori misura solleva un errore**, e rompe la lista che la sta leggendo: lo solleva
  `vendite.fn_split_gruppo_fatturabile_key`, da cui la funzione passa (CO-12).

---

### Test

* `db/pgtap/vendite/test-progressivo-liste-miste-v1.sql` — uguale alla vista dei gruppi (15), le segnalazioni di un lotto (16, 17).
* `db/pgtap/vendite/test-riferimento-gruppo-fatturabile-v1.sql` — la scala, attraverso la funzione del solo testo.
* `db/pgtap/vendite/test-srf-una-riga-rows-v1.sql` — `ROWS 1` e la riga per una chiave assente (7).

---

{% include-markdown "signature-core.md" %}
