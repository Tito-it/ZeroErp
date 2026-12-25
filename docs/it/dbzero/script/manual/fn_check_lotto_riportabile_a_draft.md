## 📘 Documentazione Concettuale – Funzione `script.fn_check_lotto_riportabile_a_draft`

> **Ultimo aggiornamento**: 25 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto, su cui si fanno i motivi 2-5
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — la soglia del congelamento fiscale
>
> Approfondimento viste:
>
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — la fase del lotto, già letta come pre-fiscale o no
>
> Approfondimento funzioni:
>
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — il verbo che la chiama e rifiuta col primo motivo
> * [script.fn_available_actions_lotto](/dbzero/script/funzioni/fn_available_actions_lotto) — spegne l'azione «riporta in bozza» col motivo
> * [script.fn_check_lotto_annullabile](/dbzero/script/funzioni/fn_check_lotto_annullabile) — la gemella dell'annullamento
> * [script.fn_check_lotto_fatture_demolibili](/dbzero/script/funzioni/fn_check_lotto_fatture_demolibili) — i motivi 2-5, sulle fatture del lotto
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — con cui il verbo solleva il primo motivo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il modello dei lotti e le porte del reset

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di riportare in bozza un lotto di fatturazione; se il ritorno è possibile, risponde con
un elenco vuoto.

La stessa risposta serve a due lettori: le azioni disponibili del lotto, che spengono «Riporta in bozza» e ne mostrano
il motivo, e il verbo del ritorno, che rifiuta col primo. La funzione non scrive e non solleva errori di dominio.

---

### I motivi, in ordine

| Ordine | `reason` | Codice | Quando |
| --- | --- | --- | --- |
| 1 | `STATO_NON_PRE_FISCALE` | `E_LOTTO_NON_RIPORTABILE_A_DRAFT` | il lotto è oltre il pre-fiscale |
| 2 | `FATTURE_NON_PRE_FISCALI` | `E_LOTTO_FATTURE_NON_PRE_FISCALI` | almeno una fattura del lotto è oltre il pre-fiscale |
| 3 | `FATTURE_NUMERATE` | `E_LOTTO_FATTURE_NUMERATE` | almeno una fattura del lotto ha già un numero |
| 4 | `RIGHE_RETTIFICATE` | `E_FATTURE_RIGHE_RETTIFICATE` | su una riga di una fattura del lotto è già registrato un accredito |
| 5 | `PLAFOND_CONSUMATO` | `E_FATTURE_PLAFOND_CONSUMATO` | almeno un documento del lotto ha già mosso il plafond di una dichiarazione d'intento |

Il dettaglio di ogni motivo è lo stato del lotto (motivo 1) o quante fatture o righe sono coinvolte (gli altri), e
`valori` lo stesso dato come testo: è ciò che riempie la frase quando il verbo solleva il primo motivo con
`script.fn_raise_primo_motivo_se_presente`.

---

### Il confine è la numerazione, e si legge dal vocabolario

Oltre il pre-fiscale c'è la numerazione, il punto di non ritorno del documento fiscale. Il motivo 1 non porta un elenco
di stati: legge il derivato `pre_fiscale` di `vendite.vw_lotti_fase`, che viene dal flag `congela_fiscale` di
`config.stati_doc_fiscale`. Uno stato nuovo prima del congelamento entra da solo.

Il derivato è già fail-closed: un lotto con lo stato non risolvibile non è pre-fiscale, e il ritorno resta bloccato.

---

### I motivi 2-5 guardano le fatture, ognuno da un lato diverso

Il ritorno in bozza cancella le fatture del lotto. I quattro motivi che dicono perché una fattura non si può più
cancellare stanno in `script.fn_check_lotto_fatture_demolibili`, la stessa sede che usa l'annullamento: qui resta solo
il motivo 1. Ognuno guarda da un lato diverso:

* **oltre il pre-fiscale** (motivo 2): lo stato della fattura è già congelato;
* **numerata** (motivo 3): ridondante di proposito. Un lotto emesso ha fatture senza numero, e il motivo 1 basterebbe;
  ma cancellare una fattura numerata aprirebbe un buco irreparabile nella numerazione fiscale, e su un danno che non si
  ripara si guarda il fatto, non lo stato che dovrebbe implicarlo. Non va semplificato via;
* **righe rettificate** (motivo 4): l'accredito si registra prima della numerazione, quindi il motivo 3 non lo copre;
* **plafond mosso** (motivo 5): il plafond si consuma prima della numerazione, e il movimento è un fatto contabile che
  non si cancella.

Senza i motivi 4 e 5 il ritorno partirebbe e si fermerebbe su una chiave esterna dentro la pulizia delle fatture, con
un errore tecnico invece della frase giusta. I motivi 4 e 5 sono a loro volta delegati alle sedi condivise con la terza
porta del reset, l'eliminazione di una fattura dal lotto.

---

### ⭐ Il PDF superato non ferma il ritorno in bozza

Una fattura passata da un recupero dei numeri e già stampata non si cancella, ma nemmeno ferma il lotto: il verbo la
svuota e la lascia dov'è, pronta per la rigenerazione. La regola sta in `script.fn_check_lotto_fatture_demolibili`, la
stessa dell'annullo. Un altro legame che ferma, o una stampa non superata, blocca come prima
(`E_FATTURE_LEGAMI_FERMANO`).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto assente o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste o non è visibile.
* `E_LOTTO_NON_RIPORTABILE_A_DRAFT`, `E_LOTTO_FATTURE_NON_PRE_FISCALI`, `E_LOTTO_FATTURE_NUMERATE`,
  `E_FATTURE_RIGHE_RETTIFICATE`, `E_FATTURE_PLAFOND_CONSUMATO` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `script/test-check-lotto-motivi-valori-v1.sql` — il motivo 1 col suo valore, poi i motivi della sede.
* `test-riporta-lotto-a-draft-v1.sql` — il ritorno in bozza e i suoi rifiuti, righe rettificate comprese.
* `test-available-actions-lotto-v1.sql` — l'azione spenta coi motivi.
* `test-soglia-congelamento-sede-unica.sql` — il confine letto dal vocabolario.
* `test-reset-fattura-plafond-consumato-v1.sql` — il motivo del plafond.

---

### Note di migrazione

* 2026-08-04 — nasce insieme alla gemella dell'annullamento: il pulsante «Riporta in bozza» guardava solo se il lotto
  era in bozza, e su un lotto definitivo c'era e falliva.
* 2026-08-22 — entra il motivo delle righe rettificate.
* 2026-08-30 — il motivo 1 smette di portare il proprio elenco di stati e legge la soglia dal vocabolario.
* 2026-09-09 — la fase del lotto si legge da `vendite.vw_lotti_fase`, col fail-closed già dentro il derivato; nessuna
  decisione cambia.
* 2026-10-04 — entra il motivo del plafond consumato.
* 2026-12-22 — i motivi 2-5 si leggono da `script.fn_check_lotto_fatture_demolibili`, invece di essere ripetuti qui e
  nella gemella; ogni motivo porta i suoi `valori`, e il verbo solleva il primo con l'helper.
* 2026-12-25 — la fattura recuperata con soli PDF superati non ferma più il ritorno in bozza (deciso da Tid).

---

{% include-markdown "signature-core.md" %}
