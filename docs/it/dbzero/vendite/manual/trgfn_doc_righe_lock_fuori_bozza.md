## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_doc_righe_lock_fuori_bozza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) · [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) · [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) · [vendite.resi_righe](/dbzero/vendite/tabelle/resi_righe) · [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) · [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le righe dei sei documenti
> * [vendite.note](/dbzero/vendite/tabelle/note) — le note dei documenti, ferme quando si stampano
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — il gemello della testata
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — la cancellazione della testata, che si porta via le righe
> * [vendite.trgfn_dlt_block_ordrig_ddtrig](/dbzero/vendite/funzioni/trgfn_dlt_block_ordrig_ddtrig) — i legami a valle, che parlano dopo
> * [vendite.trgfn_ddt_riga_legame_guard](/dbzero/vendite/funzioni/trgfn_ddt_riga_legame_guard) — la cancellazione dei legami della bolla
> * [vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette) — la porta del ritiro dei legami
> * [script.fn_doc_lock_regola](/dbzero/script/funzioni/fn_doc_lock_regola) · [script.fn_doc_lock_colonna_bloccata](/dbzero/script/funzioni/fn_doc_lock_colonna_bloccata) · [script.fn_doc_lock_condizione_vale](/dbzero/script/funzioni/fn_doc_lock_condizione_vale) — la grammatica degli argomenti, la decisione e la condizione
> * [script.fn_doc_lock_montaggi](/dbzero/script/funzioni/fn_doc_lock_montaggi) · [script.fn_doc_riga_modificabile](/dbzero/script/funzioni/fn_doc_riga_modificabile) — lo stesso montaggio letto da chi accende i pulsanti
> * [script.fn_get_stato_testata_documento](/dbzero/script/funzioni/fn_get_stato_testata_documento) · [script.fn_get_testata_id_di_riga](/dbzero/script/funzioni/fn_get_testata_id_di_riga) — lo stato del documento, e la testata di una riga
>
> Guide:
>
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — che cosa si può cambiare, e quando
> * [Le righe del documento](/guide/righe-del-documento) — la stessa regola vista dall'operatore

---

### 🎯 Scopo Principale

Le righe di un documento, e ciò che le accompagna, si aggiungono, si modificano e si tolgono solo finché il documento è in bozza.

Fuori dalla bozza il contenuto di un documento non è più una proposta ma un fatto: una merce spedita, una riga già avviata alla
fatturazione, un prezzo in vigore. Le correzioni passano da un documento di rettifica, come il reso o la nota di credito, non da una
riga che cambia.

È un blocco comune: una sola funzione, montata su ogni tabella con gli argomenti che dicono a quale documento appartiene e che cosa resta
aperto.

---

### Che cosa ferma

| Che cosa | Particolarità |
| --- | --- |
| le **righe** di preventivo, ordine, bolla, reso e contratto, e le **eccezioni** dell'offerta | — |
| ciò che sta **sotto una riga**: i componenti dei kit, i prelievi della bolla, i rientri del reso | dalla riga si risale alla testata |
| i **legami della riga di bolla** con l'ordine e con il reso | si guarda la bolla. Qui si fermano la scrittura e la modifica; la cancellazione la governa il guard del legame |
| i **dati collegati** al documento: gli indirizzi, e la scheda di fornitura di contratto e offerta | rifiutano con una frase che parla di indirizzi e fornitura |
| le **note** dei documenti | solo quelle **da stampare** |

Le note della fattura non sono qui: le ferma il congelamento della fattura. L'elenco dei montaggi, tabella per tabella, sta nelle
schede delle tabelle.

---

### ⭐ Le colonne che il dominio cambia dopo

Due tabelle dichiarano nel montaggio una colonna che si cambia ancora fuori dalla bozza, e in quali stati:

* sulla riga d'**ordine** la data di consegna confermata, negli stati `CONFERMATO` e `PARZIALMENTE_EVASO`: si decide alla conferma e può
  cambiare dopo;
* sul **prelievo** della bolla l'ubicazione d'arrivo, negli stati `EMESSO` e `SPEDITO`: si compila quando la merce arriva.

Una modifica passa se ogni colonna che cambia è fra quelle ammesse, o è una colonna tecnica di tracciamento. È un elenco di colonne
**ammesse**, non vietate: una colonna nuova nasce chiusa. Aggiungere e togliere non hanno eccezioni.

Gli stati si dicono per nome perché nessuna bandiera del vocabolario vuol dire «da evadere».

Sul **preventivo** non c'è nessuna eccezione: un prezzo in attesa di approvazione, o rifiutato, su una riga attiva ferma l'uscita dalla
bozza, quindi le approvazioni si scrivono prima.

⚠️ Sull'**offerta** anche lo stato di approvazione di un prezzo resta com'è dopo l'emissione, ed è voluto. Una nuova richiesta di
approvazione passa da una revisione, che nasce in bozza.

---

### Le note: ferme solo quando si stampano

Il montaggio può portare una condizione: la regola vale solo per le scritture in cui una colonna booleana è vera **prima o dopo**. Le
note dei documenti la usano con «in stampa». Fuori bozza una nota da stampare non si aggiunge, non si modifica e non si toglie, e una
nota interna non diventa da stampare; una nota interna resta libera.

---

### Gli argomenti del montaggio

