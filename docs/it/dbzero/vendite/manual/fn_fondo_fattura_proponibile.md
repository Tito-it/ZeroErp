## 📘 Documentazione Concettuale – Funzione `vendite.fn_fondo_fattura_proponibile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — gli atti già esistenti
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le due soglie, attraverso il flag `minimo` della fattura
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — l'elenco, che **mostra la stessa risposta**
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_fondi_fattura_source](/dbzero/vendite/funzioni/fn_genera_fondi_fattura_source) — il giro di fatturazione, che **inserisce ciò che questa funzione risponde**
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — il residuo della sorgente
> * [vendite.trgfn_fondi_source_guard_importo](/dbzero/vendite/funzioni/trgfn_fondi_source_guard_importo) — la stessa corrispondenza, come rifiuto
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — la fattura minima e il fondo che la riporta

---

### 🎯 Scopo Principale

Dice che cosa farebbe l'automatismo adesso per una fattura e un tipo di fondo: l'importo che il giro di fatturazione
scriverebbe, oppure niente.

«Niente» è una risposta piena, non un'assenza: significa *«nessuna proposta»*. E non è uno zero: un fondo di importo zero non è
ammesso in tabella.

---

### ⭐ Perché esiste: la stessa domanda in due bocche

L'elenco «da decidere» e il giro di fatturazione devono rispondere **la stessa cosa** alla domanda *«questa fattura merita un
fondo, e di quanto?»*. Con la regola in due posti il divario avrebbe una forma silenziosa:

```text
l'elenco PROPONE un fondo che il giro non crea
    …oppure…
l'elenco TACE su un fondo che il giro crea
```

Nessun errore, nessun log: solo due verità. Per questo tutta la regola sta qui, non solo il calcolo del residuo.

---

### I casi in cui non propone niente

| Condizione | Perché |
| --- | --- |
| la sorgente non è **`DEFINITIVA`** | prima di essere definitiva un documento cambia ancora |
| non è **«di minimo»** | `minimo` dice «dentro la banda delle due soglie», e lo scrive `vendite.fn_ricalcola_totali_fattura` |
| non ha **l'utility** | ⚠️ non è un dato «da decidere più tardi»: la generazione cerca le fatture di un'utility precisa, quindi una fattura senza è irraggiungibile da qualunque giro |
| non ha un **totale a pagare** | non c'è niente con cui confrontare |
| esiste già un **atto** di quel tipo, in qualunque stato e di qualunque origine | anche `ANNULLATO`: quell'annullamento è **una decisione**, e riproporre il fondo sarebbe chiedere ogni giorno di rifare ciò che qualcuno ha deciso di non fare |
| il residuo è **zero**, o **non corrisponde** al documento | segno diverso dal totale a pagare, o più grande in valore assoluto |

---

### ⚠️ La corrispondenza, e come non si scrive

```text
✅  segno uguale  E  valore assoluto non superiore
❌  «compreso fra 0 e il totale»
```

La seconda forma sembra la stessa cosa e non lo è: su una sorgente **a credito** gli estremi si invertono e l'intervallo diventa
vuoto. Sarebbe una porta chiusa travestita da controllo, e su **metà della banda**, perché il capo inferiore delle soglie esiste
apposta per riportare avanti i crediti.

È la stessa regola del guard `vendite.trgfn_fondi_source_guard_importo`. Qui è una **risposta** («non lo propongo»), lì è un
**rifiuto**: l'automatismo non deve fermarsi su un caso ordinario, una scrittura sbagliata sì.

---

### ⚠️ Non si chiama su una tabella intera

È una chiamata per documento, ognuna con le sue letture. Chi la usa restringe prima: la generazione con i cinque filtri di scope, la
vista col filtro sulle fatture definitive e di minimo.

---

### Cosa non controlla, e non è una dimenticanza

I **cinque parametri di scope** (billing account, utility, tipo di documento, emittente, valuta) restano nel chiamante: dicono
*quali* fatture guardare, non se una fattura meriti un fondo.

L'unica eccezione è la presenza dell'utility, che entra qui perché è una proprietà **del documento** e non del giro: se manca, la
fattura è invisibile a chiunque, e l'elenco la mostra per questo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — fattura o tipo di fondo mancanti o non positivi. È un errore del chiamante, e non si confonde con
  «niente da proporre».

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — la proposta, e i casi senza: atto esistente, sorgente non definitiva, senza
  utility, parametro sbagliato.
* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — la famiglia dei saldi su cui è costruita.

---

{% include-markdown "signature-core.md" %}
