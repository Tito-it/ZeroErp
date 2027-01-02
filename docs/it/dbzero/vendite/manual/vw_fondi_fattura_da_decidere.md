## 📘 Documentazione Concettuale – Vista `vendite.vw_fondi_fattura_da_decidere`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_fondi_fattura_source](/dbzero/vendite/tabelle/fatture_fondi_fattura_source) — gli atti di fondo
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la sorgente del fondo
> * [vendite.tipi_fondi_fattura](/dbzero/vendite/tabelle/tipi_fondi_fattura) — il tipo di fondo che l'elenco cerca
>
> Approfondimento funzioni:
>
> * [vendite.fn_fondo_fattura_proponibile](/dbzero/vendite/funzioni/fn_fondo_fattura_proponibile) — la proposta, la stessa che usa il giro di fatturazione
> * [vendite.fn_saldo_sorgente_fondo](/dbzero/vendite/funzioni/fn_saldo_sorgente_fondo) — il residuo della sorgente
> * [script.fn_check_importo_in_capienza](/dbzero/script/funzioni/fn_check_importo_in_capienza) — la capienza, la stessa che usa l'applicazione
> * [vendite.fn_cancella_fondo_fattura](/dbzero/vendite/funzioni/fn_cancella_fondo_fattura) — il gesto che toglie un atto dall'elenco
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il fondo fattura visto dagli incassi
> * [Fatturazione](/guide/fatturazione) — la fattura minima e le sue soglie

---

### 🎯 Scopo Principale

L'elenco dei casi di fondo fattura che chiedono una persona: situazioni che il database ha deciso di **non**
risolvere da sé, perché risolverle significherebbe muovere denaro senza che nessuno l'abbia deciso.

Non è un cruscotto e non è una coda di lavoro automatica.

---

### I quattro motivi

| `motivo` | Che cosa è successo | Che cosa può fare una persona |
| --- | --- | --- |
| `PROPOSTA_SENZA_ATTO` | la fattura merita un fondo e non ce l'ha | emetterlo col giro di fatturazione, o lasciar perdere |
| `UTILITY_NON_ATTRIBUIBILE` | è nella banda ma **senza utility**: nessun giro la vedrà mai | completare il dato sulla fattura |
| `IMPORTO_NON_CORRISPONDENTE` | il residuo esiste ma **non assomiglia** al documento | capire da dove viene la riga contabile che lo sfonda |
| `NON_PIU_CAPIENTE` | l'atto c'è, ma la sorgente non lo regge più | cancellare l'atto, o gestire l'incasso arrivato |

---

### ⭐ Presenta, non sana

Nessuna riga di questo elenco ha un gemello automatico che la corregge da solo: i fatti si aggiungono, i saldi si
leggono, le decisioni le prende una persona.

È anche il motivo per cui la vista **non riscrive nessuna regola**: la proposta la dà
`vendite.fn_fondo_fattura_proponibile`, la stessa funzione da cui il giro prende l'importo che scrive, e la capienza
`script.fn_check_importo_in_capienza`, la stessa che decide se un fondo si applica. Così l'elenco non può raccontare
una cosa diversa da quello che il sistema fa.

Un confronto di capienza che non si può fare vale «non capiente»: il caso più anomalo deve restare visibile.

---

### ⭐ `IMPORTO_NON_CORRISPONDENTE`: il silenzio reso visibile

Quando il residuo non corrisponde al documento, la generazione **non fa niente**, ed è corretto: un lotto intero non
si ferma per un caso ordinario. Ma «non fare niente **in silenzio**» è ciò che questa vista rende visibile.

```text
fattura sorgente:   +8,00
riga contabile:    +40,00     ← qualcuno sta lavorando un incasso che la sfonda
residuo:           −32,00     ← un fondo a CREDITO su un documento a DEBITO
```

Non è «un fondo negativo» (quello è legittimo, è metà della banda): è un fondo che **racconta un'altra fattura**.

