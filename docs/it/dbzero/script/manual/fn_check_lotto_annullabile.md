## 📘 Documentazione Concettuale – Funzione `script.fn_check_lotto_annullabile`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto, su cui si fanno i motivi 2-5
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — la fase del lotto, da cui si legge lo stato
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — il verbo che la chiama e rifiuta col primo motivo
> * [script.fn_available_actions_lotto](/dbzero/script/funzioni/fn_available_actions_lotto) — spegne l'azione «annulla» col motivo
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — la gemella del ritorno in bozza
> * [script.fn_check_lotto_fatture_demolibili](/dbzero/script/funzioni/fn_check_lotto_fatture_demolibili) — i motivi 2-5, sulle fatture del lotto
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) — le fatture che l'annullo toglie dal lotto e non cancella
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — con cui il verbo solleva il primo motivo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il modello dei lotti e le porte del reset

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di annullare un lotto di fatturazione; se il lotto si può annullare, risponde con un
elenco vuoto.

La stessa risposta serve a due lettori: le azioni disponibili del lotto, che spengono «Annulla lotto» e ne mostrano il
motivo, e il verbo dell'annullamento, che rifiuta col primo. Così il pulsante e il rifiuto non possono dire due cose
diverse. La funzione non scrive e non solleva errori di dominio.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `STATO_NON_DRAFT` | `E_LOTTO_NON_ANNULLABILE` | il lotto non è in bozza |
| 2 | `FATTURE_NON_PRE_FISCALI` | `E_LOTTO_FATTURE_NON_PRE_FISCALI` | almeno una fattura del lotto è oltre il pre-fiscale |
| 3 | `FATTURE_NUMERATE` | `E_LOTTO_FATTURE_NUMERATE` | almeno una fattura del lotto ha già un numero |
| 4 | `RIGHE_RETTIFICATE` | `E_FATTURE_RIGHE_RETTIFICATE` | su una riga di una fattura del lotto è già registrato un accredito |
| 5 | `PLAFOND_CONSUMATO` | `E_FATTURE_PLAFOND_CONSUMATO` | almeno un documento del lotto ha già mosso il plafond di una dichiarazione d'intento |
| 6 | `LEGAMI_FERMANO` | `E_FATTURE_LEGAMI_FERMANO` | una fattura del lotto ha un altro legame che la pulizia non toglie |

Il dettaglio di ogni motivo è lo stato del lotto (motivo 1) o quante fatture o righe sono coinvolte (gli altri), e
`valori` lo stesso dato come testo: è ciò che riempie la frase quando il verbo solleva il primo motivo con
`script.fn_raise_primo_motivo_se_presente`.

Il tipo di lotto non è un motivo: l'annullamento vale per i lotti massivi e per quelli giornalieri.

---

### ⭐ L'annullamento chiude il lotto, quindi si concede solo in bozza

`ANNULLATA` è uno stato terminale: il lotto non si riapre. Per questo si annulla solo un lotto che non ha prodotto
niente oltre la bozza (motivo 1). Da `EMESSA` la strada è un'altra e non è distruttiva: il ritorno in bozza, che riporta
indietro il lotto lasciandolo vivo.

Lo stato si legge da `vendite.vw_lotti_fase`, la sede della fase di un lotto: un lotto senza stato risolvibile ha
comunque la sua riga e cade nel motivo 1.

---

### I motivi 2-5 guardano le fatture, ognuno da un lato diverso

Annullare un lotto cancella le sue fatture. I quattro motivi che dicono perché una fattura non si può più cancellare
stanno in `script.fn_check_lotto_fatture_demolibili`, la stessa sede che usa il ritorno in bozza: qui resta solo il
motivo 1. Ognuno guarda da un lato diverso:

