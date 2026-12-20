## 📘 Documentazione Concettuale – Funzione `script.fn_get_vie_discendenti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [storico.stradario_trasformazioni](/dbzero/storico/tabelle/stradario_trasformazioni) — le trasformazioni delle vie, che la funzione percorre
>
> Approfondimento funzioni:
>
> * [dbops.fn_admin_merge_stradario](/dbzero/dbops/funzioni/fn_admin_merge_stradario) — chi scrive le trasformazioni
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — i registri delle trasformazioni

---

### 🎯 Scopo Principale

Data una via, restituisce tutte quelle che ne sono derivate per trasformazione amministrativa, ciascuna col livello di
profondità a cui si trova nella catena.

---

### Le trasformazioni si incatenano

Una via fusa in un'altra può essere a sua volta rinominata. Cercare un solo passo darebbe una risposta parziale, e
parziale in modo silenzioso: per questo la funzione segue la catena da una via alla successiva, in
`storico.stradario_trasformazioni`, finché ce ne sono, e restituisce ogni via trovata con il suo livello (1 per quelle
derivate direttamente, 2 per le derivate di quelle, e così via).

Le trasformazioni le registra `dbops.fn_admin_merge_stradario`.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la usa**: nessun oggetto del database, né il backend, né il frontend, né un test pgTAP la chiama.
* **Una catena che torna su se stessa non finisce.** La ricerca segue i passaggi senza ricordare le vie già viste: se le
  trasformazioni registrate formassero un giro (una via A diventa B, e B torna A), la funzione girerebbe senza fine.
  Nessun vincolo della tabella impedisce un giro.

---

{% include-markdown "signature-core.md" %}
