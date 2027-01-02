## 📘 Documentazione Concettuale – Tabella `vendite.registri_fatturazione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.registri_fatturazione_progressivi](/dbzero/vendite/tabelle/registri_fatturazione_progressivi) — i contatori del registro
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie, coi default della forma del numero
> * [vendite.tipi_doc_fiscale_registri](/dbzero/vendite/tabelle/tipi_doc_fiscale_registri) — per le fatture: quale tipo documento e natura numera ogni registro
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda a cui il registro appartiene
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore che consegna i numeri
> * [vendite.fn_assegna_numero_documento](/dbzero/vendite/funzioni/fn_assegna_numero_documento) — compone il numero con la forma del registro
> * [vendite.fn_provision_registri](/dbzero/vendite/funzioni/fn_provision_registri) — come nasce un registro
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — libera i numeri di fatture mai partite, dalla pagina del registro
> * [script.fn_check_registro_disattivabile](/dbzero/script/funzioni/fn_check_registro_disattivabile) — quando si può spegnere
> * [script.fn_check_registro_forma_modificabile](/dbzero/script/funzioni/fn_check_registro_forma_modificabile) — quando si può cambiare la forma del numero
> * [script.fn_check_registro_serie_ammessa](/dbzero/script/funzioni/fn_check_registro_serie_ammessa) — quando può avere una serie
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — il quadro intero
> * [Emittenti fiscali](/guide/emittenti-fiscali) — i registri di un'azienda

---

### 🎯 Scopo Principale

Definisce i sezionali di numerazione: chi conta i documenti di un'azienda, di che specie, con quale serie, forma e data.

Ogni documento numerato si aggancia a un registro, e il registro ne governa il numero.

---

### ⛔ Il nome dice meno di quello che la tabella fa

Si chiama `registri_fatturazione`, ma numera anche merce in uscita, ordini, resi, commesse e distinte d'incasso. Il nome
resta: cambiarlo toccherebbe tabelle, funzioni, viste e colonne in due schemi, senza cambiare nessun comportamento. È un
debito dichiarato.

⚠️ Ne discende una regola di lettura: chi trova questo nome non deve dedurne «fattura». La specie si chiede alla
**famiglia**.

---

### La famiglia: che specie di documento numera

È una voce di `vendite.famiglie_documento`: `FATTURA`, `DDT_VENDITA`, `ORDINE_VENDITA`, `COMMESSA`, `RESO_VENDITA`,
`DISTINTA_INCASSO`. Il motore è lo stesso per tutte. Cambia la strada per trovare il registro:

* per la **fattura** dipende dal tipo documento e dalla natura, e passa da `vendite.tipi_doc_fiscale_registri`;
* per **ogni altra famiglia** bastano azienda e, se c'è, utility.

---

### ⛔ Un registro appartiene a un'azienda sola

L'azienda è obbligatoria, perché il registro è la chiave del contatore. Due aziende sullo stesso registro non
produrrebbero numeri doppi, perché il contatore è uno solo, ma **spezzerebbero l'attribuzione**: nessuna delle due avrebbe
una progressione propria, e nessun errore lo direbbe. Sulle fatture un guard controlla che registro e documento siano
della stessa azienda.

L'**utility** è facoltativa. Vuota vuol dire «per tutte»; valorizzata, il registro vince su quello generale per i
documenti di quella utility, che dev'essere una di quelle gestite dall'azienda.

---

### Quanti registri può avere un'azienda

* Per le famiglie diverse dalla fattura, **uno** per azienda e utility. L'unicità non guarda se il registro è acceso: uno
  spento occupa ancora il suo posto.
* Per la fattura, **quanti ne servono**: le fatture e le note di credito possono avere registri separati. Ma la stessa
  coppia (tipo documento, natura) sta su un registro solo per azienda e utility: `E_REGISTRO_COPPIA_GIA_COPERTA`.

⚠️ Quest'ultima regola si può rompere anche spostando un registro. Cambiarne l'azienda o l'utility sposta tutti i suoi
collegamenti, e il guard rifiuta se uno di loro finirebbe accanto a un registro che copre già la stessa coppia.

---

### Che data porta il documento

Vale per le fatture. La politica della data sta sul registro perché è lì che vive la sequenza: la regola della data e
quella del numero devono stare insieme.

| Politica | Data della fattura |
| --- | --- |
| `OGGI` (il default) | il giorno operativo: fattura immediata |
| `FINE_MESE_COMPETENZA` | l'ultimo giorno del mese di competenza: fattura differita |

