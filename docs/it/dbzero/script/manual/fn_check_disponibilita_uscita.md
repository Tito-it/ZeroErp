## 📘 Documentazione Concettuale – Funzione `script.fn_check_disponibilita_uscita`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il fisico
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — i blocchi
>
> Approfondimento viste:
>
> * [magazzino.vw_giacenza](/dbzero/magazzino/views/vw_giacenza) — il fisico dell'articolo
> * [magazzino.vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) — la formula dei blocchi, in colonne
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — chi la chiama per rifiutare
> * [magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco) — il blocco che conta qui
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5 le azioni per riga, la madre chiama la check

---

### 🎯 Scopo Principale

**Quanto può uscire.** Dati magazzino, articolo, una quantità positiva e — se ci sono — lotto,
seriale e la provenienza di chi chiede, risponde un elenco **ordinato** di motivi per cui l'uscita
non è ammessa: vuoto se è ammessa.

Non scrive e non solleva, salvo la guardia sui parametri: è una funzione *pura*, come tutte le
`fn_check_*`.

⭐ **La chiamano in due, e il numero è uno.** La primitiva
[fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) la chiama dentro il lock per
rifiutare col primo motivo; l'interfaccia la chiama come operatore per spegnere un pulsante e dire
perché. Non possono divergere, perché la regola è scritta in un posto solo.

---

### I due motivi, nell'ordine

| # | Codice | `reason` | Quando |
| --- | --- | --- | --- |
| 1 | `E_MAG_GIACENZA_INSUFFICIENTE` | `GIACENZA_INSUFFICIENTE` | il **fisico** alla grana più fine dichiarata è minore della richiesta: se c'è un seriale, la sua posizione in questo magazzino; se c'è un lotto, la somma di quel lotto; altrimenti la giacenza dell'articolo. Un'uscita di 5 pezzi dal lotto L non passa perché l'articolo ne ha 20 se il lotto L ne ha 3. L'ubicazione non entra: la funzione non la riceve |
| 2 | `E_MAG_MERCE_BLOCCATA` | `MERCE_BLOCCATA_PER_ALTRI` | i **blocchi** stanno alla grana dell'articolo: giacenza dell'articolo + somma (firmata, quindi negativa) dei blocchi aperti in uscita **altrui** è minore della richiesta |

Nella frase per l'operatore entrano i codici di articolo e magazzino e i numeri senza zeri inutili
(«disponibili 11, richiesti 12»); le chiavi i18n del tooltip sono
`magazzino.disponibilita.blocco.giacenza_insufficiente` e `…merce_bloccata`.

⚠️ **Un blocco è un'uscita attesa.** Un atteso in *entrata* (merce in arrivo) non entra nel conto:
farebbe uscire merce promessa da un arrivo non ancora avvenuto.

---

### «Altrui» si decide sulla provenienza, non sul soggetto

Un'attesa è **propria** di chi chiede, e non lo blocca, quando ha lo stesso tipo e lo stesso
documento e ogni livello che l'attesa valorizza (riga, dettaglio) coincide con quello di chi
chiede: il confronto è per **prefisso**, così un'attesa del documento intero è propria di ogni sua
riga, e un'attesa di una riga non lo è di un'altra.

Ne seguono due fatti:

* un **blocco manuale** non ha provenienza, quindi è **sempre altrui**, per qualunque uscita;
* chi chiede **senza provenienza** vede tutti i blocchi come altrui.

Il soggetto del blocco non entra nel confronto, e lotto, seriale e ubicazione del blocco nemmeno: i
blocchi si sommano per magazzino e articolo.

---

### Chi è esonerato lo dice il chiamante

La funzione **non legge la causale** — così l'interfaccia può chiederle la disponibilità senza
averne una in mano. È la primitiva a passarle `p_ignora_blocchi` uguale a `causali.is_rettifica`:
una rettifica registra un **fatto** sulla merce, un blocco è una **promessa**, e il fatto vince (il
fisico resta). Con `consente_stock_negativo` la primitiva non la chiama affatto.

---

### Il perimetro

È `SECURITY INVOKER`: chiamata dall'operatore legge il magazzino *se lo vede* (altrimenti zero — e
un magazzino che non vede è un magazzino su cui non scriverà); chiamata dalla primitiva legge tutto
il magazzino, che è di un emittente solo.

---

### ⚠️ Che cosa oggi non copre

* **L'ubicazione.** Il fisico si misura sull'articolo, sul lotto o sul seriale, mai
  sull'ubicazione: in un magazzino con le ubicazioni un'uscita da uno scaffale vuoto passa se la
  merce c'è altrove, e la giacenza per ubicazione va sotto zero. La correzione prevista: la
  funzione riceve l'ubicazione e la primitiva gliela passa.
* **Il beneficiario del blocco.** Il soggetto del blocco non entra nel confronto: il blocco «per
  Rossi» ferma anche la bolla per Rossi. È deciso che il blocco non fermi l'uscita verso il suo
  soggetto, e che quell'uscita lo consumi.
* **La grana del blocco.** I blocchi si sommano per articolo anche quando nominano un lotto, un
  seriale o un'ubicazione: un blocco sul seriale S non impedisce che S esca. È deciso che il blocco
  valga solo per articolo: il verbo di apertura rifiuterà lotto, seriale e ubicazione.
* **Lo storno di un'entrata.** La primitiva passa l'esonero dai blocchi solo per le rettifiche: lo
  storno di un'entrata conta i blocchi di altri, e un blocco può impedire di annullare un fatto. La
  correzione prevista: nel ramo dello storno la primitiva chiede di ignorare i blocchi.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — tecnico: magazzino, articolo o quantità mancanti o non validi; un
  identificativo a zero o meno; la provenienza senza il tipo, o con il tipo e un numero di chiavi
  del documento diverso da uno; il dettaglio senza la sua riga;
* `E_MAG_GIACENZA_INSUFFICIENTE`, `E_MAG_MERCE_BLOCCATA` — non sollevati: sono i motivi
  dell'elenco.

---

### Test

* `db/pgtap/magazzino/test-fn-scrivi-movimento-disponibilita-v1.sql` — i due motivi dalla primitiva,
  compreso il test che la chiama da sola e confronta i suoi valori con la frase della madre;
* `db/pgtap/magazzino/test-sorgente-registro-v1.sql` — le attese proprie e altrui per documento,
  riga e dettaglio.

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§4.3), insieme alla primitiva.
* 2026-11-08 — la provenienza di chi chiede prende i livelli del modello (tipo, documento, riga,
  dettaglio) e il confronto per prefisso (`brief-db-sorgente-documento-e-riga`).
* 2026-12-06 — la pagina passa alla cornice delle pagine `manual/`.

---

{% include-markdown "signature-core.md" %}
