## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_scadenze_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — il piano rate che si scrive
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — le segnalazioni per fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_scadenze_fattura](/dbzero/vendite/funzioni/fn_genera_scadenze_fattura) — il generatore per fattura, chiamato qui
> * [vendite.fn_ricalcola_riepiloghi_iva_lotto](/dbzero/vendite/funzioni/fn_ricalcola_riepiloghi_iva_lotto) — il passo che deve venire prima
> * [vendite.fn_snapshot_fattura_lotto](/dbzero/vendite/funzioni/fn_snapshot_fattura_lotto) — la stessa forma: una fattura difettosa non ferma le altre
>
> Guide:
>
> * [Termini di pagamento](/guide/termini-di-pagamento) — come nasce un piano rate
> * [Fatturazione](/guide/fatturazione) — i task dello step EMESSA

---

### 🎯 Scopo Principale

Genera il piano rate di tutte le fatture lavorabili di un lotto, senza che una fattura chiusa o una difettosa fermi le altre. È il
task `genera_scadenze_lotto` dello step EMESSA.

---

### ⭐ I due motivi di salto sono due cose diverse

| Contatore | Che cosa conta |
| --- | --- |
| `fatture_count` | le fatture lavorate |
| `deleted_rows` / `inserted_rows` | le rate cancellate e scritte |
| `skipped_rows` | documenti **chiusi**: congelati, il loro piano è già quello definitivo |
| `skipped_errore_rows` | documenti **rotti** a monte: hanno una segnalazione critica di un altro task |
| `failed_rows` | fatture su cui il generatore ha sollevato |

Un contatore unico direbbe «cinque saltate» senza distinguere cinque fatture a posto da cinque da guardare, che per chi legge il
cruscotto sono **l'opposto**. Chi è stato saltato lascia una nota sola nel diario del lotto, a fine giro.

Una fattura rotta a monte non si riprova qui: portarla avanti vorrebbe dire avviare verso la numerazione un documento già dichiarato
difettoso.

---

### Il fallimento di una non uccide il giro

Se il generatore solleva, la fattura riceve una segnalazione critica, che le impedisce di andare avanti, e **le altre
proseguono**. Così i documenti problematici si vedono **tutti in una volta**, invece di uno per esecuzione. La segnalazione porta il
codice di dominio dell'errore, quando c'è: lo stato SQL di un errore di dominio è sempre lo stesso, e non distingue niente.

Si raccolgono solo gli errori di dominio: un guasto di sistema continua a salire e ferma il task.

---

### ⭐ Il rilancio dello stesso step ripara

Al successo il task **ritira le proprie** segnalazioni critiche sulla fattura. Quelle di un altro task restano: chi le ha alzate sa
quando abbassarle. Le riconosce dal nome del task, non dal nome della funzione, che può cambiare.

È la via d'uscita prevista dal modello: non «annulla il lotto», ma «rilancia lo stesso step».

---

### ⛔ Non si filtra su `stato_esecuzione`

Saltare le fatture con lo stato di esecuzione in errore sembra la stessa cosa, e **crea uno stallo**. Quella colonna non dice «rotta
a monte»: dice «esiste una critica aperta», **di qualunque task**. Lo step che marca una fattura la escluderebbe da sé per
sempre: la sua bandiera non potrebbe più abbassarla chi l'ha alzata, e il rilancio smetterebbe di funzionare.

Il criterio guarda **di chi è** la segnalazione: si salta se ce n'è una critica di un **altro** task, le proprie si riprovano. Una
critica che non dice il suo task conta come altrui: una bandiera che non si sa chi abbia alzato non è nostra da abbassare.

---

### ⚠️ L'ordine nella pipeline

Il task va **dopo** `ricalcola_iva_lotto`: la base da ripartire è il totale a pagare, che prima non esiste. Invertirli farebbe
sollevare `E_SCADENZE_BASE_NON_PRONTA` su **ogni** fattura: un giro interamente rosso che sembra un difetto dei dati, mentre è una
riga di configurazione girata.

L'ordine è sorvegliato due volte, e non è un doppione: il backend guarda la configurazione **letta** quando il giro parte, il pgTAP
guarda il **seed** che la produce.

---

### La dimensione della fetta non cambia niente

`p_batch_size` divide l'elenco in fette, ma le fatture si lavorano una alla volta nella stessa transazione: il risultato è lo stesso
con qualunque valore.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto o dimensione della fetta mancanti o non positivi.

Gli errori del generatore non escono: restano nella segnalazione della fattura.

---

### Test

* `db/pgtap/vendite/test-genera-scadenze-lotto-v1.sql` — la difettosa non ferma le altre; il rilancio ripara e ritira la sua
  bandiera; la critica di un altro task fa saltare; il secondo giro riscrive le stesse rate.
* `db/pgtap/vendite/test-pipeline-processi-invariante-v1.sql` — l'ordine dei task nel seed.
* `db/pgtap/vendite/test-fatture-log-error-code.sql` — il codice di dominio nella segnalazione.

---

### Note di migrazione

* 2026-08-21 — la segnalazione porta il codice di dominio dell'errore. Le righe di prima non lo hanno.

---

{% include-markdown "signature-core.md" %}