---

### Una configurazione a metà non è un motivo

Le due soglie del minimo si salvano tutte e due o nessuna: lo garantisce un vincolo. Un motivo «configurazione
incompleta» sarebbe una riga che non può accadere, e insegnerebbe una cosa falsa a chi legge l'elenco.

---

### ⚠️ Il vocabolario dei motivi lo presidia un test

PostgreSQL non ha vincoli sulle colonne di una vista. Il vocabolario è chiuso **per costruzione**, perché i motivi sono
scritti nei rami e nessun dato li produce. Contro un quinto valore aggiunto di nascosto c'è il pgTAP, che asserisce
l'**insieme** dei motivi e non la presenza dei quattro: un test che verifica «ci sono i quattro» resterebbe verde anche
quando ne compare un quinto.

---

### ⚠️ Sicurezza: la vista legge coi diritti di chi la interroga

`security_invoker` è obbligatorio, perché fatture e atti hanno la RLS: ognuno vede i casi del suo perimetro. Va
**ridichiarato a ogni ricreazione della vista**: non compare nella sua definizione, e PostgreSQL lo azzera in
silenzio. Senza, la vista mostrerebbe i fondi di **tutte** le aziende.

Va letta con la connessione **dell'utente**, mai con un ruolo di servizio, altrimenti il perimetro salta comunque.

---

### ⚠️ Due vincoli da conoscere prima di modificarla

1. **Il filtro «definitiva e di minimo» è un pezzo di regola scritto in un secondo posto.** Sta qui perché la vista non
   ha uno scope, mentre la proposta si calcola una volta per documento: senza, girerebbe su ogni fattura del database.
   **Restringe, non decide**: se un giorno la regola si allargasse oltre il minimo, la vista mostrerebbe meno del vero.
2. **L'ordine dei rami non è libero.** I rami senza un valore lasciano la colonna vuota e prendono il tipo da chi il
   valore ce l'ha. PostgreSQL risolve i tipi a coppie, da sinistra: il ramo che non porta nessuna colonna propria
   (`UTILITY_NON_ATTRIBUIBILE`) sta per ultimo.

---

### Una riga per caso, non per fattura

I tre motivi senza atto si escludono fra loro: una fattura senza un atto del tipo cercato compare al più in uno. Il
quarto, `NON_PIU_CAPIENTE`, ha una riga per ogni atto `DISPONIBILE` che la sorgente non regge.

| Colonna | Dove è valorizzata |
| --- | --- |
| `importo_proposto` | solo su `PROPOSTA_SENZA_ATTO` |
| `capienza_attuale` | **sempre**: è il residuo della sorgente adesso |
| `fondo_source_id`, `origine`, `stato_atto`, `importo_atto`, `atto_motivo`, `atto_data` | solo dove un atto esiste (`NON_PIU_CAPIENTE`) |

---

### ⚠️ Che cosa oggi non copre

* **I motivi senza atto guardano un tipo di fondo solo**, `F_F_ADD_ACC`. Una fattura che meriterebbe un fondo di un
  altro tipo non compare (FO-3).
* **La stessa sorgente può comparire due volte.** `NON_PIU_CAPIENTE` guarda invece tutti i tipi: una sorgente con un atto
  di un altro tipo, non più capiente, può stare anche fra i casi senza atto. E due tipi attivi con lo stesso codice
  interno, che nessun vincolo vieta, raddoppierebbero le righe senza atto (FO-8).

---

### Test

* `db/pgtap/vendite/test-fondi-fattura-governo.sql` — un caso per ognuno dei quattro motivi, e l'insieme dei motivi.
* `db/pgtap/script/test-fn-check-importo-in-capienza-v1.sql` — la vista e l'applicazione leggono la stessa regola di
  capienza, e un valore mancante vale «non ci sta».

---

{% include-markdown "signature-core.md" %}
