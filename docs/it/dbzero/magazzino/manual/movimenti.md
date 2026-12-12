## 📘 Documentazione Concettuale – Tabella `magazzino.movimenti`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — il verso
> * [magazzino.lotti](/dbzero/magazzino/tabelle/lotti) — la partita, una dimensione della tranche
> * [magazzino.assets](/dbzero/magazzino/tabelle/assets) — il pezzo serializzato, l'altra dimensione
> * [magazzino.valore_giacenza](/dbzero/magazzino/tabelle/valore_giacenza) — la copia del valore
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento
>
> Approfondimento viste:
>
> * [magazzino.vw_giacenza](/dbzero/magazzino/views/vw_giacenza) — la giacenza, somma del registro
> * [magazzino.vw_giacenza_ubicazione](/dbzero/magazzino/views/vw_giacenza_ubicazione) — la giacenza per posizione
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — l'unica porta di scrittura
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — lo storno dei movimenti di un documento
> * [script.fn_check_registro_chiuso](/dbzero/script/funzioni/fn_check_registro_chiuso) — fino a quale giorno un articolo non accetta più movimenti
> * [magazzino.trgfn_movimenti_guard_verso](/dbzero/magazzino/funzioni/trgfn_movimenti_guard_verso) — il guard del verso
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della sorgente
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello tipo, documento, riga

---

### 🎯 Scopo Principale

**Il registro dei movimenti**: una riga per ogni entrata o uscita di un articolo da un
magazzino. È l'unica scrittura che conta — la giacenza è la somma di queste righe, il valore
è la somma dei loro valori — e non esiste un posto dove «correggere la giacenza» senza
passare da qui.

Quattro regole governano la tabella, e chi la legge deve saperle prima di scrivere.

---

### Le quattro regole

**1. La sorgente è obbligatoria e a catalogo.** Ogni movimento dice *da quale documento*
nasce: `sorgente_tipo_id` è il tipo del documento in [config.sorgenti](/dbzero/config/tabelle/sorgenti)
(bolla, reso, inventario, rettifica, trasferimento, evento di un asset…); la chiave del
documento sta in **una sola** fra `sorgente_id` e `sorgente_uid`, quella che il catalogo
dichiara per quel tipo; `sorgente_riga` dice la riga del documento e `sorgente_dettaglio` il
dettaglio di quella riga (il prelievo di una bolla, il rientro di un reso). Il guard unico
[script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) pretende la
provenienza fino al livello più fine che il tipo ha: il dettaglio per una bolla o un reso, la
riga per un inventario, una rettifica o un trasferimento, il documento per l'evento di un
asset. Verifica poi che il documento esista e che riga e dettaglio gli appartengano: una
sorgente inesistente è rifiutata, non registrata. E, come una FK senza cancellazione a
cascata, un documento, una riga o un dettaglio che il registro cita non si cancellano.

⭐ Non esiste un movimento senza operazione a monte: **la correzione a mano è una
rettifica**, con la sua riga.

**2. Il verso sta nella quantità.** `qta` è firmata: positiva in entrata, negativa in uscita,
mai zero. Il segno deve coincidere con `causali.segno`; se non coincide, il guard
[trgfn_movimenti_guard_verso](/dbzero/magazzino/funzioni/trgfn_movimenti_guard_verso) rifiuta
la riga. È la ragione per cui `vw_giacenza` può sommare senza guardare le causali: la
quantità arriva già nel verso giusto, e applicare il segno una seconda volta lo
raddoppierebbe.

**3. La quantità è in unità base dell'articolo.** Il movimento non porta un'unità di misura:
come l'operatore ha digitato la quantità (10 scatole da 12) sta sulla riga di documento, che
il movimento raggiunge attraverso la sorgente. La conversione la fa l'operazione prima di
scrivere qui.

**4. L'identità è l'operazione-per-tranche.** L'indice unico `uq_mag_movimenti_identita` è
sulla provenienza intera *(tipo, documento, riga, dettaglio)* e la causale, più la tranche *(asset, lotto,
ubicazione)*, e due valori vuoti contano come uguali: due righe uguali senza lotto, seriale e
ubicazione **collidono** (è la stessa operazione scritta due volte), mentre le due righe
OUT/IN di un trasferimento no (causali diverse) e N tranche dello stesso ricevimento no
(lotti diversi). ⭐ La causale è il *verbo* dell'operazione: non serve una colonna che lo
ripeta.

