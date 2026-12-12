## 📘 Documentazione Concettuale – Funzione `magazzino.fn_storna_movimenti_sorgente`

> **Ultimo aggiornamento**: 10 dicembre 2026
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
  bolla: storna le uscite e, per una bolla di trasferimento consegnata, gli arrivi;
* [vendite.fn_annulla_reso](/dbzero/vendite/funzioni/fn_annulla_reso), all'annullo di un reso:
  storna i carichi del reso.

Tutti e due stornano il documento intero, e la chiamano **a ogni annullo**, da qualunque stato: che
cosa c'è da stornare lo dice il **registro**. Un documento che non ha mai mosso merce non ha
movimenti, e non si scrive niente. Non si chiede se il documento «muove merce», perché quella risposta
viene dalla configurazione di oggi (la causale di trasporto, l'articolo gestito), che dopo l'emissione
può essere cambiata.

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
annullare un'uscita, `STORNO_NEG` per annullare un'entrata. Costo e valore non li passa: la primitiva
mette quelli dell'originale (lo storno di un carico porta via al massimo il valore che c'è).

Gli originali si stornano **dal più recente**: in un documento che ha un'uscita e poi l'entrata che
ne deriva, l'entrata si storna per prima.

---

### I blocchi consumati tornano aperti

Se l'originale è un'uscita che aveva consumato dei blocchi, dopo averla stornata la funzione li riapre
([fn_riapri_blocchi_consumati](/dbzero/magazzino/funzioni/fn_riapri_blocchi_consumati)): la consegna
non è avvenuta, e la merce torna riservata a chi l'aveva.

---

### Lo storno doppio non passa

Tre presidi, uno dentro l'altro:

* la funzione prende i lucchetti di tutti i movimenti del documento **prima** del primo storno, e solo
  dopo sceglie quelli che non sono storni e che nessuno ha ancora stornato: chi annullava lo stesso
  documento ha finito, e i suoi non ci sono più;
* la primitiva rifiuta lo storno di un movimento già stornato (`E_MAG_STORNO_INCOERENTE`);
* l'indice unico `uq_mag_movimenti_storno_di` fa da rete: un movimento ha al più uno storno.

---

### Lo storno passa dai controlli della primitiva

Lo storno è un movimento come gli altri, e la primitiva lo controlla per intero. In particolare lo
storno di un'**entrata** è un'uscita: se nel frattempo la merce è già uscita di nuovo, lo storno è
rifiutato (`E_MAG_GIACENZA_INSUFFICIENTE`) e con lui l'annullo, perché il registro non va sotto
zero per un annullo. I **blocchi** invece non lo fermano: lo storno annulla un fatto, e una promessa
non può impedirlo.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — manca il tipo, oppure le chiavi del documento non sono esattamente
  una;
* dalla primitiva, per ogni storno: `E_MAG_STORNO_INCOERENTE`, `E_MAG_GIACENZA_INSUFFICIENTE` e gli
  altri motivi dei suoi passi.

---

### Test

* `db/pgtap/magazzino/test-sorgente-registro-v1.sql` — l'annullo della bolla storna per documento,
  uno storno per uscita con la provenienza copiata; lo storno senza la chiave del documento;
* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` — l'annullo della bolla emessa al costo
  dell'originale, e le giacenze dopo;
* `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` — lo storno sotto il blocco di un
  altro, quello rifiutato perché la merce è uscita, l'annullo dopo che la causale di trasporto è
  cambiata;
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — i blocchi riaperti, l'annullo di una bozza;
* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — l'app non la esegue;
* `db/pgtap/dbops/test-presidi-magazzino-grana-v1.sql` — i presidi del registro alla grana della
  provenienza.

---

### Note di migrazione

* 2026-09-28 — nasce con `brief-db-magazzino-lotto-3-scarico-da-ddt`, per l'annullo della bolla.
* 2026-11-08 — lo storno lavora per documento (tipo e chiave del documento), e le righe diventano
  un filtro facoltativo (`brief-db-sorgente-documento-e-riga`).
* 2026-12-10 — `brief-db-revisione-magazzino`: prende i lucchetti prima di scegliere, riapre i blocchi
  consumati, e i due verbi la chiamano a ogni annullo.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