* **oltre il pre-fiscale** (motivo 2): lo stato della fattura è già congelato;
* **numerata** (motivo 3): è ridondante col 2 di proposito. Una fattura pre-fiscale non ha numero, ma cancellarne una
  numerata aprirebbe un buco irreparabile nella numerazione fiscale: su un danno che non si ripara si guarda il fatto,
  il numero, e non lo stato che dovrebbe implicarlo;
* **righe rettificate** (motivo 4): l'accredito si registra prima della numerazione, quindi il motivo 3 non lo copre.
  Qui è meno probabile che nelle porte gemelle, perché il lotto deve essere in bozza, ma più grave: un annullamento
  passato per errore toglierebbe anche la via d'uscita;
* **plafond mosso** (motivo 5): il plafond di una dichiarazione d'intento si consuma prima della numerazione, e il
  movimento è un fatto contabile che non si cancella.

Senza i motivi 4 e 5 la cancellazione partirebbe e si fermerebbe su una chiave esterna, con un errore tecnico invece
della frase giusta. I motivi 4 e 5 sono a loro volta delegati alle sedi condivise con la terza porta del reset,
l'eliminazione di una fattura dal lotto.

---

### ⭐ Il PDF superato non ferma l'annullo

Una fattura liberata da un recupero dei numeri tiene i PDF già stampati, segnati come superati. Un PDF ferma la
pulizia, perché la pulizia cancella la fattura. L'annullo però quella fattura non la cancella: la toglie dal lotto,
vuota. Quindi qui i suoi legami non contano.

Quali fatture sono lo dice `vendite.fn_fatture_da_conservare`, la stessa funzione che legge il verbo; la regola sta nella
sede dei motivi sulle fatture, quindi vale anche per la gemella del ritorno in bozza. Se la fattura ha anche un altro
legame che ferma, o un PDF non superato, il motivo resta.

---

### ⚠️ Che cosa oggi non copre

* La frase a catalogo di `E_LOTTO_FATTURE_NUMERATE` parla del ritorno in bozza («riportarlo in bozza aprirebbe un buco
  nella numerazione fiscale»): quando il codice lo solleva l'annullamento, l'operatore legge un messaggio che nomina
  un'azione diversa da quella che ha tentato.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non è visibile.
* `E_LOTTO_NON_ANNULLABILE`, `E_LOTTO_FATTURE_NON_PRE_FISCALI`, `E_LOTTO_FATTURE_NUMERATE`,
  `E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `script/test-check-lotto-motivi-valori-v1.sql` — i motivi coi loro valori, uguali a quelli della sede; la frase
  sollevata dal verbo.
* `test-available-actions-lotto-v1.sql` — l'azione «annulla» spenta coi motivi.
* `test-annulla-lotto-task-runs-v1.sql` — l'annullamento del lotto.
* `test-reset-fattura-plafond-consumato-v1.sql` — il motivo del plafond.
* `test-annulla-lotto-dopo-recupero-v1.sql` — il PDF superato non ferma; una stampa valida o un consumo di plafond sì.

---

### Note di migrazione

* 2026-08-02 — l'annullamento vale anche per i lotti giornalieri.
* 2026-08-04 — nasce per togliere dal frontend una copia della precondizione: il pulsante «Annulla lotto» era visibile
  anche dove il verbo rifiutava.
* 2026-08-18 — entra il motivo delle fatture numerate.
* 2026-08-22 — entra il motivo delle righe rettificate.
* 2026-09-09 — lo stato del lotto si legge da `vendite.vw_lotti_fase`; nessuna decisione cambia.
* 2026-10-04 — entra il motivo del plafond consumato.
* 2026-12-22 — i motivi 2-5 si leggono da `script.fn_check_lotto_fatture_demolibili`, invece di essere ripetuti qui e
  nella gemella; ogni motivo porta i suoi `valori`, e il verbo solleva il primo con l'helper.
* 2026-12-25 — la fattura recuperata con soli PDF superati non ferma più l'annullo.

---

{% include-markdown "signature-core.md" %}
