## 📘 Documentazione Concettuale – Funzione `magazzino.fn_storna_movimenti_sorgente`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro che storna
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — `STORNO_POS` e `STORNO_NEG`
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva, che scrive lo storno nel suo ramo
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — l'annullo della bolla
> * [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso) — l'annullo del reso
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — il controllo che lo storno di un'entrata attraversa
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — l'annullo della bolla emessa

---

### 🎯 Scopo Principale

**Storna i movimenti di un documento**: per ogni movimento del documento che non è uno storno e non
è già stornato scrive il movimento contrario, attraverso la primitiva. Ritorna una riga per storno:
il movimento nuovo, l'originale, la quantità.

Il documento si nomina con il tipo (`p_sorgente_tipo_id`) e **una** chiave, `p_sorgente_id` o
`p_sorgente_uid`. La funzione non nomina le tabelle dei documenti: vale per qualunque tipo.

---

### Chi la chiama

L'applicazione non la esegue: la chiamano due verbi, dentro la propria transazione.

* [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt), all'annullo di una
  bolla emessa che muove merce: storna le uscite della bolla;
* [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso), all'annullo di un reso
  confermato che muove merce: storna i carichi del reso.

Tutti e due stornano il documento intero.

---

### Le righe: tutto, alcune, nessuna

`p_sorgente_righe` restringe lo storno alle righe del documento indicate (il `sorgente_riga` dei
movimenti). Vuoto (`NULL`) vuol dire **tutto il documento**; un elenco senza elementi vuol dire
**niente**: la funzione non storna nulla e ritorna zero righe.

---

### Lo specchio lo compone la funzione

Per ogni originale la funzione legge la riga del registro e compone lo storno da lì: stesso
articolo, magazzino, provenienza intera (tipo, documento, riga, dettaglio) e posizione (lotto,
seriale, ubicazione), quantità opposta, data di oggi. La causale segue il verso: `STORNO_POS` per
annullare un'uscita, `STORNO_NEG` per annullare un'entrata. Il costo non lo passa: la primitiva
mette quello dell'originale.

Gli originali si stornano **dal più recente**: in un documento che ha un'uscita e poi l'entrata che
ne deriva, l'entrata si storna per prima.

---

### Lo storno doppio non passa

Tre presidi, uno dentro l'altro:

* la funzione sceglie solo movimenti che non sono storni e che nessuno ha ancora stornato;
* la primitiva rifiuta lo storno di un movimento già stornato (`E_MAG_STORNO_INCOERENTE`);
* l'indice unico `uq_mag_movimenti_storno_di` fa da rete: un movimento ha al più uno storno.

---

### Lo storno passa dai controlli della primitiva

Lo storno è un movimento come gli altri, e la primitiva lo controlla per intero. In particolare lo
storno di un'**entrata** è un'uscita: se nel frattempo la merce è già uscita di nuovo, lo storno è
rifiutato (`E_MAG_GIACENZA_INSUFFICIENTE`) e con lui l'annullo, perché il registro non va sotto
zero per un annullo.

---

### ⚠️ Che cosa oggi non copre

* **Lo storno di un'entrata passa dai blocchi.** La causale `STORNO_NEG` non è una rettifica, quindi
  il controllo di uscita conta anche i blocchi di altri: un blocco manuale può impedire di annullare
  un reso, cioè la promessa vince sul fatto. La correzione prevista: nel ramo dello storno il
  controllo ignora i blocchi e guarda solo il fisico.
* **L'annullo della bolla storna solo se parte dallo stato di emissione.** Il verbo della bolla
  chiama lo storno quando l'annullo parte da «emessa»; anche una bolla spedita o consegnata ha
  movimenti (quella di trasferimento consegnata ha gli arrivi), e una transizione d'annullo da quegli
  stati lascerebbe il registro falso senza errore. La correzione prevista: si storna quando il
  documento ha movimenti non stornati, qualunque sia lo stato di partenza.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — manca il tipo, oppure le chiavi del documento non sono esattamente
  una;
* dalla primitiva, per ogni storno: `E_MAG_STORNO_INCOERENTE`, `E_MAG_GIACENZA_INSUFFICIENTE`,
  `E_MAG_MERCE_BLOCCATA` e gli altri motivi dei suoi passi.

---

### Test

* `db/pgtap/magazzino/test-sorgente-registro-v1.sql` — l'annullo della bolla storna per documento,
  uno storno per uscita con la provenienza copiata; lo storno senza la chiave del documento;
* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — l'annullo della bolla emessa al costo
  dell'originale, e le giacenze dopo;
* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — l'app non la esegue;
* `db/pgtap/dbops/test-presidi-magazzino-grana-v1.sql` — i presidi del registro alla grana della
  provenienza.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`, per l'annullo della bolla.
* 2026-11-08 — lo storno lavora per documento (tipo e chiave del documento), e le righe diventano
  un filtro facoltativo (`brief-db-sorgente-documento-e-riga`).

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
