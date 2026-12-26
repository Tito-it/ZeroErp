## 📘 Documentazione Concettuale – Vista `script.vw_flusso_doc_sorgente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pratiche.pratiche_sorgenti](/dbzero/pratiche/tabelle/pratiche_sorgenti) — i collegamenti fra cui sceglie, con il loro `flusso_id`
> * [pratiche.flussi](/dbzero/pratiche/tabelle/flussi) — i flussi della pratica
>
> Approfondimento viste:
>
> * [script.vw_pratica_doc_sorgente](/dbzero/script/views/vw_pratica_doc_sorgente) — la gemella, una riga per pratica
> * [script.vw_stato_sorgente](/dbzero/script/views/vw_stato_sorgente) — il descrittore dello stato di ogni documento
>
> Guide:
>
> * [Gestione pratiche](/guide/gestione-pratiche) — pratiche, flussi e documenti collegati
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga

---

### 🎯 Scopo Principale

Per ogni flusso di una pratica, il documento che lo rappresenta, con il suo descrittore normalizzato:
una riga per flusso, scelta fra i collegamenti di `pratiche.pratiche_sorgenti` che portano quel flusso.

È la sede unica della regola d'ancora a livello di flusso, e la legge il backend per il percorso della
pratica e per la coda di lavoro. La regola a livello di pratica sta nella gemella
`script.vw_pratica_doc_sorgente`.

---

### La regola d'ancora: prima il ROOT

Fra i collegamenti del flusso vince il primo in quest'ordine:

1. il collegamento **`ROOT`**, cioè il documento del passo: un flusso ne ha al più uno;
2. il documento **risolto** batte quello non risolto;
3. il documento **vivo** (non terminale) batte quello terminale;
4. il collegamento **più recente** batte il più vecchio.

⭐ Rispetto alla gemella cambia solo il primo criterio. Un flusso è un passo della pratica, e il suo
documento è quello che il passo ha prodotto anche quando è già concluso: un collegato più vivo non lo
sostituisce. Dal secondo criterio in poi la regola è la stessa della pratica, e vale per i flussi che
non hanno un `ROOT`.

Un collegamento senza flusso appartiene alla pratica, non a un flusso, e qui non crea righe. Il ripiego
è quello della gemella: un documento non risolto dà `risolto` falso e i campi di stato vuoti, mai una
sentinella.

---

### Come si trova il documento

Come nella gemella: la vista espone le stesse colonne più `flusso_id`, la chiave del documento sta
nelle colonne del modello (`sorgente_id` oppure `sorgente_uid`, una sola) e il documento si cerca nella
vista dello stato un ramo per chiave, dentro una `LATERAL`, perché sotto row security ogni ramo arrivi
al suo indice.

---

### 🔴 La vista gira con il perimetro di chi legge

La vista è `security_invoker`: il descrittore del documento è vuoto quando il documento è fuori dal
perimetro di chi legge, e su un flusso con più collegamenti questo può cambiare il collegamento scelto.
Il ragionamento completo sta nella pagina della gemella.

---

### Test

* `db/pgtap/pratiche/test-vw-flusso-doc-sorgente-v1.sql` — il `ROOT` che vince su un collegato più
  recente, il flusso senza `ROOT`, una riga per flusso, il collegamento senza flusso che non ne crea, il
  documento non risolto, le colonne uguali a quelle della gemella.

---

### Note di migrazione

* 2026-11-09 — nasce portando nel database la regola d'ancora per flusso, che prima stava nel backend.

---

{% include-markdown "signature-core.md" %}
