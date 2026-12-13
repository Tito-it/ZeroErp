## 📘 Documentazione Concettuale – Funzione `vendite.fn_sync_contabili_fondo_fattura`

> **Ultimo aggiornamento**: 12 dicembre 2026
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
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — la madre che trova o crea la distinta
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — la formula del saldo effettivo della sorgente
> * [pagamenti.fn_get_saldo_fattura](/dbzero/pagamenti/funzioni/fn_get_saldo_fattura) — il saldo della fattura
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — il reset dei fondi, che toglie ciò che questa funzione scrive

---

### 🎯 Scopo Principale

Porta i fondi fattura assegnati a una fattura figlia nella distinta contabile dei fondi: una riga
per fondo, pronta da registrare. Non scrive movimenti: i movimenti nascono quando la distinta si
registra.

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
sorgente. Se la fattura figlia sta in un lotto di fatturazione, la distinta è quella del lotto,
legata al lotto, e il suo emittente è quello del lotto.

Quando aggiorna una riga che c'è già, la riga passa alla distinta trovata con le chiavi di oggi:
se lotto o data sono cambiati, la riga si sposta di distinta.

---

### 🛟 La rete: una riga che non torna ad `ABBINATA` non si tocca

Se la riga del fondo sta in uno stato **dal quale la matrice non ammette il ritorno ad
`ABBINATA`**, non la si aggiorna: si salta e si scrive un avviso,
`W_FONDO_RIGA_CONTABILE_NON_AGGIORNABILE`, nel diario della fattura. La domanda si fa alla
matrice, non a un elenco di stati, e copre due casi: la riga **registrata**, che vorrebbe dire
l'atto non ancora `ESEGUITO`, e la riga **scartata**, da cui non si torna ad `ABBINATA`.

Questo caso si registra e non si solleva, perché la funzione sta sul percorso del ricalcolo
della fattura. ⚠️ È la rete, non il rimedio: un fondo il cui trasferimento è registrato passa a
`ESEGUITO`, e questo ciclo, che guarda solo gli `ASSEGNATO`, non ci arriva più.

---

### 🔵 L'annullo automatico resta, ed è una scelta

Opera su fondi **già assegnati**, cioè dove il denaro si è già mosso. Toglierlo prima che i
pagamenti abbiano un processo di rimborso lascerebbe scoperto il doppio conteggio: per questo
resta, e dichiara la propria ragione.

---

### ⚠️ Che cosa oggi non copre

* **Fuori da un lotto l'emittente lo decide la sessione.** La funzione non passa l'emittente
  alla madre: senza lotto la distinta dei fondi diventa dell'emittente di chi ha lanciato il
  ricalcolo, anche se la fattura è di un'altra azienda. Con un amministratore che lavora su
  tutti gli emittenti, l'emittente non si risolve e il ricalcolo della fattura fallisce.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la fattura figlia è nulla o non positiva.
* `E_CONFIG_MANCANTE` — manca il centro dei fondi fattura, o lo stato `ABBINATA` delle righe.
* i codici della madre e della sede dell'emittente, quando crea la distinta:
  `E_CONTABILE_EMITTENTE_OBBLIGATORIO`, `E_CONFIG_MANCANTE`, `E_PAGAMENTI_CHIAMATA_NON_VALIDA`.

---

### Test

* `db/pgtap/vendite/test-fondi-fattura.sql` — il sync crea la riga del fondo, anche al secondo
  giro dopo una nuova applicazione dei fondi.
* `db/pgtap/vendite/test-fondo-fattura-eseguito.sql` — il legame con l'atto nella colonna e non
  nel `meta`; dopo la registrazione il sync non riscrive la riga, non annulla il fondo e non ne
  inserisce una seconda.
* `db/pgtap/pagamenti/test-centri-riscossione-vincoli-ruolo.sql` — il centro dei fondi fattura è
  al più uno, quello che il sync cerca.

---

### Note di migrazione

* 2026-08-15 — l'annullo automatico scrive la sua ragione in `motivo`, e il saldo effettivo passa
  alla formula condivisa.
* 2026-08-21 — il legame con l'atto passa dal `meta` alla colonna `fondo_source_id`; nasce la
  rete sulle righe che non tornano ad `ABBINATA`; uno stato `ABBINATA` mancante diventa un errore
  invece di ripiegare su uno stato qualunque.

---

{% include-markdown "signature-core.md" %}
