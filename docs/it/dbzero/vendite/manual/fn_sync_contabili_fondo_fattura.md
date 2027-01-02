## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_contabili_fondo_fattura`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — i fondi assegnati che sincronizza
> * [vendite.fatture_fondi_fattura](/dbzero/vendite/tabelle/fatture_fondi_fattura) — la riga del fondo sulla figlia, che toglie quando il fondo cade
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il lotto della fattura figlia, a cui si lega la distinta
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta dei fondi, `GENERATA` e `VALIDATA`
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga del fondo, una per atto
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — la decisione da cui nasce un riporto
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — il centro dei fondi fattura
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — la matrice a cui chiede se la riga torna ad `ABBINATA`
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il chiamante, che la esegue a ogni ricalcolo
> * [pagamenti.fn_prendi_lucchetti_fatture](/dbzero/pagamenti/funzioni/fn_prendi_lucchetti_fatture) — la fila sulle fatture sorgenti
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che trova o crea la distinta
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda della fattura figlia
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — il residuo della sorgente
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — il reset dei fondi, che toglie ciò che questa funzione scrive
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il fondo fattura visto dagli incassi

---

### 🎯 Scopo Principale

Porta i fondi fattura assegnati a una fattura figlia nella distinta contabile dei fondi, una riga per fondo pronta da
registrare, e fa cadere quelli che la sorgente non deve più.

Non scrive movimenti: nascono quando la distinta si registra. È una conseguenza del ricalcolo della fattura, che la esegue **prima** di
sommare i fondi: così il totale nasce già senza quelli caduti. Restituisce quante righe ha inserito, quante aggiornato e quanti fondi
ha annullato.

---

### Una funzione del proprietario senza guard di permesso

Scrive la distinta del fondo, le sue righe e il legame col lotto, che l'applicazione legge soltanto: per questo gira come proprietario.

* **Il permesso non lo chiede**: il gesto è il ricalcolo, che ha la sua porta. L'applicazione la può eseguire perché il ricalcolo gira coi
  diritti di chi lo chiama. Una chiamata diretta non decide niente di nuovo: dà lo stesso esito del ricalcolo.
* **Il perimetro lo rimette lei**, una volta, sulla fattura figlia: una figlia che non esiste, o fuori dal perimetro di chi ricalcola,
  risponde `E_FATTURA_NON_TROVATA`, come la row security.
* **Le GUC delle porte** che si aprono al proprietario (`zeroerp.allow_contabile_riga_delete_override`,
  `zeroerp.maintenance_reset_lotto_draft`) sono spente per la durata della chiamata: una GUC accesa prima aprirebbe una porta che il
  ricalcolo non chiede. All'uscita il chiamante le ritrova come le aveva lasciate. In errore le rimette l'annullamento della
  transazione, o della sua parte che ha preso l'errore.

---

### In fila su tutte le sorgenti, prima di leggere

La funzione legge il residuo di ogni sorgente e poi ci scrive. Prima di cominciare prende i lucchetti di **tutte** le fatture sorgenti, con una
chiamata sola. ⭐ Presi uno alla volta, nell'ordine degli atti, due giri su figlie diverse potrebbero fermarsi a vicenda.

---

### Che cosa fa, fondo per fondo

Lavora sui fondi attivi della figlia in stato `ASSEGNATO` e di tipo `F_F_ADD_ACC`. Per ognuno cerca la riga contabile del suo atto, dalla colonna che
lo nomina, poi:

* se il fondo **deve cadere**, lo toglie (vedi sotto);
* altrimenti crea la riga, oppure aggiorna quella che c'è: fattura sorgente, cliente, importo, date, stato `ABBINATA`.

Il residuo della sorgente non si calcola qui: viene da
[vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo), la stessa formula del controllo di capienza quando i fondi si
applicano.

⚠️ Le righe che crea sono `ABBINATA`, cioè **pronte**: quando la distinta si registra diventano movimenti veri. È corretto, perché la sorgente è
saldata per trasferimento, ma ogni misura di «incassato» deve escludere i centri di riscossione che non sono cassa.

---

### ⭐ Il fondo automatico di una sorgente ormai coperta cade intero

Se il residuo della sorgente, tolto il contributo del fondo, è **zero**, il trasferimento non serve più. Il fondo cade tutto insieme:

1. si toglie la sua riga contabile: altrimenti si registrerebbe un trasferimento annullato;
2. si toglie la riga applicata alla figlia: altrimenti la figlia terrebbe un importo senza provenienza;
3. l'atto va ad `ANNULLATO`, con la ragione in `motivo`. Una ragione già scritta resta.

Per togliere la riga contabile apre la porta del suo guard per quell'atto soltanto, e la richiude subito.

**Due fondi non cadono**, anche a sorgente coperta:

* quello di un **riporto**: lo ha deciso una persona, e lo disfa una persona annullando la sistemazione. Se lo si registra, la sorgente torna a
  debito, e quel debito si vede;
