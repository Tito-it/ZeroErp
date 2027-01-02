## 📘 Documentazione Concettuale – Tabella `vendite.ddt_righe_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — la riga del kit
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da dove esce il componente, quando a muoversi è lui
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta base
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_ddt_riga_componenti_init](/dbzero/vendite/funzioni/fn_ddt_riga_componenti_init) — scrive i componenti di una riga nuova
> * [script.trgfn_componenti_guard_coerenza_bom](/dbzero/script/funzioni/trgfn_componenti_guard_coerenza_bom) — il componente è della distinta
> * [script.trgfn_componenti_guard_obbligatorio](/dbzero/script/funzioni/trgfn_componenti_guard_obbligatorio) — il componente obbligatorio non si toglie
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — il componente in attesa di approvazione è fermo
> * [script.fn_ricalcola_prezzo_padre_da_componenti](/dbzero/script/funzioni/fn_ricalcola_prezzo_padre_da_componenti) — il prezzo del kit
> * [vendite.fn_check_ddt_riga_richiede_prezzo](/dbzero/vendite/funzioni/fn_check_ddt_riga_richiede_prezzo) — quando il prezzo serve
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — i kit sulla bolla
> * [Gestione listini](/guide/gestione-listini) — il prezzo dei componenti e la sua approvazione

---

### 🎯 Scopo Principale

I componenti di una riga di bolla il cui articolo è un kit: una riga per componente della distinta, con la sua quantità e il suo prezzo.

Un articolo che non è un kit non ha righe qui: il suo prezzo sta sulla riga di bolla.

---

### Una copia della distinta, non un rimando

Ogni componente cita la voce della distinta da cui viene e ne copia il coefficiente. La distinta può cambiare dopo: la bolla tiene la sua.

Quando il componente nasce, la voce dev'essere nella distinta dell'articolo della riga, in vigore alla data della bolla. Una voce spenta o chiusa più tardi non ferma le
modifiche che non toccano quel legame. Nella stessa riga un componente compare una volta sola.

La copia dell'articolo componente è ridondante di proposito, e un controllo la tiene uguale alla voce della distinta.

---

### Le quantità

La quantità del componente è quella della riga per il coefficiente, e la scrive il database. Se cambia la riga, i componenti la seguono.

L'unità di misura è quella **del componente**, non del kit: un kit può essere fatto di pezzi, metri e ore.

---

### Il prezzo del kit viene da qui

Il prezzo della riga è la somma dei prezzi dei componenti accesi per il loro coefficiente, e si ricalcola a ogni modifica. Nessuno lo scrive.

| I componenti accesi | Il prezzo della riga |
| --- | --- |
| hanno tutti un prezzo | la somma |
| almeno uno non ha un prezzo | **nessun prezzo** |
| non ce n'è nessuno | zero |

⛔ Con un componente senza prezzo il kit non ha prezzo, e non la somma di quelli rimasti. Un kit senza prezzo lo ferma l'emissione; un kit con un prezzo
**parziale** passerebbe, e arriverebbe in fattura.

Ogni prezzo porta la sua provenienza: a mano, o dal listino con versione e riga.

---

### ⭐ Qui il prezzo può mancare

Su preventivi, ordini, contratti e offerte il prezzo del componente è obbligatorio. Sulla bolla no: un kit è merce come il resto, e viaggia anche quando non si
vende (conto visione, riparazione, trasferimento). Chiedere un prezzo per ogni componente di una campionatura non avrebbe senso.

Prezzo e origine mancano insieme. Il motivo per cui il prezzo non si è trovato resta nel contesto del componente (`esito_codice`).

Se la bolla **vende**, cioè se la causale è fatturabile, due regole restano:

* un componente obbligatorio non ha prezzo zero (`E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO`);
* la bolla non si emette con un componente acceso senza prezzo, o con un prezzo in attesa o rifiutato.

---

### Il componente obbligatorio, e quello in attesa

Un componente che la distinta dice obbligatorio non si spegne e non si toglie da solo (`E_DOC_COMPONENTE_OBBLIGATORIO`): se ne va solo con la sua riga.

Un componente il cui prezzo aspetta un'approvazione è fermo finché la pratica non si chiude (`E_COMPONENTE_PREZZO_PENDENTE`).

Tutto questo solo in bozza: fuori, i componenti non si toccano (`E_RIGA_DOC_NON_BOZZA`).

---

### Magazzino e fattura

* **Magazzino.** Se il kit stesso è gestito a magazzino, esce il kit. Se non lo è, escono i suoi componenti gestiti, e sono loro ad avere i prelievi.
* **Fattura.** All'invio in commessa i prezzi si copiano da qui, senza richiederli al listino. Come un componente si mostra in fattura (nascosto, descritto, con
  il valore) è una regola della presentazione: non decide quali righe ci sono qui.

---

### ⚠️ Che cosa oggi non copre

* **La bolla di riconsegna nasce senza componenti.** I componenti li scrivono solo l'evasione di un ordine e l'inserimento di una riga a mano: la bolla che
  riconsegna un kit reso non ne ha. Se il kit si muove per componenti, la merce riparte e il magazzino non la scarica. (DD-1)

---

### Codici errore

* `E_DOC_RIGA_NON_COMPOSITO`, `E_DOC_COMPONENTE_NON_BOM`, `E_DOC_COMPONENTE_ID_INCOERENTE`, `E_DOC_COMPONENTE_BOM_NON_VALIDA` — il componente non corrisponde alla
  distinta del kit.
* `E_DOC_COMPONENTE_OBBLIGATORIO` — si spegne o si toglie un componente obbligatorio.
* `E_DOC_COMPONENTE_OBBLIGATORIO_PREZZO_ZERO` — prezzo zero su un obbligatorio, in una bolla che vende.
* `E_COMPONENTE_PREZZO_PENDENTE` — si cambia un componente col prezzo in approvazione.
* `E_RIGA_DOC_NON_BOZZA` — la bolla non è più in bozza.

---

### Test

* `db/pgtap/vendite/test-ddt-righe-componenti-v1.sql` — vincoli, trigger, il componente in attesa.
* `db/pgtap/vendite/test-ddt-componenti-senza-prezzo-v1.sql` — il kit senza prezzo, e il prezzo della riga.

---

### Note di migrazione

* 2026-05-13 — una riga per ogni componente della distinta; prima solo per quelli esposti in fattura.
* 2026-08-19 — prezzo e origine diventano facoltativi, solo sulla bolla (brief-ddt-righe-senza-prezzo).
* 2026-10-02 — l'unità di misura del componente è obbligatoria, e il ripiego su quella del kit è ritirato.

---

{% include-markdown "signature-core.md" %}
