## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_contabili_fondo_fattura`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — i fondi assegnati che sincronizza
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il lotto della fattura figlia, a cui si lega la distinta
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta dei fondi, `GENERATA` e `VALIDATA`
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga del fondo, una per atto
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — il centro dei fondi fattura
> * [pagamenti.transizioni_stati_contabile_riga](/dbzero/pagamenti/tabelle/transizioni_stati_contabile_riga) — la matrice a cui chiede se la riga torna ad `ABBINATA`
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il chiamante, che la esegue a ogni ricalcolo
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che trova o crea la distinta
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — l'azienda della fattura figlia
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — la formula del saldo effettivo della sorgente
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — il saldo della fattura
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — il reset dei fondi, che toglie ciò che questa funzione scrive

---

### 🎯 Scopo Principale

Porta i fondi fattura assegnati a una fattura figlia nella distinta contabile dei fondi: una riga
per fondo, pronta da registrare. Non scrive movimenti: i movimenti nascono quando la distinta si
registra.

È una conseguenza del ricalcolo della fattura: la chiama
[vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura). Rende
i contatori delle righe inserite, di quelle aggiornate e dei fondi annullati.

---

### 🔐 Una funzione del proprietario senza guard di permesso

Scrive la distinta del fondo, le sue righe e il legame col lotto, che l'applicazione legge
soltanto: per questo gira come proprietario (`SECURITY DEFINER`, `search_path` fissato). Non è
eseguibile da `PUBLIC`.

* **Il permesso non lo chiede**: il gesto è il ricalcolo, che ha la sua porta. L'applicazione
  la può eseguire perché il ricalcolo gira coi diritti di chi lo chiama, e la chiama. Una
  chiamata diretta non decide niente di nuovo: porta nella distinta i fondi già assegnati alla
  fattura, lo stesso esito del ricalcolo.
* **Il perimetro lo rimette lei**, una volta, sulla fattura figlia, perché il proprietario non
  è filtrato dalla row security: una fattura figlia che non esiste, o fuori dal perimetro di
  chi ricalcola, risponde `E_FATTURA_NON_TROVATA`, come la row security.
* **Le GUC delle porte** «GUC + proprietario» sono spente per la durata della chiamata
  (`zeroerp.allow_contabile_riga_delete_override`, `zeroerp.maintenance_reset_lotto_draft`):
  dentro una funzione del proprietario una GUC accesa prima aprirebbe una porta che il
  ricalcolo non chiede. Il sync è un passaggio interno del ricalcolo, non il gesto:
  all'ingresso salva le due GUC e le spegne, prima di ritornare le
  rimette, e il chiamante le ritrova come le aveva lasciate. In errore le rimette PostgreSQL,
  annullando la sottotransazione di chi prende l'errore, o la transazione. Un `SET` nella
  dichiarazione farebbe lo stesso, ma su una GUC personalizzata lo concede solo il superuser.

---

### Che cosa fa, fondo per fondo

Lavora sui fondi della fattura figlia in stato `ASSEGNATO` e di tipo `F_F_ADD_ACC`. Per ognuno
cerca la riga contabile del suo atto, sulla colonna `fondo_source_id`, poi:

* se la sorgente risulta già coperta (saldo effettivo zero), porta il fondo ad `ANNULLATO` e ne
  scrive la ragione in `motivo`, senza sovrascrivere una ragione già presente;
* altrimenti crea la riga, oppure aggiorna quella che c'è: fattura sorgente, cliente, importo,
  date, stato `ABBINATA`, e il riferimento `FONDO_SRC_<atto>`.

Il saldo effettivo non si calcola qui: si legge da
[vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo), la stessa
formula che usa il guard di capienza quando i fondi si applicano. Due copie della regola darebbero
prima o poi due risposte diverse alla stessa domanda.

⚠️ Le righe che crea sono `ABBINATA`, cioè **pronte**: quando la distinta si registra diventano
movimenti veri. È corretto, perché la sorgente è saldata per trasferimento, ma ogni misura di
«incassato» deve escludere i centri di riscossione che non sono cassa.

---

### La distinta dei fondi

La distinta la trova o la crea
[fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile):
sul centro dei fondi fattura, senza canale, `GENERATA`, in stato **`VALIDATA`**, perché non c'è
digitazione e nasce già finita. Data contabile e data di registrazione sono la data della fattura
sorgente, per un fondo nato dalla fattura; per un riporto, che è una decisione presa in un altro
giorno, sono il giorno della conferma: `data_assegnazione` letta nel fuso dell'azienda con
[script.fn_giorno_operativo](/dbzero/script/funzioni/fn_giorno_operativo). Se la fattura figlia sta in un lotto di fatturazione, la distinta è quella del lotto,
legata al lotto.