⭐ Un lotto può contenere documenti di registri diversi. Con la regola sul registro ognuno prende da sé la data giusta.
Una data dichiarata sul lotto scavalca la politica, per tutti i documenti di quel lotto.

⚠️ La differita in ritardo si scontra per costruzione con l'ordine delle date: la fine di un mese arretrato è anteriore
all'ultimo numero emesso. Per questo il documento nasce già spostato su una data ammessa
([vendite.fn_calcola_data_documento](/dbzero/vendite/funzioni/fn_calcola_data_documento)), e l'operatore vede la data
minima prima di sceglierne una.

Il registro può anche dichiarare un **limite di emissione** suo, al posto di quello generale: i giorni per ogni fattura, e
il giorno del mese successivo per la sola differita. Sulle altre famiglie politica e limiti non si possono impostare.

---

### ⚠️ L'ordine delle date vale solo per le fatture

«Non si numera un documento con una data anteriore all'ultimo già numerato» è una regola fiscale. Accesa altrove
respingerebbe il documento di trasporto della spedizione di ieri, inserito stamattina dopo uno di oggi. La governa la
famiglia, che dichiara se presidia la data. L'**anno** del documento resta invece quello della sua data, per tutti.

---

### La politica di azzeramento

`ANNUALE`: il numero riparte da 1 ogni anno. `NESSUNA`: la numerazione è continua, e il contatore è uno solo.

⛔ **Non c'è un azzeramento mensile**, e non basta ammetterlo nel vincolo. Tutto ciò che divide il **contatore** deve poter
dividere anche il **documento**: nessun documento porta il mese nella propria unicità, e al secondo mese il contatore
consegnerebbe un numero già usato. Il verso opposto è innocuo: `NESSUNA` fa usare al contatore meno assi, non di più.

Cambiare politica su un registro che ha già numerato è ammesso. Il contatore nuovo parte dal
[seme](/dbzero/vendite/funzioni/fn_seme_secchio_progressivo), cioè dal numero più alto con cui si potrebbe scontrare, e la
numerazione prosegue. ⚠️ Vale per il primo cambio, non per il ritorno: vedi «Che cosa oggi non copre».

---

### ⚠️ La serie predefinita è portante, non un'etichetta

È la serie di ogni documento che non ne dichiara una sua, ed entra nella chiave del contatore. Cambiarla **apre una serie
nuova**, che parte da 1 e senza un pavimento di date: è il modo legittimo di aprirne una. I contatori della serie vecchia
restano dove sono, e non si spostano.

La può avere solo un registro di una famiglia che ha dove scriverla. Su resi, commesse e distinte una serie è rifiutata:
il contatore ripartirebbe da 1 e il documento, che la serie non la registra, si scontrerebbe con un numero già dato.

---

### La forma del numero

Prefisso, suffisso, cifre, e se l'anno entra nel numero.

* ⭐ **Default e valore effettivo.** La famiglia dice com'è fatto quel **tipo** di documento, il registro com'è fatto
  **questo** sezionale. Un registro creato dal provisioning copia prefisso e cifre della famiglia. Chi ne crea uno a mano
  e lascia il prefisso vuoto ottiene numeri nudi, senza nessun errore.
* **Le cifre** sono un limite: un progressivo che non ci sta non si numera (`E_NUMERO_DOCUMENTO_CIFRE_ESAURITE`).
* **Il separatore** non è un campo a sé: se serve si scrive dentro il prefisso. Con due campi distinti, un prefisso vuoto
  lascerebbe il separatore orfano in testa.
* ⛔ **La coppia prefisso e suffisso è unica dentro l'azienda**: due sezionali uguali a vista non si distinguerebbero più.
  Due registri senza prefisso né suffisso invece convivono: non hanno un nome da tenere distinto.

La fattura ha il numero nudo: la forma del registro non la riguarda.

---

### ⭐ L'anno dentro il numero

Un registro che riparte ogni anno consegna la stessa stringa in anni diversi. Il database non se ne accorge, perché
l'anno sta in una colonna a parte: l'ambiguità arriva a chi legge una lista o cita un numero al telefono.

Per questo un registro ad azzeramento annuale, di una famiglia che porta l'anno, **nasce già** con l'anno nel numero. Non
è una domanda a chi lo crea: discende dalla politica e dalla famiglia. Un «sì» già dichiarato resta. Con la numerazione
continua l'anno non serve, e non si aggiunge da sé.

---

### ⛔ Dopo il primo numero la forma non si cambia

