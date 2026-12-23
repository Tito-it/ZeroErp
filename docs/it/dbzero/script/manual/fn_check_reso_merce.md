## 📘 Documentazione Concettuale – Funzione `script.fn_check_reso_merce`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_rientri](/dbzero/vendite/tabelle/resi_righe_rientri) — in quale prelievo della bolla e in quale ubicazione rientra ogni voce
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — i prelievi d'origine, con lotto e seriale
>
> Approfondimento funzioni:
>
> * [script.fn_available_actions_reso](/dbzero/script/funzioni/fn_available_actions_reso) — spegne «Conferma» e mostra il motivo
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — il verbo che solleva il primo motivo
> * [vendite.fn_reso_merce_da_rientrare](/dbzero/vendite/funzioni/fn_reso_merce_da_rientrare) — le voci di merce del reso
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — il rientro che la primitiva accetterebbe
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — il giorno chiuso da un inventario
> * [script.fn_primo_registro_chiuso](/dbzero/script/funzioni/fn_primo_registro_chiuso) — il primo articolo col giorno chiuso
> * [script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato) — come il motivo di una primitiva si veste da motivo del documento
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la gemella sull'uscita della bolla
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — i movimenti che il reso scrive

---

### 🎯 Scopo Principale

Dice perché un reso che fa rientrare merce non si può confermare; se si può, o se il reso non muove merce, risponde
con un elenco vuoto.

Sono i motivi **fisici** della conferma: il magazzino di rientro, i rientri, il giorno chiuso, il tetto di quanto era
uscito. Li legge la capability del reso, che spegne «Conferma», e il verbo della conferma, che solleva il primo. Non
solleva e non scrive.

---

### Si esce al primo motivo

La check restituisce al più un motivo, in quest'ordine:

1. manca il **magazzino di rientro**;
2. una voce non è coperta dai **rientri**: la riga uscita intera rientra per la quantità resa, né più né meno; un
   componente rientra al più per la sua proporzione; una riga senza rientri con una voce che non è automatica chiede
   la scelta;
3. un rientro che il magazzino **rifiuterebbe**: è la stessa check che chiama la primitiva dei movimenti, col lotto e
   il seriale del prelievo da cui la merce era uscita;
4. il **giorno del reso è chiuso**, per un suo articolo, da un inventario registrato: l'entrata porta la data del
   reso;
5. da un prelievo **rientrerebbe più di quanto era uscito**.

---

### ⭐ I rientri automatici contano come già scritti

Una voce automatica (un solo prelievo d'origine, nessuna scelta da fare) non ha ancora il suo rientro: lo crea la
conferma. La check la conta come se ci fosse già, perché la capability parla prima della conferma e deve dire la
stessa cosa del verbo.

---

### Il tetto per prelievo, fra tutti i resi

Da un prelievo della bolla non può rientrare più di quanto ne era uscito, sommando questo reso e tutti gli altri resi
della stessa merce che non sono annullati. L'annullato lo dice la colonna dello stato del reso, non il suo codice.

Il conto è esatto solo se due conferme non corrono insieme: la conferma prende il lucchetto della bolla d'origine
prima di chiamare la check.

---

### Il motivo parla del reso

Quando il motivo nasce da una check del magazzino, il codice è quello della check; la ragione e la sua chiave sono del
reso (merce non ricollocabile, registro chiuso). I `valori` della frase sono quelli della check del magazzino. Nel
dettaglio, accanto a quello della check del magazzino, stanno il reso, la ragione della check del magazzino e la sua
chiave (`riga_reason`, `riga_reason_key`) e, per il rientro, la riga e il rientro. Il vestito lo mette
`script.fn_motivo_delegato`.

Il giorno chiuso si chiede per ogni articolo che rientra, nell'ordine della sua prima riga
(`script.fn_primo_registro_chiuso`).

---

### Codici errore

La check non solleva. I motivi portano `E_RESO_MAGAZZINO_OBBLIGATORIO`, `E_RESO_RIENTRI_INCOMPLETI`,
`E_MAG_REGISTRO_CHIUSO`, `E_RESO_RIENTRO_OLTRE_USCITO`, oppure il codice della check del magazzino che ha rifiutato il
rientro.

---

### Test

* `test-reso-carico-v1.sql`, `test-reso-carico-kit-seriali-v1.sql` — i motivi del reso che carica, anche coi
  componenti dei kit e i seriali.
* `test-inventario-alla-data-v1.sql` — il giorno chiuso.
* `test-reso-stati-dal-vocabolario-v1.sql` — i resi annullati fuori dal tetto.
* `test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo.

---

### Note di migrazione

* 2026-09-29 — nasce col carico del magazzino dal reso.
* 2026-11-14 — i resi annullati si riconoscono dalla colonna dello stato, non più dal codice.
* 2026-12-22 — i motivi delegati prendono il vestito da `script.fn_motivo_delegato`, e il giorno chiuso porta anche
  lui la ragione della check del magazzino nel dettaglio.

---

{% include-markdown "signature-core.md" %}
