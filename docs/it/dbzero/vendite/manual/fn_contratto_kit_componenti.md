## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratto_kit_componenti`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe_componenti](/dbzero/vendite/tabelle/listini_righe_componenti) — il prezzo dei componenti nel listino
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti di un kit negoziato
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — ne fa la somma, il prezzo del kit
> * [vendite.fn_listino_versione_alla_data](/dbzero/vendite/funzioni/fn_listino_versione_alla_data) — la versione che vale quel giorno
> * [vendite.fn_resolve_prezzo_listino_v2_esito](/dbzero/vendite/funzioni/fn_resolve_prezzo_listino_v2_esito) — il prezzo di ogni componente
> * [vendite.fn_prezzo_listino_a_periodicita](/dbzero/vendite/funzioni/fn_prezzo_listino_a_periodicita) — la conversione fra periodicità
> * [vendite.fn_prezzo_resolver_contesto](/dbzero/vendite/funzioni/fn_prezzo_resolver_contesto) — il contesto che si conserva
> * [vendite.fn_provenienza_prezzo_esplosa](/dbzero/vendite/funzioni/fn_provenienza_prezzo_esplosa) — chi legge quel contesto
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il canone e i kit

---

### 🎯 Scopo Principale

I componenti, coi prezzi, di un kit che il contratto **non negozia**, presi dal listino del contratto a un certo giorno.

Un kit negoziato porta i suoi componenti sulla riga. Due kit non li hanno: la **quota fissa** del listino, che non ha una riga nel contratto, e l'**adesione**, che ha una riga senza prezzo né componenti. Questa funzione serve a loro.

---

### La stessa forma dei componenti scritti sulle righe

Componente, unità di misura (quella del componente), coefficiente della distinta, prezzo, esposizione in fattura e provenienza del prezzo escono come li porterebbe una riga negoziata. Chi scompone il kit in commessa lavora così allo stesso
modo nei due casi.

La usano in due: il giro degli addebiti, per il prezzo del kit, che è la somma di prezzo per coefficiente; e il backend, per mandare in commessa i componenti. Tutti e due la interrogano **allo stesso giorno**, l'inizio del periodo
addebitato, così i componenti fanno esattamente il prezzo del kit.

---

### Da dove viene il prezzo

* La **versione** di listino è quella che dà i prezzi al contratto quel giorno: in vigore, o fissata a prezzi bloccati.
* Il **prezzo** lo dice la ricerca del prezzo, sul componente dentro quel kit. Oggi è quello del listino senza la variazione globale del contratto, come nell'anteprima del listino. La regola non è ricopiata qui: se deve cambiare, cambia là.
* Se il contratto aderisce al kit con una **periodicità diversa** da quella del listino, il prezzo di ogni componente è convertito, e quindi anche la somma.

---

### La provenienza è di chi ha dato il prezzo

Ogni componente cita la versione di listino da cui viene il suo prezzo, e la riga di commessa la conserva. ⭐ Non cita invece una riga di listino: il prezzo di un componente sta fra i componenti del kit, non fra le righe, e fuori dalla bozza è
già immutabile.

---

### Quando un prezzo manca

Un componente senza prezzo quel giorno esce lo stesso, col prezzo vuoto e senza provenienza. Chi somma non dà allora un prezzo al kit, invece di darne uno parziale.

Un contratto che chi chiama non vede, senza listino, o senza una versione quel giorno, dà un elenco vuoto.

---

### Test

* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — i componenti dal listino, la quota fissa, l'adesione, la provenienza.
* `db/pgtap/vendite/test-canoni-sconto-e-periodicita-v1.sql` — la conversione di periodicità.

---

### Note di migrazione

* 2026-10-31 — nasce coi canoni a periodi dei contratti (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
