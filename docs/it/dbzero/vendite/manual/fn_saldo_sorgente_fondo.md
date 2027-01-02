## 📘 Documentazione Concettuale – Funzione `vendite.fn_saldo_sorgente_fondo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — l'atto di cui si scorpora la quota
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga contabile che il fondo scrive sulla sorgente
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — i movimenti registrati
>
> Approfondimento viste:
>
> * [vendite.vw_fondi_fattura_da_decidere](/dbzero/vendite/views/vw_fondi_fattura_da_decidere) — mostra questo numero come capienza attuale
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) · [pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione) — i due saldi su cui è costruita
> * [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — ne fa la proposta di un fondo
> * [vendite.fn_applica_fondi_fattura](/dbzero/vendite/funzioni/fn_applica_fondi_fattura) — ne fa il controllo di capienza
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — ne ricava se la sorgente è ormai coperta
> * [script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza) — come si confronta il risultato
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il fondo fattura visto dagli incassi

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **«quanto regge ancora questa fattura sorgente, tolto ciò che questo fondo le ha già dato?»**

```text
saldo (per movimenti)  −  ( in lavorazione  −  quota di QUESTO fondo )
```

---

### ⭐ Il terzo termine è tutto il punto

I primi due sono i due saldi di sempre: il residuo per **movimenti** e quanto è già **in lavorazione**. Il terzo è quello che rende
la domanda sensata.

Quando un fondo è applicato, il sync scrive una **riga contabile sulla fattura sorgente**: è il modo in cui la sorgente risulta
saldata per trasferimento. Quella riga entra nel secondo termine. Senza scorporarla, chiedere al fondo di «coprire» il residuo
significherebbe chiedergli di coprire **una cosa che copre lui**. Al primo passaggio il termine vale zero e non si nota; quando un
lotto si ripete sì.

Senza l'atto **non c'è nessun contributo proprio da scorporare**. Non è un ripiego: è la stessa domanda posta *prima* che il fondo
esista come riga contabile.

---

### La quota propria viene dalla stessa sede del secondo termine

Quali righe sono in lavorazione lo dice
[pagamenti.fn_get_righe_in_lavorazione](/dbzero/pagamenti/funzioni/fn_get_righe_in_lavorazione), la stessa sede da cui esce il secondo
termine. Fra quelle, la quota propria sono le righe che nominano l'atto: ciò che si restituisce è sempre parte di ciò che si è tolto.

---

### ⚠️ Vale finché la riga del fondo è in lavorazione

Se il trasferimento fosse già **registrato** quella riga non sarebbe più contata nella quota, lo scorporo verrebbe a zero e il residuo
risulterebbe **più basso del vero**: il fondo sembrerebbe non più capiente.

Non capita, e non per fortuna: un trasferimento registrato porta l'atto a `ESEGUITO`, e chi passa un atto a questa funzione guarda solo quelli
`ASSEGNATO` o `DISPONIBILE`.

⛔ **Chi aggiunge un chiamante deve rispettare questa condizione.** Un test presidia l'invariante: nessun fondo `ASSEGNATO` ha una riga
già registrata.

---

### ⚠️ Il risultato può essere negativo, e si confronta con cura

Su una fattura a credito il residuo è negativo, ed è normale. Il confronto con l'importo di un fondo si fa su segno **e** valore assoluto, con
[script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza). Un «maggiore o uguale» nudo su una sorgente a
credito direbbe sempre di no.

---

### ⭐ Perché è una funzione e non una formula ripetuta

La regola dice se un fondo è ancora dovuto, e la leggono la proposta, l'applicazione, il sync e l'elenco. Due versioni darebbero prima o poi due
risposte diverse alla stessa domanda: una quando il fondo si applica, una quando si sincronizza.

Legge e non scrive. Chi la chiama dopo aver scritto una riga contabile, nella stessa transazione, vede quella riga.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura manca o non è positiva, o l'atto è indicato e non è positivo: è un errore del chiamante, non un
  caso da normalizzare in silenzio.
* `E_FATTURA_NON_TROVATA` — dal saldo: la fattura non esiste, o chi chiama non la vede.

---

### Test

* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — l'invariante: nessun fondo `ASSEGNATO` ha una riga già registrata.
* `db/pgtap/pagamenti/test-saldi-nucleo-unico-v1.sql` — il residuo restituisce la quota del fondo che chiede, e solo quella.

---

{% include-markdown "signature-core.md" %}
