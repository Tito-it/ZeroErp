## 📘 Documentazione Concettuale – Funzione `script.fn_check_disponibilita_uscita`

> **Ultimo aggiornamento**: 20 dicembre 2026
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
> * [script.fn_check_ddt_merce](/dbzero/script/funzioni/fn_check_ddt_merce) — la check della bolla
> * [script.fn_check_documento_interno_registrabile](/dbzero/script/funzioni/fn_check_documento_interno_registrabile) — la check del documento interno
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — la check dell'annullo di un reso
>
> Guide:
>
> * [Linee guida SQL](/linee-guida-sql) — §12.5 le azioni per riga, la madre chiama la check

---

### 🎯 Scopo Principale

**Quanto può uscire.** Dati magazzino, articolo, una quantità positiva e — se ci sono — lotto,
seriale, ubicazione, la provenienza di chi chiede e il beneficiario dell'uscita, risponde un elenco **ordinato** di motivi per cui l'uscita
non è ammessa: vuoto se è ammessa.

Non scrive e non solleva, salvo la guardia sui parametri: è una funzione *pura*, come tutte le
`fn_check_*`.

⭐ **Il numero è uno, chiunque lo chieda.** La primitiva
[fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) la chiama dentro i lucchetti per
rifiutare col primo motivo. Le check dei documenti che muovono merce la chiamano per spegnere il
pulsante e dire perché: la bolla prima di «Emetti», il documento interno prima della registrazione,
il reso prima dell'annullo (lì sul solo fisico, perché lo storno ignora i blocchi). Non possono
divergere, perché la regola è scritta in un posto solo.

---

### I due motivi, nell'ordine

| # | Codice | `reason` | Quando |
| --- | --- | --- | --- |
| 1 | `E_MAG_GIACENZA_INSUFFICIENTE` | `GIACENZA_INSUFFICIENTE` | il **fisico** nella posizione dichiarata è minore della richiesta. La posizione è fatta di tutte le dimensioni passate **insieme** (seriale, lotto, ubicazione); senza nessuna è la giacenza dell'articolo. Un'uscita di 5 pezzi dal lotto L non passa perché l'articolo ne ha 20 se il lotto L ne ha 3, né perché il lotto L ne ha 20 su un altro scaffale |
| 2 | `E_MAG_MERCE_BLOCCATA` | `MERCE_BLOCCATA_PER_ALTRI` | i **blocchi** stanno alla grana dell'articolo: giacenza dell'articolo + somma (firmata, quindi negativa) dei blocchi aperti in uscita **altrui** è minore della richiesta |

Nella frase per l'operatore entrano i codici di articolo e magazzino e i numeri senza zeri inutili
(«disponibili 11, richiesti 12»), e se manca in una posizione la frase dice quale; `dettaglio.grana`
nomina la dimensione più fine (`ASSET`, `LOTTO`, `UBICAZIONE`, `ARTICOLO`). Le chiavi i18n del tooltip sono
`magazzino.disponibilita.blocco.giacenza_insufficiente` e `…merce_bloccata`.

⚠️ **Un blocco è un'uscita attesa.** Un atteso in *entrata* (merce in arrivo) non entra nel conto:
farebbe uscire merce promessa da un arrivo non ancora avvenuto.

---

### «Altrui» si decide sulla provenienza o sul beneficiario

Un'attesa **con documento** è **propria** di chi chiede, e non lo blocca, quando ha lo stesso tipo e lo stesso
documento e ogni livello che l'attesa valorizza (riga, dettaglio) coincide con quello di chi
chiede: il confronto è per **prefisso**, così un'attesa del documento intero è propria di ogni sua
riga, e un'attesa di una riga non lo è di un'altra.

Se l'attesa nomina una riga e chi chiede non la dice, l'attesa resta altrui.

Un **blocco manuale** non ha provenienza, e decide il suo soggetto: è proprio quando è intestato al
**beneficiario** dell'uscita, lo stesso soggetto nello stesso ruolo. Un blocco con la sola nota non è
di nessuno, e conta per tutti. Chi chiede **senza** provenienza né beneficiario vede tutti i blocchi
come altrui.

I blocchi si sommano per magazzino e articolo: chi chiede per più posizioni dello stesso articolo li
chiede una volta, sul totale. È ciò che fa la check della bolla, che guarda prima ogni posizione sul
solo fisico e poi ogni articolo intero con i blocchi.

---

### Chi è esonerato lo dice il chiamante

La funzione **non legge la causale** — così l'interfaccia può chiederle la disponibilità senza
averne una in mano. È la primitiva a passarle `p_ignora_blocchi` per una rettifica
(`causali.is_rettifica`) e per uno **storno**: registrano un **fatto** sulla merce, un blocco è una
**promessa**, e il fatto vince (il fisico resta). Con `consente_stock_negativo` la primitiva non la chiama affatto.

---

### Il perimetro

È `SECURITY INVOKER`: chiamata dall'operatore legge il magazzino *se lo vede* (altrimenti zero — e
un magazzino che non vede è un magazzino su cui non scriverà); chiamata dalla primitiva legge tutto
il magazzino, che è di un emittente solo.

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
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il blocco del beneficiario, di un altro, dello
  stesso soggetto in un altro ruolo, con la sola nota; due lotti contro un blocco;
* `db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` — lo scaffale vuoto, lotto e scaffale
  insieme, l'attesa di una riga chiesta con e senza la riga;
* `db/pgtap/magazzino/test-sorgente-registro-v1.sql` — le attese proprie e altrui per documento,
  riga e dettaglio.

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§4.3), insieme alla primitiva.
* 2026-11-08 — la provenienza di chi chiede prende i livelli del modello (tipo, documento, riga,
  dettaglio) e il confronto per prefisso (`brief-db-sorgente-documento-e-riga`).
* 2026-12-06 — la pagina passa alla cornice delle pagine `manual/`.
* 2026-12-10 — `brief-db-revisione-magazzino`: entrano l'ubicazione e il beneficiario; il fisico si conta su
  tutte le dimensioni insieme.

---

{% include-markdown "signature-core.md" %}
