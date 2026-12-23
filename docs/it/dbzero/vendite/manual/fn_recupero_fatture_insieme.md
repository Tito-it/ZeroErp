## 📘 Documentazione Concettuale – Funzione `vendite.fn_recupero_fatture_insieme`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — a quale lotto appartiene una fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_punti_di_partenza](/dbzero/vendite/funzioni/fn_recupero_fatture_punti_di_partenza) — i punti da proporre, che la chiama
> * [vendite.fn_recupero_fatture_contatore](/dbzero/vendite/funzioni/fn_recupero_fatture_contatore) — il contatore e la sua fascia
> * [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) — i motivi del gruppo
> * [script.fn_check_fatture_recupero_avvisi](/dbzero/script/funzioni/fn_check_fatture_recupero_avvisi) — gli avvisi
> * [vendite.fn_seme_secchio_progressivo](/dbzero/vendite/funzioni/fn_seme_secchio_progressivo) — il seme di un contatore
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Risponde alla domanda «se riparto da questo numero, che cosa libero, e posso farlo?». Dato un contatore (registro,
anno, serie) e un numero, restituisce l'insieme completo delle fatture che tornerebbero in bozza, i contatori che
scenderebbero e, se qualcosa lo impedisce, i motivi.

Non scrive niente: è la domanda, non il gesto.

---

### ⭐ Si libera una coda, e solo a lotti interi

I numeri si liberano dal fondo della sequenza: dal numero scelto fino all'ultimo consegnato. E si liberano solo
lotti interi, perché è il lotto che torna in bozza.

Da qui due conseguenze.

* **Il numero di partenza può scendere.** Se il numero chiesto sta a metà di un lotto, si parte dal primo numero di
  quel lotto. La risposta dice il numero da cui si parte davvero.
* **Un lotto può trascinarne altri.** Un lotto numera su più registri e più serie. Liberarlo intero vuol dire
  liberarlo su tutti i suoi contatori, e lì i suoi numeri devono essere in fondo: se sopra ci sono i numeri di un
  altro lotto, entra anche quello, con tutti i suoi contatori. L'insieme si allarga finché non cambia più.

Nell'insieme entrano tutte le fatture dei lotti coinvolti, anche quelle rimaste senza numero.

---

### A quale contatore appartiene una fattura numerata

Non lo si deduce dalla politica di azzeramento che il registro ha oggi: può essere cambiata dopo che la fattura ha
preso il numero. Lo dice il numero stesso: il contatore è quello, d'anno o continuo, nella cui fascia il numero cade.
La fascia va da sopra il seme fino all'ultimo numero consegnato, e le fasce di due contatori non si sovrappongono.

---

### Che cosa restituisce

Una riga.

| Colonna | Che cosa dice |
| --- | --- |
| `numero_da` | Il numero da cui si parte davvero nel contatore chiesto |
| `liberabile` | Vero se non c'è nessun motivo |
| `lotti_ids` | I lotti che tornerebbero in bozza |
| `fatture_ids` | Tutte le loro fatture, numerate o no |
| `contatori` | Per ogni contatore coinvolto: dov'è oggi (`last_numero`, `ultima_data`) e dove scenderebbe (`last_numero_nuovo`, `ultima_data_nuova`) |
| `motivi` | Che cosa ferma, nella forma delle `fn_check_*` |
| `avvisi` | Che cosa l'operatore deve sapere, senza che fermi |

La data nuova di un contatore è quella dell'ultima fattura che ci resta numerata; se non ne resta nessuna è vuota.

---

### I motivi suoi

* **Numero fuori fascia** (`E_RECUPERO_NUMERO_FUORI_FASCIA`). Il numero chiesto non è sopra il seme, oppure supera
  l'ultimo consegnato. In questo caso l'insieme è vuoto.
* **Fattura sotto il seme** (`E_RECUPERO_FATTURA_SOTTO_IL_SEME`). Un lotto coinvolto contiene una fattura numerata
  prima che la numerazione del registro cambiasse: quel numero nessun contatore lo può riprendere.
* **Sequenza non intera** (`E_RECUPERO_SEQUENZA_NON_INTERA`). Fra un numero di partenza e l'ultimo consegnato manca
  una fattura, oppure chi chiede non la vede.
* **Fattura senza lotto** (`E_RECUPERO_FATTURA_SENZA_LOTTO`). Una fattura numerata della coda non appartiene a
  nessun lotto.

Dopo questi vengono i motivi del gruppo, dalla loro check.

---

### ⛔ Chi non vede tutto non riceve un «si può»

La funzione legge le fatture coi permessi di chi chiede. Un operatore che non vede una fattura della coda non la
trova nell'insieme, ma il contatore dice che quel numero è stato consegnato: i conti non tornano, e la risposta è
«sequenza non intera». Non si decide su ciò che non si vede.

---

### ⚠️ Non prende lock

Fra la domanda e il gesto qualcuno può numerare. Chi scrive la richiama sotto il lock delle sequenze coinvolte, e
decide su quella risposta.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — numero di partenza assente o non positivo.
* Quelli di [vendite.fn_recupero_fatture_contatore](/dbzero/vendite/funzioni/fn_recupero_fatture_contatore), se il
  contatore non esiste o non è di un registro di fatture.
* I codici dei motivi non li solleva: li solleva chi la chiama, col primo motivo.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — il lotto su due contatori che ne trascina un altro, nei due
  versi; il numero a metà lotto; la fattura senza numero; i contatori di dopo; ogni motivo; l'operatore di un'altra
  azienda; il registro che cambia politica di azzeramento.

---

### Note di migrazione

* 2026-12-23 — nasce, come domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