⭐ **L'azienda della distinta è quella della fattura figlia**, non quella della sessione: la
funzione la passa al building block. Così la distinta dei fondi è dell'azienda della fattura
anche fuori da un lotto. Il legame col lotto lo giudica il guard
[trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente).

Quando aggiorna una riga che c'è già, la riga passa alla distinta trovata con le chiavi di oggi:
se lotto o data sono cambiati, la riga si sposta di distinta.

---

### 🛟 La rete: una riga che non torna ad `ABBINATA` non si tocca

Se la riga del fondo sta in uno stato **dal quale la matrice non ammette il ritorno ad
`ABBINATA`**, non la si aggiorna: si salta e si scrive un avviso,
`W_FONDO_RIGA_CONTABILE_NON_AGGIORNABILE`, nel diario della fattura. La domanda si fa alla
matrice, non a un elenco di stati, e copre i casi della riga **registrata** (`POSTATA`,
`DA_ATTRIBUIRE`), che vorrebbe dire l'atto non ancora `ESEGUITO`, e della riga **scartata**, da
cui non si torna ad `ABBINATA`. Il sync non tocca le righe sotto una distinta registrata.

Questo caso si registra e non si solleva, perché la funzione sta sul percorso del ricalcolo
della fattura. ⚠️ È la rete, non il rimedio: un fondo il cui trasferimento è registrato passa a
`ESEGUITO`, e questo ciclo, che guarda solo gli `ASSEGNATO`, non ci arriva più.

---

### 🔵 L'annullo automatico resta, ed è una scelta

Opera su fondi **già assegnati**, cioè dove il denaro si è già mosso. Toglierlo prima che i
pagamenti abbiano un processo di rimborso lascerebbe scoperto il doppio conteggio: per questo
resta, e dichiara la propria ragione.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura figlia è nulla o non positiva.
* `E_FATTURA_NON_TROVATA` — la fattura figlia non esiste o è fuori dal perimetro di chi
  ricalcola.
* `E_CONFIG_MANCANTE` — manca il centro dei fondi fattura, o lo stato `ABBINATA` delle righe.
* i codici del building block, della sede dell'emittente e dei trigger della distinta e del
  legame, quando crea la distinta.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — il sync crea la riga del fondo, anche al secondo
  giro dopo una nuova applicazione dei fondi.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — il legame con l'atto nella colonna e non
  nel `meta`; dopo la registrazione il sync non riscrive la riga, non annulla il fondo e non ne
  inserisce una seconda.
* `db/pgtap/pagamenti/test-centri-riscossione-vincoli-ruolo.sql` — il centro dei fondi fattura è
  al più uno, quello che il sync cerca.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — la funzione è `SECURITY DEFINER`; un
  operatore sulla fattura di un'altra azienda riceve `E_FATTURA_NON_TROVATA`; il chiamante
  ritrova le GUC di porta com'erano, dopo una chiamata riuscita e dopo un errore preso.

---

### Note di migrazione

* 2026-08-15 — l'annullo automatico scrive la sua ragione in `motivo`, e il saldo effettivo passa
  alla formula condivisa.
* 2026-08-21 — il legame con l'atto passa dal `meta` alla colonna `fondo_source_id`; nasce la
  rete sulle righe che non tornano ad `ABBINATA`; uno stato `ABBINATA` mancante diventa un errore
  invece di ripiegare su uno stato qualunque.
* 2026-12-14 — diventa una funzione del proprietario senza guard di permesso, col perimetro
  sulla fattura figlia e le GUC di porta spente per la durata della chiamata; l'azienda della distinta dei
  fondi diventa quella della fattura figlia. Fino ad allora, fuori da un lotto, la decideva la
  sessione.
* 2026-12-14 — revisione pagamenti, giro 2b: delle tre GUC di porta ne restano due, perché
  `app.registrazione_tardiva_riga_id` esce con la registrazione tardiva.
* 2026-12-20 — il giorno del riporto si legge con `script.fn_giorno_operativo` invece della
  conversione di fuso scritta in linea: il giorno operativo ha un solo punto che lo calcola.

---

{% include-markdown "signature-core.md" %}