L'identità **non contiene il magazzino**: la stessa provenienza con la stessa causale e la stessa
tranche è lo stesso movimento, in qualunque magazzino. E **non ha una versione**: lo storno ha una
causale sua e non libera l'identità dell'originale, quindi un documento stornato non si
ri-registra — le stesse righe ritrovano il movimento originale e la primitiva risponde
`E_MAG_MOVIMENTO_GIA_REGISTRATO`. Oggi nessun percorso lo chiede: un documento annullato non torna
indietro.

---

### Lotto, seriale, posizione

`lotto_id` e `asset_id` sono chiavi verso [magazzino.lotti](/dbzero/magazzino/tabelle/lotti)
e [magazzino.assets](/dbzero/magazzino/tabelle/assets). Con un asset la quantità vale **uno**,
in entrata o in uscita: un pezzo serializzato si muove uno alla volta. Se l'articolo li
pretende (`catalogo.articoli.requires_lotto`, `requires_serial`) è la primitiva di scrittura
a rifiutare un movimento senza.

`ubicazione_id` è **una sola** posizione per riga: uno spostamento dentro lo stesso magazzino
sono due righe, un'uscita dall'una e un'entrata nell'altra.

Lotto e seriale devono essere dell'**azienda del magazzino**: lo controllano due guard di
riferimento montati sulla tabella, oltre alla primitiva. Articolo, magazzino, causale, lotto,
seriale, ubicazione e tipo di sorgente devono essere **attivi**: il controllo è differito alla fine
della transazione.

---

### Un ledger non si spegne: si storna

La tabella non ha `attivo`. Un movimento sbagliato si annulla con un movimento contrario, che
lo nomina in `storno_di_movimento_id` e porta una causale di verso opposto (`STORNO_POS` per
annullare un'uscita, `STORNO_NEG` per un'entrata). Il legame è unico: un movimento si storna
una volta sola. Lo storno è lo specchio esatto dell'originale — stesso articolo, magazzino,
sorgente e posizione, quantità opposta, costo e valore dell'originale — e lo scrive
[fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente), che
storna i movimenti di un documento passando dalla primitiva. Oggi lo chiamano l'annullo di una
bolla e l'annullo di un reso, e tutti e due stornano tutto ciò che il documento ha a registro.

Lo storno vale per bolle e resi. Un documento interno registrato (inventario, rettifica,
trasferimento) non si storna: si corregge con un documento nuovo.

---

### La data, e i giorni chiusi

`data_mov` è il momento **del fatto**, non della scrittura. Un documento porta la sua data: la bolla,
il reso, la rettifica e il trasferimento scrivono all'inizio del loro giorno, l'inventario
all'ultimo istante del suo, perché il conteggio vale alla chiusura. Lo storno e l'arrivo di una
bolla di trasferimento portano il momento in cui avvengono.

Un movimento può avere una data passata, ma non un giorno già **contato**: dopo un inventario
registrato, gli articoli contati non accettano più, in quel magazzino, movimenti con quella data o
una precedente (`E_MAG_REGISTRO_CHIUSO`, dalla primitiva).

---

### Il costo e il valore

`costo_unitario` dice **a quanto** il movimento è stato scritto, per unità; `valore` dice **quanto ha
spostato**, con il segno, del valore della giacenza.

