## 📘 Documentazione Concettuale – Vista `vendite.vw_lotti_segnalazioni_summary`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) · [vendite.fatturazione_lotti_log](/dbzero/vendite/tabelle/fatturazione_lotti_log) — i due registri delle segnalazioni
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — le fatture del lotto e il loro stato d'esecuzione
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — gli esiti dei documenti
>
> Approfondimento viste:
>
> * [dbops.vw_lotti_fermi_da_guardare](/dbzero/dbops/views/vw_lotti_fermi_da_guardare) — il presidio: i lotti pre-fiscali fermi da troppo
> * [vendite.vw_lotti_congelati_con_gruppi_in_errore](/dbzero/vendite/views/vw_lotti_congelati_con_gruppi_in_errore) — la contraddizione opposta: congelato e in errore
> * [vendite.vw_lotti_fase](/dbzero/vendite/views/vw_lotti_fase) — in che fase è il lotto: l'asse fiscale
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_lotto_segnalazioni_summary](/dbzero/vendite/funzioni/fn_get_lotto_segnalazioni_summary) — il lettore per un lotto, quello che il backend chiama
> * [vendite.trgfn_fatturazione_lotti_guard_stato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_stato) — un lotto fermo non diventa definitivo
> * [vendite.trgfn_fatturazione_lotti_guard_completato](/dbzero/vendite/funzioni/trgfn_fatturazione_lotti_guard_completato) — un lotto fermo non si dichiara completato

---

### 🎯 Scopo Principale

Riassume le segnalazioni di ogni lotto di fatturazione e dice se il lotto è **fermo**, perché, e da quando. Una riga per
lotto, anche per quelli senza segnalazioni.

---

### ⭐ Una sede sola per la regola

Il banner, il runner, il digest e i guard del lotto fanno tutti la stessa domanda: questo lotto è fermo? Se la risposta
avesse due sedi, divergerebbero al primo motivo nuovo. Il sintomo non sarebbe un errore: sarebbe il banner che dice
«fermo» e il digest che dice «tutto a posto».

Gli altri sono **lettori** di questa vista, non copie. ⛔ Un motivo nuovo si aggiunge qui, e lo vedono tutti insieme.

---

### Quando un lotto è fermo

| Motivo | Quando |
| --- | --- |
| `CRITICHE` | c'è almeno una critica viva, su una fattura del lotto o nel giornale del lotto |
| `FATTURE_IN_ERRORE` | almeno una fattura del lotto ha lo stato d'esecuzione in `ERRORE` |
| `ESITI_IN_ERRORE` | almeno un documento ha come ultimo esito un `ERRORE` |

Se più d'uno è vero, `fermo_motivo` nomina il primo in quest'ordine. È vuoto se il lotto non è fermo. I valori sono solo
questi tre.

⚠️ È il verdetto su **ogni** lotto, qualunque sia il suo stato fiscale. La spartizione fra pre-fiscali e congelati la
fanno i due presidi, non questa vista: una sede risponde a una domanda.

---

### ⭐ Da quando: il fatto più recente, non il più vecchio

`fermo_da` risponde a «da quanto nessuno lo rilancia né lo scioglie». Un rilancio che fallisce di nuovo scrive un fatto
nuovo e riparte l'orologio: chi ci sta mettendo le mani adesso non è un allarme. Il fatto più vecchio direbbe «da quando è
rotto», che è un'altra domanda. È sempre valorizzato quando il lotto è fermo.

---

### Che cosa conta e che cosa no

* Le segnalazioni **ritirate** non contano.
* Le segnalazioni di un documento **uscito dal giro** non contano. ⚠️ Quelle **senza documento** contano sempre: la
  critica del giro ferma il giro.
* Un documento `ESCLUSO` non conta fra gli errori: è la via d'uscita dichiarata.
* I documenti **presi in carico** si contano sugli esiti, non sul perimetro, che è vuoto sui giri di massa.

Il significato dei conteggi, uno per uno, è nella pagina di
[vendite.fn_get_lotto_segnalazioni_summary](/dbzero/vendite/funzioni/fn_get_lotto_segnalazioni_summary).

---

### Quanto costa

Chiedere un lotto legge solo le righe di quel lotto, nelle quattro tabelle. Chiederli tutti aggrega i quattro registri
interi: è una lettura da digest, non da riga di lista.

---

### ⚠️ Chi vede che cosa

La vista segue la row security di chi legge: una persona vede il riepilogo dei **propri** lotti, e un lotto fuori
perimetro **non c'è**. La funzione lettrice per quel lotto risponde zeri e «non fermo». Il presidio la conta da
proprietario, e vede tutto.

---

### Test

* `db/pgtap/vendite/test-lotti-fermi-verdetto-a-db-v1.sql` — un caso per motivo, la critica ritirata, il documento
  uscito, la precedenza, l'orologio, la parità fra funzione e vista, la spartizione fra i due presidi.

---

### Note di migrazione

* 2026-09-19 — nasce: i conteggi stavano nella funzione e il verdetto nel backend. Da qui la regola sta nel database, per
  decisione di Tid (brief-db-osservabilita-lotto-fermo-r6-indici §2).

---

{% include-markdown "signature-core.md" %}
