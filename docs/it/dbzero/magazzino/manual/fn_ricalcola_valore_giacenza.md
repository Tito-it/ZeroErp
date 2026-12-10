## 📘 Documentazione Concettuale – Funzione `magazzino.fn_ricalcola_valore_giacenza`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.valore_giacenza](/dbzero/magazzino/tabelle/valore_giacenza) — la copia che riscrive
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro da cui ri-somma
>
> Approfondimento viste:
>
> * [dbops.vw_magazzino_valore_giacenza_divergente](/dbzero/dbops/views/vw_magazzino_valore_giacenza_divergente) — la spia che dice quando serve
>
> Approfondimento funzioni:
>
> * [magazzino.fn_scrivi_movimento](/dbzero/magazzino/funzioni/fn_scrivi_movimento) — la primitiva, che scrive la copia movimento per movimento
> * [magazzino.fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro) — i lucchetti che prende

---

### 🎯 Scopo Principale

**Riscrive la copia del valore di magazzino dal registro**, per un magazzino e, se si vuole,
per un solo articolo. Ritorna, coppia per coppia, il valore prima e dopo.

---

### Una ri-somma, mai una ri-esecuzione

Il `valore` scritto su ogni movimento è un fatto: la funzione non lo ricalcola dal costo, lo somma.
La primitiva aggiunge alla copia gli stessi numeri, quindi copia e ri-somma coincidono per
costruzione.

Le copie del magazzino senza movimenti si cancellano: la primitiva scrive sempre il movimento
prima della copia, quindi una copia senza registro può venire solo da fuori porta. Nel valore
ritornato, una copia cancellata ha il valore «dopo» vuoto.

---

### Il magazzino è obbligatorio

Un magazzino è di un emittente, e «un ricalcolo che serve N emittenti li itera, non li somma».
Non esiste un ricalcolo di tutto il database in una chiamata.

---

### Uno strumento d'esercizio, del proprietario

Gira con i permessi del proprietario delle tabelle, non di un superuser: scrive dove
l'applicazione ha solo lettura. **La esegue solo il proprietario**: l'applicazione non la chiama e
nessun verbo la espone. È uno strumento di chi amministra il database, non un'operazione
dell'utente.

Le copie che riscrive passano dal guard di perimetro di `valore_giacenza`, che senza identità in
sessione si ferma, come per la primitiva. Le copie che cancella no: il guard è montato sulla
scrittura e sulla modifica, non sulla cancellazione.

---

### Quando serve

Quando la spia
[vw_magazzino_valore_giacenza_divergente](/dbzero/dbops/views/vw_magazzino_valore_giacenza_divergente)
non è vuota — cioè quando qualcuno ha scritto fuori dalla porta. Il ricalcolo rimette la copia;
capire chi ha scritto è l'altra metà del lavoro.

---

### Nessuno scrive mentre si somma

Prima di leggere il registro il ricalcolo prende gli stessi lucchetti della primitiva
([fn_prendi_lucchetti_registro](/dbzero/magazzino/funzioni/fn_prendi_lucchetti_registro)): con un
articolo, quello della sua coppia; con il magazzino intero, quello del magazzino **in esclusiva**,
che ferma anche gli articoli che non hanno ancora una riga. Un movimento in corso si aspetta, e uno
che arriva dopo aspetta il ricalcolo: nessun incremento va perso.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — il magazzino manca o non è un identificativo valido.

---

### Test

`db/pgtap/magazzino/test-fn-scrivi-movimento-valore-v1.sql` (test 8-9),
`db/pgtap/magazzino/test-valore-giacenza-divergenza-owner-v1.sql` e
`db/pgtap/magazzino/test-registro-lucchetti-e-valore-v1.sql` (il lucchetto del magazzino in
esclusiva).

---

### Note di migrazione

* 2026-09-18 — nasce con `brief-db-magazzino-lotto-2-motore` (§4.4, M-4).
* 2026-12-10 — `brief-db-revisione-magazzino`: somma il valore scritto sui movimenti, sotto lucchetto.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
