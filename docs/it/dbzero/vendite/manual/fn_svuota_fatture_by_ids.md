## 📘 Documentazione Concettuale – Funzione `vendite.fn_svuota_fatture_by_ids`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il saldo da cui esce il contributo
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — la correzione aperta, che la regola `CORREZIONE` pretende
>
> Approfondimento funzioni:
>
> * [vendite.fn_cleanup_fatture_by_ids](/dbzero/vendite/funzioni/fn_cleanup_fatture_by_ids) — la pulizia: svuota e poi cancella la testata
> * [vendite.fn_riporta_fatture_in_bozza](/dbzero/vendite/funzioni/fn_riporta_fatture_in_bozza) — il ritorno in bozza: svuota e tiene la testata
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri, che passa dal ritorno in bozza
> * [vendite.fn_apri_correzione_fattura](/dbzero/vendite/funzioni/fn_apri_correzione_fattura) — l'apertura di una correzione
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) · [script.fn_check_fatture_recuperabili](/dbzero/script/funzioni/fn_check_fatture_recuperabili) · [script.fn_motivo_fatture_legami_fermano](/dbzero/script/funzioni/fn_motivo_fatture_legami_fermano) — i guard, uno per regola
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset, che questa funzione accende
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il reset del lotto, il recupero dei numeri, la correzione

---

### 🎯 Scopo Principale

Svuota un gruppo di fatture e riporta indietro tutto ciò che avevano consumato: storno dell'arrotondamento, fondi,
attività fatturate (che tornano libere), note, riepiloghi, righe, diario. **Non cancella la testata**, e non tocca
il legame col lotto: questo lo decide chi chiama.

---

### Tre regole per tre operazioni

È il pezzo in comune fra operazioni che prima dello svuotamento sono diverse, e dopo anche:

| Regola | Chi la usa | Prima di svuotare | Dopo |
| --- | --- | --- | --- |
| `PULIZIA` | la pulizia, per «riporta in lavorazione», l'annullo del lotto, «togli la fattura» | il guard dei legami della pulizia | chi chiama cancella legame e testata |
| `RECUPERO` | il ritorno in bozza delle fatture: la procedura di recupero dei numeri, e le porte del reset quando una fattura si conserva | il guard del recupero; le fatture devono essere già senza numero, senza tentativi SDI e in bozza | la testata resta nel lotto |
| `CORREZIONE` | l'apertura di una correzione | i legami che fermano il recupero; la fattura deve essere in bozza e avere una correzione aperta | la testata resta, col numero, i tentativi SDI già partiti e le note di testata scritte a mano |

Quando la testata resta (`RECUPERO` e `CORREZIONE`) si tolgono qui anche le cose che la sua cancellazione porterebbe via:
scadenze, indirizzi, atti citati, elenco delle rettifiche e stampe in coda. Gli importi della testata tornano vuoti, come
alla nascita. L'intestazione fotografata del cliente non si tocca.

⭐ Le note di testata si salvano solo nella correzione: le scrive l'operatore, e nessuna generazione le rimetterebbe.

Il gruppo si svuota **in una chiamata sola**: una nota di credito e la sua fattura possono stare in due lotti, e i
legami fra loro si giudicano sul gruppo intero.

---

### ⛔ L'ordine dei passi è portante

1. Le fatture si bloccano per prime, poi l'ambito dell'arrotondamento: lo stesso ordine del ricalcolo dei totali, così
   un ricalcolo in corso finisce prima che se ne legga il contributo.
2. Lo storno legge le fatture ancora intatte. Dal saldo esce il contributo intero, precedente più attuale.
3. Le attività si liberano **prima** di cancellare le righe: si cercano dalla riga, e una riga con un'attività ancora
   agganciata non si cancella.
4. Gli atti si cancellano **dopo** le righe: una riga può nominarne uno.

⚠️ Chi aggiunge un passo non lo mette fra il ripristino e le cancellazioni.

Il significato dei marchi dei giri, e quali attività si liberano, è nella pagina della pulizia.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non guarda il
perimetro: ci arriva solo chi è già passato da un verbo. Accende la porta del reset mentre lavora e la spegne
prima di uscire.

---

### I tre conteggi

Righe cancellate, attività liberate, attività di commessa rimesse da emettere.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — la regola non è una delle tre, o le fatture non arrivano pronte come la regola
  pretende. È un errore **tecnico**: è il verbo che chiama a essere rotto, non una situazione dell'operatore.
* Il primo motivo del guard della regola, col suo codice: un legame ferma lo svuotamento prima che si scriva qualcosa,
  invece di una violazione di chiave esterna a metà del lavoro.

---

### Test

* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` — la regola `RECUPERO`.
* `db/pgtap/vendite/test-correzione-fattura-v1.sql` — la regola `CORREZIONE`.
* `db/pgtap/vendite/test-annulla-lotto-dopo-recupero-v1.sql` — il gruppo misto, le tre porte del reset.
* `db/pgtap/vendite/test-arrotondamento-ambito-idempotenza-v1.sql` — lo storno dell'arrotondamento.

---

{% include-markdown "signature-core.md" %}
