## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_contabile_modificabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga di cui si chiede se si corregge
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, con origine e stato
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro, voce `MODIFICA_RIGA_CONTABILE`
>
> Approfondimento viste:
>
> * [pagamenti.vw_vendite_contabili_righe_azioni](/dbzero/pagamenti/views/vw_vendite_contabili_righe_azioni) — il primo motivo, riga per riga
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_modifica_riga_contabile](/dbzero/pagamenti/funzioni/fn_modifica_riga_contabile) — il verbo che ne solleva il primo motivo
> * [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) — la prima domanda: la riga si lavora?
> * [script.fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta) — la seconda: il contenuto della distinta si tocca?
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il percorso della riga
> * [Linee guida SQL](/linee-guida-sql) — un verbo, le sue colonne (§12.5.4)

---

### 🎯 Scopo Principale

Dice se un operatore può **correggere i fatti** di una riga contabile (importo, date, riferimento):
`[]` se sì, altrimenti l'elenco ordinato dei motivi. La chiamano il verbo, che ne solleva il primo, e
la superficie, che spegne «Correggi» con la stessa frase.

---

### ⭐ Correggere chiede di più che decidere

Abbinare, sospendere e scartare sono **decisioni**: si prendono anche su una distinta validata, e
anche su una riga arrivata da un file. I **fatti** no: si toccano solo su una distinta compilata a
mano e in bozza.

* Sotto una **validata** il contenuto è fermo, e la quadratura col dichiarato resta vera. Si riporta
  la distinta in bozza, si corregge e si valida di nuovo.
* Una riga **arrivata da un file** dice ciò che dice il file: con un importo corretto a mano non
  quadrerebbe più.

---

### Due domande già scritte, nessun predicato nuovo

| Ordine | Chi risponde | Motivi | Chiavi |
| --- | --- | --- | --- |
| 1 | `fn_check_riga_contabile_lavorabile` | `DISTINTA_REGISTRATA`, `DISTINTA_ANNULLATA`, `NON_ATTIVA`, `DISTINTA_GENERATA` | `pagamenti.righe.lavora_reason.*` |
| 2 | `fn_check_riga_contabile_eliminabile_su_distinta` | `DISTINTA_NON_MANUALE`, `DISTINTA_VALIDATA` | `pagamenti.righe.modifica_reason.*` |

La seconda domanda si fa solo se la prima non ha motivi. È la stessa di chi elimina una riga, coi
suoi codici; cambia la chiave di traduzione, perché la frase sul pulsante parla di correggere.

---

### ⚠️ Una riga che non si legge

Una riga inesistente o invisibile risponde `[]`: decide il chiamante. Il verbo ha già preso la riga e
giudicato il perimetro; la superficie parte dalle righe che chi legge vede. Una chiamata con l'id
nullo è `E_SCRIPT_CHIAMATA_NON_VALIDA`.

È `STABLE`, `SECURITY INVOKER`, e non scrive.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il rifiuto del verbo e il motivo sulla
  superficie sotto una validata, dove abbinare resta possibile; il motivo della distinta arrivata da
  un file. ⚠️ Quest'ultimo è un presidio sulla testata composta: una distinta automatica non nasce
  finché non c'è l'import.
* `db/pgtap/config/test-azioni-riga-registro-v1.sql` — la superficie dipende dalla check, il verbo la
  chiama.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