Il contatore prosegue, non riparte: cambiando prefisso il documento dopo avrebbe una forma nuova e un numero che continua
la serie vecchia. Da quando il registro ha consegnato un numero, prefisso, suffisso, cifre e anno nel numero sono fermi
(`E_REGISTRO_FORMA_NUMERO_IMMUTABILE`).

⭐ Una sola eccezione: **aumentare le cifre**, lasciando com'è il resto. I numeri nuovi sono più lunghi e non uguagliano
quelli già dati.

---

### ⛔ Un registro che ha numerato non si spegne

Lo fermano i documenti che lo usano, i collegamenti con i tipi documento e i contatori ancora accesi. I controlli nascono
da soli dalle chiavi esterne: una tabella nuova che punta al registro aggiunge il suo. `script.fn_check_registro_disattivabile`
li anticipa, così l'interfaccia dice perché.

«Spegni e rifai» non è quindi una strada. Per le famiglie diverse dalla fattura sarebbe un blocco senza uscita: il
documento pretende un registro acceso, il posto resta occupato da quello spento, e il provisioning non ne crea un altro.
Si riaccende quello che c'è. Spegnere serve a correggere una configurazione creata per sbaglio, non a gestire un ciclo di
vita.

⭐ È giusto così: con due registri storici della stessa famiglia e della stessa azienda nessuno saprebbe più quale ha
numerato che cosa. Per la stessa ragione un registro che ha numerato non si cancella: i suoi contatori non si cancellano.

---

### Liberare dei numeri

Un contatore non torna indietro. L'eccezione è il recupero dei numeri di fatture mai partite per lo SDI, che si chiede
sul registro e vale solo per la famiglia `FATTURA`.

---

### ⚠️ Che cosa oggi non copre

* **Il ritorno alla politica di azzeramento di prima.** Il contatore di quella politica esiste già, e il motore riparte da
  dove era rimasto, senza guardare i numeri dati nel frattempo dall'altro. Due esiti:
  * ritorno nello stesso anno: il numero è già usato, il documento viene rifiutato e si rifiuta a ogni nuovo tentativo;
  * da continua ad annuale e poi di nuovo continua, con il ritorno in un anno successivo: il numero si ripete su un
    documento di un altro anno, **senza errore**, dove il numero non porta l'anno.

  La gestione dei registri fa scegliere la politica solo alla nascita: ci si arriva con una modifica diretta (NU-1).

---

### Codici errore

* `E_REGISTRO_COPPIA_GIA_COPERTA` — spostando il registro, una sua coppia finirebbe accanto a un altro che la copre.
* `E_REGISTRO_FORMA_NUMERO_IMMUTABILE` — cambio della forma dopo il primo numero.
* `E_ATTIVO_BLOCK_CHILDREN_EXIST`, `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` — spegnimento di un registro usato.
* `E_REGISTRO_SERIE_NON_AMMESSA` — una serie predefinita su una famiglia che non la registra.

---

### Test

* `db/pgtap/vendite/test-registro-forma-numero-immutabile-v1.sql` — la forma prima e dopo il primo numero, e le cifre che
  aumentano.
* `db/pgtap/vendite/test-chiave-contatore-assi-dichiarati-v1.sql` — la serie solo dove il documento la registra, e la
  numerazione continua.
* `db/pgtap/vendite/test-anno-nel-numero-v1.sql` — l'anno nel numero, alla nascita e nella stringa.
* `db/pgtap/vendite/test-numero-prefisso-registro-v1.sql` — l'unicità di prefisso e suffisso.
* `db/pgtap/vendite/test-secchio-nuovo-seme-v1.sql` — il primo cambio di politica. Il ritorno su un contatore che esiste
  già non lo costruisce nessun test.
* `db/pgtap/script/test-fn-check-registro-disattivabile-v1.sql` — la check copre tutti i controlli montati.

---

### Note di migrazione

* 2026-08-30 — l'azienda diventa obbligatoria: un registro «di nessuno» non può più esistere.
* 2026-08-31 — arrivano qui le famiglie diverse dalla fattura, e con loro la forma del numero, che prima stava in
  `config.sistema_codici`. I contatori sono stati portati almeno al massimo già emesso: il primo ordine numerato dal
  registro aveva ripetuto un numero vecchio, e l'unicità non l'aveva visto perché le righe vecchie hanno il registro
  vuoto. Restano dei buchi nella progressione.
* 2026-09-01 — torna la politica `NESSUNA`, che ora il motore legge davvero.

---

{% include-markdown "signature-core.md" %}
