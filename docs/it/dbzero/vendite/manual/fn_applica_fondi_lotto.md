## 📘 Documentazione Concettuale – Funzione `vendite.fn_applica_fondi_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo di fondo, cercato per codice interno
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — dove si vede il fondo che non passa
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_scope_fatture_lotto](/dbzero/vendite/funzioni/fn_get_scope_fatture_lotto) — lo scope del lotto
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — l'applicazione a una fattura, con i suoi controlli
> * [vendite.fn_genera_fondi_fattura_lotto](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_lotto) — la sorella, che genera i fondi
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — lo step EMESSA e i suoi task

---

### 🎯 Scopo Principale

Applica i fondi disponibili alle fatture di un lotto, in una chiamata sola. Restituisce quante fatture ha guardato e quanti
fondi ha applicato.

---

### ⚠️ Perché questa itera sulle fatture e la sorella no

Non è un'asimmetria da correggere. Le due funzioni lavorano su oggetti diversi:

| | Itera su | Perché |
| --- | --- | --- |
| **generazione** | le **chiavi** | le sorgenti si trovano per chiave, e **non appartengono al lotto**: sono fatture precedenti |
| **applicazione** | le **fatture** | ogni figlia riceve i **suoi** fondi, e cambia il proprio totale |

Deduplicare per chiave qui vorrebbe dire assegnare i fondi a una figlia sola e lasciare le altre a secco.

---

### ⭐ Tutto o niente: qui il parziale costa più che altrove

Ogni applicazione porta un atto ad `ASSEGNATO` e mette un importo su una fattura. Un giro interrotto a metà lascerebbe un
lotto in cui alcune figlie hanno il fondo e altre no. Nessuna delle due metà è sbagliata *di per sé*, quindi niente lo
segnalerebbe: non un invariante che fallisce, non un log. Lo si scoprirebbe dal cliente.

Una funzione è una sola istruzione, quindi una sola transazione: il caso è chiuso **per costruzione**, comunque il chiamante
scriva la query.

---

### Il tipo di fondo arriva come codice interno

È ciò che arriva dalla configurazione del task; con un id il chiamante dovrebbe fare prima una ricerca sua. Il codice si cerca
fra i tipi attivi, e uno sconosciuto è un errore. Il parametro non ha un valore predefinito: il ripiego lo decide chi chiama.

---

### Non aggiunge né toglie un controllo

La chiave, la capienza, l'ordine nel tempo e la convivenza di due giri restano dentro
[vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura). Questa funzione è orchestrazione.

I parametri di scope le arrivano dalle colonne della figlia stessa, quindi la verifica che fa la funzione chiamata è sempre
soddisfatta.

Lo scope del lotto si controlla prima di applicare: una fattura con i dati incompleti ferma il giro intero.

---

### ⚠️ Un fondo che non passa non è un errore

Se la sorgente non è più capiente il fondo non si applica e resta `DISPONIBILE`: il conteggio sarà più basso, e non si solleva
niente. È voluto: quel fondo non è sbagliato, è solo non più dovuto **adesso**. Chi deve deciderlo lo trova nell'elenco dei
fondi da decidere, col motivo `NON_PIU_CAPIENTE`.

---

### ⚠️ Che cosa oggi non copre

Eredita i limiti dell'applicazione a una fattura, che li racconta per intero:

* su un lotto di fatture **già oltre la soglia fiscale** i fondi si applicano lo stesso: va chiamata prima, nello step
  EMESSA (FO-1);
* **natura e serie** non entrano nel confronto fra sorgente e figlia (FO-2);
* un **tipo di fondo** diverso da `F_F_ADD_ACC` si applica, ma il resto della catena non lo segue (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo, codice del tipo vuoto.
* `E_TIPO_FONDO_NOT_FOUND` — nessun tipo attivo con quel codice interno.
* `E_LOTTO_NON_TROVATO`, `E_PIPELINE_SCOPE_INCOMPLETE` — dallo scope del lotto.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-lotto.sql` — lo scope, i rifiuti, il lotto vuoto che non è un errore, i fondi
  assegnati alle figlie del lotto.

---

{% include-markdown "signature-core.md" %}