* quello di una figlia **oltre la soglia fiscale**: il credito che porta è in un documento definitivo.

⚠️ Conta solo il residuo **esattamente zero**. Una sorgente pagata in parte, o più del dovuto, non fa cadere il fondo: la riga resta
dell'importo dell'atto.

---

### La distinta dei fondi

La trova o la crea [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile): sul centro dei fondi
fattura, senza canale, `GENERATA`, in stato **`VALIDATA`**, perché non c'è digitazione e nasce già finita. Se la figlia sta in un lotto di
fatturazione, la funzione passa anche quello.

| Fondo | Data della distinta | Data valuta della riga |
| --- | --- | --- |
| **automatico** | la data della fattura sorgente | la più avanti fra quella data e oggi |
| **riporto** | il giorno della conferma, nel fuso dell'azienda | lo stesso giorno |

⭐ Un fondo automatico nasce dalla fattura appena prima e ne porta la data; un riporto è una decisione presa in un altro giorno, anche un anno
dopo, e un ricalcolo non la sposta.

⭐ **L'azienda della distinta è quella della fattura figlia**, non quella della sessione. Il legame col lotto lo giudica il guard
[trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente).

Quando aggiorna una riga che c'è già, la riga passa alla distinta trovata con i dati di oggi: se lotto o data sono cambiati, si sposta di distinta.

---

### ⚠️ La rete: una riga che non torna ad `ABBINATA` non si tocca

Se la riga del fondo sta in uno stato **dal quale la matrice non ammette il ritorno ad `ABBINATA`**, la si salta e si scrive un avviso,
`W_FONDO_RIGA_CONTABILE_NON_AGGIORNABILE`, nel diario della fattura. La domanda si fa alla matrice, non a un elenco di stati: copre la riga
**registrata** (`POSTATA`, `DA_ATTRIBUIRE`) e quella **scartata**.

Il controllo viene **prima** del residuo: un fondo già registrato con la sorgente a zero non deve passare per la caduta.

Si registra e non si solleva, perché la funzione sta sul percorso del ricalcolo. È la rete, non il rimedio: un fondo il cui trasferimento è
registrato passa a `ESEGUITO`, e qui, dove si guardano solo gli `ASSEGNATO`, non arriva più.

---

### ⚠️ Che cosa oggi non copre

* **L'atto caduto resta agganciato alla figlia.** La caduta cambia lo stato e toglie le righe, ma non svuota il riferimento alla fattura. Se poi quella
  fattura va cancellata, la chiave esterna lo impedisce, e il reset dei fondi non guarda gli atti annullati.
* **Un fondo di un altro tipo resta fuori.** Generazione e applicazione accettano qualunque tipo, qui si guarda solo `F_F_ADD_ACC`: l'importo entra nel
  totale della figlia, ma la riga contabile non nasce, la sorgente non risulta mai saldata e l'atto non arriva a `ESEGUITO` (FO-3).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura figlia manca o non è positiva.
* `E_FATTURA_NON_TROVATA` — la fattura figlia non esiste o è fuori dal perimetro di chi
  ricalcola.
* `E_CONFIG_MANCANTE` — manca il centro dei fondi fattura, o lo stato `ABBINATA` delle righe. Uno stato mancante non si sostituisce con un altro.
* I codici del building block e dei trigger della distinta e del legame, quando crea la distinta.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — il sync crea la riga del fondo, anche al secondo
  giro dopo una nuova applicazione dei fondi.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — il legame con l'atto nella colonna; dopo la registrazione il sync non riscrive la
  riga, non annulla il fondo e non ne inserisce una seconda.
* `db/pgtap/pagamenti/test-sistemazioni-giro-4b-v1.sql` — il fondo di un riporto non cade da solo; quello automatico cade intero, e il totale della figlia
  torna il suo; la distinta del riporto porta il giorno della conferma.
* `db/pgtap/pagamenti/test-centri-riscossione-vincoli-ruolo.sql` — il centro dei fondi fattura è
  al più uno, quello che il sync cerca.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — un operatore sulla fattura di un'altra azienda riceve `E_FATTURA_NON_TROVATA`; il chiamante
  ritrova le GUC di porta com'erano, dopo una chiamata riuscita e dopo un errore preso.

---

### Note di migrazione

* 2026-08-15 — l'annullo automatico scrive la sua ragione in `motivo`, e il saldo effettivo passa
  alla formula condivisa.
* 2026-08-21 — il legame con l'atto passa dal `meta` alla colonna `fondo_source_id`; nasce la
  rete sulle righe che non tornano ad `ABBINATA`; uno stato `ABBINATA` mancante diventa un errore
  invece di ripiegare su uno stato qualunque.
* 2026-12-14 — diventa una funzione del proprietario, col perimetro sulla fattura figlia; l'azienda della distinta dei
  fondi diventa quella della fattura figlia. Fino ad allora, fuori da un lotto, la decideva la
  sessione.

---

{% include-markdown "signature-core.md" %}
