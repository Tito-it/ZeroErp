## 📘 Documentazione Concettuale – Funzione `vendite.fn_crea_revisione_offerta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta e le sue revisioni
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni copiate
> * [vendite.offerte_commerciali_eccezioni_componenti](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni_componenti) — i componenti copiati
> * [vendite.offerte_commerciali_utilities](/dbzero/vendite/tabelle/offerte_commerciali_utilities) — la scheda di fornitura copiata
> * [vendite.offerte_commerciali_indirizzi](/dbzero/vendite/tabelle/offerte_commerciali_indirizzi) — gli indirizzi copiati
>
> Approfondimento funzioni:
>
> * [vendite.fn_offerta_proietta_stato_revisione](/dbzero/vendite/funzioni/fn_offerta_proietta_stato_revisione) — porta a superata l'offerta di partenza
> * [script.fn_check_prezzi_in_attesa](/dbzero/script/funzioni/fn_check_prezzi_in_attesa) — ferma la revisione con un prezzo in attesa
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — le note di riga
> * [vendite.fn_crea_revisione_preventivo](/dbzero/vendite/funzioni/fn_crea_revisione_preventivo) — la gemella del preventivo
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le revisioni

---

### 🎯 Scopo Principale

Crea la revisione successiva di un'offerta emessa: un'offerta nuova in bozza con le stesse condizioni, da correggere e rimandare al cliente. Restituisce il suo id.

È tutto in una transazione, e l'offerta di partenza passa a superata.

---

### Solo da un'offerta emessa

Una bozza si modifica direttamente. Un'offerta accettata, rifiutata, superata o annullata non si revisiona (`E_OFFERTA_REVISIONE_STATO_NON_AMMESSO`).

---

### Prima l'esito, poi la revisione

Se un prezzo dell'offerta è **in attesa di approvazione**, su un'eccezione o su un suo componente acceso, la revisione non si crea (`E_DOC_PREZZO_PENDENTE`). Copiato, resterebbe legato alla pratica della revisione vecchia, e sulla nuova
l'attesa non finirebbe mai. È lo stesso controllo che spegne il pulsante.

Approvati e rifiutati non fermano.

---

### Che cosa si copia

* **Testata**: cliente, fornitura, azienda, listino, variazione globale, validità, regole del canone, `meta`, e la scelta dei prezzi bloccati.
* **Eccezioni accese**, con prezzo, quantità e provenienza del prezzo. Quelle spente restano indietro.
* **Tutti i componenti** di quelle eccezioni, anche gli opzionali spenti: spegnerne uno è una scelta di chi ha fatto l'offerta, e la revisione è la stessa offerta.
* **Approvazioni del prezzo**, uguali, sulle eccezioni e sui componenti. ⭐ Azzerarle lascerebbe un prezzo fuori soglia senza nessuna marca, e potrebbe arrivare al contratto senza che nessuno l'abbia autorizzato.
* **Scheda di fornitura** e **indirizzi**, tutti.
* **Note di riga**, col loro flag di stampa. Quelle di testata restano alla revisione di partenza.

---

### Che cosa nasce nuovo

* **Codice e uid**: la revisione è un documento a sé.
* **Numero di revisione**, uno in più, e il rimando a quella di partenza.
* **Data del documento**: oggi.
* **Date di emissione, accettazione, rifiuto e annullamento**: vuote, le scriveranno i suoi passaggi.
* ⭐ **La versione di listino non si eredita.** La revisione è una proposta nuova, mandata un altro giorno: segue il listino in vigore e congela la sua versione quando si emette. Copiando la vecchia, una revisione su una versione ormai finita non si
  emetterebbe più.

---

### Il componente spento in attesa perde la marca

È l'eccezione alla copia delle approvazioni: un componente **spento** col prezzo in attesa non ferma la revisione, ma arriva senza marca e senza pratica. Fermare la revisione la bloccherebbe per sempre, perché nessuno darebbe mai un esito a un
componente che non si usa.

---

### L'offerta di partenza passa a superata

Lo fa il sistema alla nascita della revisione, non questa funzione: vale quindi per qualunque strada crei una revisione. Se la revisione si annulla, o si cancella da bozza, e non ne resta un'altra viva, l'offerta di partenza torna emessa.

---

### ⚠️ Che cosa oggi non copre

* **La valuta non si copia.** La revisione la ricalcola da capo: se l'offerta ne aveva una diversa dal default, la moneta cambia a importi invariati, senza un errore (OC-1). La gemella del preventivo la copia.
* **Due revisioni insieme.** La funzione non blocca l'offerta di partenza, e nessun vincolo ammette una sola revisione viva (OC-8).
* **Il componente copiato senza marca** non chiede una nuova approvazione quando si riaccende: per i componenti quel giro non c'è ancora.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — l'offerta non è indicata.
* `E_OFFERTA_NON_TROVATA` — l'offerta non c'è, o è fuori perimetro.
* `E_OFFERTA_REVISIONE_STATO_NON_AMMESSO` — l'offerta non è emessa.
* `E_DOC_PREZZO_PENDENTE` — un prezzo è in attesa.

---

### Test

* `db/pgtap/vendite/offerte_commerciali/test_fn_crea_revisione_offerta.sql` — la copia, gli stati, il superamento.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — i componenti.
* `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` — il componente spento in attesa.
* `db/pgtap/vendite/test-indirizzi-documento-seguono-cliente-v1.sql` — gli indirizzi.
* `db/pgtap/vendite/test-contratto-prezzi-bloccati-v1.sql` — la scelta dei prezzi bloccati.

---

### Note di migrazione

* 2026-06-01 — le approvazioni del prezzo si copiano invece di azzerarsi.
* 2026-09-24 — un prezzo in attesa ferma la revisione.
* 2026-10-05 — si copiano i componenti. Prima la revisione di un'offerta con un kit nasceva senza i suoi pezzi, e li perdeva anche il contratto (brief-db-righe-esclusione-solo-non-si-vende).
* 2026-10-07 — la versione di listino non si eredita (brief-db-offerta-emissione-ed-erogazione).
* 2026-10-11 — si copiano gli indirizzi (brief-db-indirizzi-documento-seguono-il-cliente).
* 2026-12-09 — si copiano le note di riga (brief-db-righe-documento-posizione-descrizione-note).

---

{% include-markdown "signature-core.md" %}
