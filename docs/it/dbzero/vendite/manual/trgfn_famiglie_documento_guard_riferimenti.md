## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_famiglie_documento_guard_riferimenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la tabella su cui è montato
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — dice in quale tabella vivono i documenti della famiglia
>
> Approfondimento funzioni:
>
> * [config.fn_sorgente_tabella](/dbzero/config/funzioni/fn_sorgente_tabella) — dalla sorgente alla sua tabella
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — legge i nomi dichiarati qui per cercare i documenti di un billing account
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — la stessa ricerca, famiglia per famiglia
> * [vendite.trgfn_famiglie_documento_guard_struttura](/dbzero/vendite/funzioni/trgfn_famiglie_documento_guard_struttura) — parla prima, quando la struttura non si può cambiare affatto

---

### 🎯 Scopo Principale

Controlla che una famiglia di documento accesa nomini cose che esistono davvero, che sia la sola a numerare la sua tabella e che
la sua serie distingua il numero. Se una condizione manca, la riga non si salva.

---

### ⭐ L'errore si sposta dove si capisce

Il controllo che impedisce di spostare un billing account da un'azienda all'altra non ha un elenco di tabelle scritto dentro di
sé: lo legge dal catalogo delle famiglie e compone le ricerche con quei nomi.

È il modo giusto, perché toglie di mezzo l'elenco parallelo che resta indietro, ma sposta un rischio. Un nome sbagliato nel catalogo
non darebbe fastidio a nessuno fino al primo spostamento di un cliente, e lì uscirebbe come un errore tecnico che non nomina la sua
causa, in un'operazione che con le famiglie non c'entra niente. Questo guard lo fa scoprire a chi scrive la riga, e dice quale nome
non esiste.

---

### Che cosa deve esistere

* **La tabella** dei documenti: è quella che la sorgente della famiglia dichiara. Se la sorgente non ne ha una, il campo da correggere è
  la sorgente scelta.
* **La colonna del numero**, sempre.
* **La colonna del billing account**, solo se dichiarata. Vuota vuol dire che la famiglia non ha un cliente, come quando la
  controparte è un fornitore.
* **La colonna della serie**, solo se dichiarata.

Il rifiuto porta nel contesto il primo riferimento che manca e il campo che la maschera deve accendere.

---

### Una tabella, una famiglia accesa

Due famiglie accese non numerano la stessa tabella: la famiglia **è** il tipo di documento. Due sorgenti con la stessa tabella sono
ammesse, due famiglie no.

---

### ⛔ La serie deve anche distinguere il numero

Una colonna della serie che esiste ma non compare in un vincolo di unicità insieme al numero è il caso insidioso: il nome è
giusto e si legge. La serie entra nella chiave del contatore, quindi ne apre uno nuovo che riparte da 1. Se il documento non la
porta nel proprio vincolo di unicità, quel numero va a sbattere contro uno già emesso e il documento non si numera più. Per
questo ha un messaggio suo.

⚠️ Il confronto guarda il **testo** della definizione dell'indice, non l'elenco delle sue colonne. Sembra meno preciso ed è il solo
corretto: sulle fatture la serie entra nell'unicità dentro un'espressione, che per l'elenco delle colonne non è una colonna. La
versione «precisa» rifiuterebbe la fattura.

---

### Le famiglie spente non si controllano, ma riaccenderle sì

Una famiglia spenta può nominare una tabella o una colonna che non c'è più: è storia, non configurazione. Pretendere che resti valida
costringerebbe a cancellarla.

⛔ Riaccenderla ripassa da tutti i controlli. Senza, una famiglia ritirata male tornerebbe in circolo rotta e in silenzio.

---

### Quando scatta

Alla nascita, e quando un aggiornamento nomina una delle tre colonne o l'interruttore acceso/spento. Ritoccare una descrizione non
rivalida niente: l'errore parlerebbe di colonne che nessuno stava toccando.

---

### ⚠️ Che cosa oggi non copre

* **Due creazioni contemporanee.** La regola «una tabella, una famiglia accesa» è un controllo e non un indice: due famiglie create
  nello stesso istante sulla stessa tabella passerebbero tutte e due. Un indice non può esprimerla, perché la tabella sta sulla
  sorgente.

---

### Codici errore

* `E_FAMIGLIA_DOCUMENTO_RIFERIMENTO_INESISTENTE` — la sorgente non ha una tabella, o una colonna dichiarata non c'è.
* `E_FAMIGLIA_DOCUMENTO_TABELLA_GIA_NUMERATA` — un'altra famiglia accesa numera già la stessa tabella.
* `E_FAMIGLIA_DOCUMENTO_SERIE_NON_DISCRIMINA` — la serie esiste ma non sta in un vincolo di unicità insieme al numero.

---

### Test

* `db/pgtap/vendite/test-famiglie-documento-guard-riferimenti.sql` — i riferimenti, la famiglia spenta, quella senza cliente, il
  campo nel contesto.
* `db/pgtap/vendite/test-famiglie-documento-crud-v1.sql` — la serie che non esiste e quella che non distingue.
* `db/pgtap/vendite/test-chiave-contatore-assi-dichiarati-v1.sql` — la stessa regola della serie, guardata su tutto il catalogo.

---

### Note di migrazione

* 2026-10-20 — la tabella viene dalla sorgente, non più da due colonne della famiglia; «una famiglia accesa per tabella», che era un
  indice, entra in questo guard.
* 2026-09-14 — la colonna del billing account si verifica solo se dichiarata.
* 2026-09-01 — entra il controllo sulla serie, e la sua colonna fra quelle che fanno scattare il guard.

---

{% include-markdown "signature-core.md" %}