`costo_unitario` ha più significati, e vanno tenuti distinti: in **entrata** da documento è
un dato in ingresso (il prezzo della riga d'acquisto, il costo di produzione), oppure, se il
documento non lo dice, la media corrente; in **uscita** è un dato calcolato — la media ponderata
corrente dell'articolo in quel magazzino; nella riga IN di un trasferimento è **ereditato** dalla
riga OUT gemella. Il carico da **reso** porta il costo dell'uscita della bolla da cui la merce
torna (la media, se quell'uscita non ha costo): un andata e ritorno non sposta la media. Uno
**storno** porta il costo dell'originale.

⚠️ **Il valore non è sempre quantità per costo.** L'uscita che svuota la giacenza porta via tutto il
valore rimasto, anche i decimali che l'arrotondamento della media lascerebbe indietro; l'entrata che
risale da sotto zero vale le sole unità che restano in casa; lo storno di un carico porta via al
massimo il valore che c'è. Chi vuole sapere quanto vale un movimento legge `valore`, e non moltiplica.
I casi stanno nella pagina della [primitiva](/dbzero/magazzino/funzioni/fn_scrivi_movimento).

[magazzino.valore_giacenza](/dbzero/magazzino/tabelle/valore_giacenza) è la somma della colonna
`valore`, e si ricostruisce da qui.

---

### Chi può vedere e scrivere

La tabella è nel perimetro RLS del dominio: un operatore vede i movimenti dei magazzini del
**proprio emittente** (policy `rls_movimenti_ef_whitelist`, che risale dal magazzino). Il
meccanismo è quello comune a tutto il progetto: vedi
[Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls).

⭐ **La porta è una sola.** L'applicazione ha **solo lettura** sul registro: scrive soltanto
[fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento), che gira con i
permessi del proprietario ed è l'unica strada — con i controlli nell'ordine del contratto, i
lucchetti su ogni scrittura, il costo e il valore decisi da lei, la copia del valore aggiornata.
Il perimetro che quella funzione scavalca lo rimette il guard di scope montato qui
(`trg_movimenti_a10_guard_emittente_scope_ins_upd`, modo `magazzino`), che si ferma anche
senza identità in sessione.

---

### Codici errore

* `E_MAG_MOVIMENTO_VERSO_INCOERENTE` — la quantità non ha il segno della causale (dal guard
  del verso; la primitiva lo solleva prima, con la frase per l'operatore).

---

### Test

* `db/pgtap/magazzino/test-movimenti-vincoli-v2.sql` — i vincoli del registro (CHECK, unicità,
  guard della sorgente e del verso), provati con scritture dirette dal proprietario;
* `db/pgtap/magazzino/test-fn-scrivi-movimento-*.sql` — il comportamento della primitiva;
* `db/pgtap/magazzino/test-porta-ledger-v1.sql` — la porta: l'app legge e non scrive, e le
  tre sedi della postura (la migrazione di chiusura, il loop di `ci_apply`, il provisioning)
  restano allineate.

---

### Note di migrazione

* 2026-08-21 — primo pgTAP della tabella; corretto il CHECK che rendeva inseribili solo i
  trasferimenti.
* 2026-09-15 — la forma attuale (`brief-db-magazzino-lotto-1-terreno-vuoto`, §4.4; analisi
  M-1 → M-8, D-1 → D-9): escono il riferimento libero `doc_schema`/`doc_table`/`doc_id` (che
  nessun vincolo controllava e poteva nominare una tabella inesistente), `lotto` e `seriale`
  testo libero, le coppie `magazzino_id_dest` e `ubicazione_id_from/_to`, `attivo`, `uom_id`;
  entrano sorgente a catalogo, `lotto_id`, `asset_id`, `ubicazione_id`,
  `storno_di_movimento_id`, l'identità, e il guard del verso.
* 2026-09-18 — la porta (Lotto 2): l'app perde la scrittura, il guard di scope entra sul
  registro, nasce la primitiva. `test-movimenti-vincoli-v2` passa al runner owner.
* 2026-11-08 — la sorgente diventa il documento: il tipo è quello del documento (`INVENTARIO`,
  `RETTIFICA`, `TRASFERIMENTO`, `DDT_VENDITA`, `RESO_VENDITA`, `EVENTO_ASSET`) e non più quello
  della riga o del prelievo (`INVENTARIO_RIGA`, `DDT_VENDITA_PRELIEVO`…, ritirati da
  `config.sorgenti`); la chiave del documento passa in `sorgente_id`, la riga in
  `sorgente_riga`, il dettaglio in `sorgente_dettaglio`. Il guard tipizzato
  lascia il posto al guard unico, e lo storno lavora per documento.
* 2026-12-10 — `brief-db-revisione-magazzino`: nasce `valore`, il contributo scritto di ogni movimento;
  un inventario registrato chiude il suo giorno per gli articoli contati.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
