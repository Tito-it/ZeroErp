## 📘 Documentazione Concettuale – Funzione `vendite.fn_resi_riga_tetti_accredito`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — gli accrediti a cui il tetto si applica
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga rettificata, e la sua altra parte
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_resi_accrediti_guard](/dbzero/vendite/funzioni/trgfn_resi_accrediti_guard) — il controllo che la legge
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — da dove viene l'accredito dovuto
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — tiene il tetto della merce, leggendolo dalla coda

---

### 🎯 Scopo Principale

Dice quanto si può accreditare di una riga di reso contro una riga di fattura, leggendo sopra la policy di riga.

Porta due misure, in unità diverse, e l'elenco delle righe di fattura su cui la seconda si misura.

| Che cosa | Unità | Chi la legge |
| --- | --- | --- |
| i pezzi che la riga di fattura ha fatturato | quella della riga di fattura | il controllo degli accrediti, come tetto |
| le righe di fattura che compongono quel numero | — | lo stesso controllo, che somma gli accrediti su tutte |
| l'accredito dovuto per la riga di reso | merce (unità padre) | nessuno, oltre ai test |

⭐ Le unità contano: su un articolo composito tre righe di fattura valgono **una** unità di merce.

---

### L'accredito dovuto si calcola, e nessuno lo usa

Il verbo che accredita legge il dovuto direttamente dalla coda, non da qui. Il controllo degli accrediti usa solo il tetto della riga di fattura. La coda del documento si calcola comunque a ogni riga scritta fra gli accrediti: su un kit, una volta per componente. (RE-8)

---

### La riga spezzata dal plafond vale con la sua altra parte

Una riga che una dichiarazione d'intento ha coperto in parte sta in fattura su due righe. I pezzi fatturati sono la somma, e gli identificativi escono tutti e due, qualunque delle due sia stata chiesta.

---

### ⭐ Perché legge sopra la policy

La legge un controllo, e sotto la policy una riga fuori perimetro si legge come «non c'è». Un tetto letto così non dice più la verità: blocca a sproposito, o, con un confronto indeterminato, lascia passare.

Gira quindi coi permessi del proprietario, e anche la coda che chiama al suo interno gira così. Il percorso degli schemi è fissato: senza, un chiamante potrebbe far risolvere i nomi altrove.

Non è un buco: restituisce due numeri e gli identificativi delle parti di una riga che chi chiama ha già nominato.

---

### ⚠️ Zero, non vuoto, quando la riga non c'è

È il valore che rifiuta: qualunque quantità positiva lo supera. Con un valore vuoto il confronto sarebbe indeterminato e il controllo non bloccherebbe.

Anche la coda si chiede con un elenco **vuoto** di bolle, non con un elenco mancante: quello vorrebbe dire «tutta la coda», calcolata per rispondere zero.

---

### ⚠️ Il piano si prepara una volta sola

La funzione impone il piano generico alle sue interrogazioni. Senza, il database ripianificherebbe la coda del documento a ogni riga scritta.

È una proprietà che **non si vede nel corpo**: chi ricrea la funzione senza ripeterla la perde, senza errori e con gli stessi risultati. Sta qui e non sul controllo o sul verbo, perché imposto a tutta la scrittura rallenterebbe il resto.

---

### Test

* `db/pgtap/vendite/test-fn-resi-da-accreditare-chiusura-v1.sql` — i tetti di due resi sulla stessa riga di bolla, e quello della riga di fattura.
* `db/pgtap/vendite/test-accredita-riga-spezzata-plafond-v1.sql` — il tetto sulla riga spezzata.
* `db/pgtap/script/test-plan-cache-mode-piano-generico-v1.sql` — il piano generico.

---

### Note di migrazione

* 2026-08-18 — nasce con la nota di credito dei resi.
* 2026-09-21 — il dovuto si legge dalla coda del documento; prima si calcolava la coda di tutti i resi.
* 2026-10-11 — piano generico (brief-db-plancache-funzioni-con-query-incorporate).

---

{% include-markdown "signature-core.md" %}
