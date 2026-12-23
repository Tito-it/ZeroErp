## 📘 Documentazione Concettuale – Funzione `script.fn_check_ddt_merce`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da quale lotto, seriale o ubicazione esce ogni voce
>
> Approfondimento funzioni:
>
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — la accoda in fondo ai motivi dell'emissione
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — il verbo che solleva il primo motivo
> * [vendite.fn_ddt_merce_da_movimentare](/dbzero/vendite/funzioni/fn_ddt_merce_da_movimentare) — le voci di merce della bolla
> * [script.fn_check_riga_magazzino](/dbzero/script/funzioni/fn_check_riga_magazzino) — il prelievo che la primitiva accetterebbe
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — il giorno chiuso da un inventario
> * [script.fn_primo_registro_chiuso](/dbzero/script/funzioni/fn_primo_registro_chiuso) — il primo articolo col giorno chiuso
> * [script.fn_motivo_delegato](/dbzero/script/funzioni/fn_motivo_delegato) — come il motivo di una primitiva si veste da motivo del documento
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — la merce che c'è
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino) — i movimenti che la bolla scrive
> * [Gestione DDT](/guide/gestione-ddt) — l'emissione della bolla

---

### 🎯 Scopo Principale

Dice perché una bolla che muove merce non può uscire dal magazzino; se può, o se la bolla non muove merce, risponde con
un elenco vuoto.

Sono i motivi **fisici** dell'emissione: il magazzino, i prelievi, il giorno chiuso, la disponibilità. Li legge la
check dell'emissione, che li accoda dopo i propri, e il verbo del cambio di stato della bolla, che solleva il primo.
Non solleva e non scrive.

---

### Si esce al primo motivo

La check restituisce al più un motivo: una bolla ferma su uno scaffale non si emette comunque, e gli altri motivi
parlerebbero di un documento che non esce. L'ordine è questo:

1. manca il **magazzino di partenza**, o quello di **arrivo** su una bolla di trasferimento;
2. una voce di merce non è coperta dai **prelievi**: nessun prelievo su una voce che lo chiede, o prelievi che non
   tornano con la quantità. Una voce **automatica** (nessuna scelta da fare) non chiede prelievi: li crea il verbo;
3. un prelievo che il magazzino **rifiuterebbe** (articolo, lotto, seriale o ubicazione che non vanno bene lì): è la
   stessa check che chiama la primitiva dei movimenti;
4. il **giorno della bolla è chiuso**, per un suo articolo, da un inventario registrato: l'uscita porta la data della
   bolla;
5. la **merce non c'è**, salvo che la causale di magazzino ammetta la giacenza negativa.

L'arrivo di un trasferimento non si controlla per il giorno chiuso né per l'ubicazione: si scrive alla consegna, con
l'istante di allora.

---

### La disponibilità in due passate

La disponibilità si chiede due volte: prima ogni **posizione** (lotto, seriale, ubicazione) sul solo fisico, poi ogni
**articolo** per il totale della bolla, con i blocchi. I blocchi stanno alla grana dell'articolo: chiesti posizione per
posizione, due lotti da cinque con sette pezzi liberi passerebbero tutti e due, e l'emissione si fermerebbe sul
secondo a pulsante acceso.

La bolla si presenta col proprio documento e col proprio destinatario, come fa la primitiva: un'attesa aperta per lei
e un blocco a favore del suo destinatario non la fermano.

---

### Il motivo parla della bolla

Il codice del motivo è quello della check del magazzino da cui nasce; la ragione e la sua chiave sono invece della
bolla (merce non prelevabile, registro chiuso, merce non disponibile), così il pulsante dice che cosa manca alla bolla.
I `valori` della frase sono quelli della check del magazzino. Nel dettaglio, accanto a quello della check del
magazzino, stanno la bolla, la ragione della check del magazzino e la sua chiave (`riga_reason`, `riga_reason_key`) e,
per il prelievo, la riga e il prelievo. Il vestito lo mette `script.fn_motivo_delegato`, lo stesso per tutte le check
che delegano.

Il giorno chiuso si chiede per ogni articolo che esce, nell'ordine della sua prima riga: il motivo nomina il primo
(`script.fn_primo_registro_chiuso`).

---

### Codici errore

La check non solleva. I motivi portano `E_DDT_MAGAZZINO_OBBLIGATORIO`, `E_DDT_PRELIEVI_INCOMPLETI`,
`E_MAG_REGISTRO_CHIUSO`, oppure il codice della check del magazzino che ha rifiutato il prelievo o la disponibilità.

---

### Test

* `test-ddt-scarico-v1.sql` — i motivi della bolla che scarica.
* `test-ddt-trasferimento-v1.sql` — il magazzino di arrivo.
* `test-blocco-beneficiario-v1.sql` — il blocco a favore del destinatario.
* `test-registro-lucchetti-e-valore-v1.sql`, `test-inventario-alla-data-v1.sql` — il giorno chiuso.
* `test-rubinetto-primo-motivo-v1.sql` — il verbo solleva il primo motivo.

---

### Note di migrazione

* 2026-09-28 — nasce con lo scarico del magazzino dalla bolla.
* 2026-12-22 — i motivi delegati prendono il vestito da `script.fn_motivo_delegato`, e il giorno chiuso porta anche
  lui la ragione della check del magazzino nel dettaglio.

---

{% include-markdown "signature-core.md" %}