| Posizione | Che cosa dice |
| --- | --- |
| 0 | il documento, col codice della sua sorgente: `PREVENTIVO`, `ORDINE_VENDITA`, `DDT_VENDITA`, `RESO_VENDITA`, `CONTRATTO`, `OFFERTA_COMMERCIALE` |
| 1 | la colonna che porta al padre |
| 2, facoltativo | lo stato di bozza. ⚠️ **Non si legge**: la bozza è lo stato iniziale del vocabolario del documento |
| 3, facoltativo | il livello del padre: `TESTATA`, che è il valore di partenza, o `RIGA` |
| 4 e 5, facoltativi e solo insieme | le colonne che si cambiano fuori bozza, e gli stati in cui si cambiano |
| 6, facoltativo | il codice d'errore del rifiuto |
| 7, facoltativo | la colonna della condizione |

Un montaggio sbagliato non tace: un documento sconosciuto, una colonna che la riga non ha, le colonne ammesse senza gli stati sono un
errore alla prima scrittura. Una colonna ammessa scritta male, per esempio, non scatterebbe mai e nessuno se ne accorgerebbe.

---

### ⭐ Il pulsante e il rifiuto leggono lo stesso montaggio

Il trigger non interpreta gli argomenti da sé e non decide da sé: la grammatica sta in `script.fn_doc_lock_regola`, la decisione in
`script.fn_doc_lock_colonna_bloccata`. Le stesse due funzioni le usa chi accende i pulsanti, leggendo il montaggio dal catalogo. Il
pulsante spento e il rifiuto del database non possono dare due risposte.

---

### ⚠️ Perché parla prima degli altri guard

Sta nella fascia di ciò che non si tocca in questo stato, prima dei guard sui legami. Altrimenti l'operatore leggerebbe «questa riga
è collegata a un ordine» prima di «il documento è emesso»: toglierebbe il legame per sbattere un attimo dopo contro il muro
vero. Prima l'immutabilità, poi la validità del valore nuovo. Le fasce stanno nelle
[linee guida dei trigger](/linee-guida-trigger).

---

### ⛔ Lo stato si legge senza la visibilità per azienda

Testate e righe sono divise per azienda. Un guard che leggesse la testata con gli occhi di chi scrive non distinguerebbe «non c'è» da
«non la vedo», e lascerebbe passare proprio chi è fuori perimetro. Per questo lo stato e la testata arrivano da lettori che rispondono
sempre.

**Se il padre non c'è, il guard passa.** In una cancellazione è la cascata partita dalla testata, che la sua regola l'ha già applicata; in
una scrittura parlerà la chiave esterna. Le righe orfane non esistono, quindi «assente» non può voler dire altro.

Se una modifica sposta la riga su un altro documento si guardano **tutti e due**: togliere una riga a un documento emesso è comunque una
modifica del documento emesso.

---

### Che cosa passa anche fuori bozza

* **Ciò che fa parte della nascita.** Quello che un altro trigger scrive su un documento nato nella stessa transazione passa anche se il
  documento nasce già fuori bozza. Una scrittura diretta resta rifiutata, anche nella transazione che ha creato il documento.
* **Il ritiro dei legami confermato.** Quando si annulla un ordine, dopo la conferma le sue righe si staccano dal preventivo. Che cosa il
  ritiro può toccare lo decide la sua porta
  ([vendite.fn_doc_porta_ritiro_ammette](/dbzero/vendite/funzioni/fn_doc_porta_ritiro_ammette)), che si chiede solo quando la
  scrittura starebbe per essere rifiutata.

---

### Il rimedio non è insistere

Si agisce sul documento intero, col verbo che il suo stato ammette, o con un documento di rettifica. Nel contesto del rifiuto non c'è un
campo da accendere: è la situazione a non consentire l'operazione.

---

### Codici errore

* `E_RIGA_DOC_NON_BOZZA` — il documento non è più in bozza. La frase è una per le tre operazioni, e dice quale: aggiungere, modificare,
  togliere.
* `E_DOC_DATI_COLLEGATI_NON_BOZZA` — lo stesso, su indirizzi e fornitura.
* `E_NOTA_DOC_NON_BOZZA` — lo stesso, sulle note da stampare.
* `E_DOC_RIGHE_LOCK_MONTAGGIO` — il montaggio è sbagliato.

---

### Test

* `db/pgtap/vendite/test-trgfn-doc-righe-lock-fuori-bozza-v1.sql` — la regola sulle righe, la riga spenta, la precedenza sui legami, la cascata.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — le tabelle sotto una riga.
* `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` — le colonne che restano aperte.
* `db/pgtap/vendite/test-testata-dopo-emissione-rdb-v1.sql` — indirizzi, fornitura e la nascita.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — le note e la condizione.
* `db/pgtap/script/test-doc-lock-montaggio-v1.sql` — la grammatica e il lettore del montaggio.

Nei test un documento nasce in bozza, prende le righe e poi cambia stato con
[dbops.fn_pgtap_porta_a_stato](/dbzero/dbops/funzioni/fn_pgtap_porta_a_stato): uno che nasce fuori bozza non può ricevere righe.

---

### Note di migrazione

* 2026-09-22 — nasce come blocco comune. Prima la regola stava nel programma, nei pulsanti e nella guida, ma non nel database: la riga
  di una bolla emessa, già avviata alla fatturazione, si poteva spegnere, perché il legame con la commessa non è una chiave esterna.
  Ritira la copia dei contratti, che lasciava aperti i contratti cessati e annullati, e quella di ordini e bolle.
* 2026-10-05 — entrano le tabelle sotto una riga; ritirata la copia dei rientri del reso.
* 2026-10-08 — entrano le colonne che restano aperte; ritirata la copia dei prelievi della bolla.
* 2026-10-10 — la grammatica e la decisione passano nelle funzioni condivise con i pulsanti.
* 2026-10-11 — entrano indirizzi e fornitura, il codice d'errore nel montaggio, la nascita e la porta del ritiro.
* 2026-12-08 — entrano le note, con la condizione.

---

{% include-markdown "signature-core.md" %}
