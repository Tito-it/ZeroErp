## 📘 Documentazione Concettuale – Funzione `script.fn_ambiente_dichiarato`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.installazione](/dbzero/dbops/tabelle/installazione) — la riga che dichiara l'ambiente
>
> Approfondimento viste:
>
> * [dbops.vw_ambiente_non_dichiarato](/dbzero/dbops/views/vw_ambiente_non_dichiarato) — il presidio dell'installazione non dichiarata
> * [dbops.vw_radici_di_prova_in_produzione](/dbzero/dbops/views/vw_radici_di_prova_in_produzione) — il presidio dei dati di prova in un database di produzione
>
> Approfondimento funzioni:
>
> * [script.fn_ambiente_installazione](/dbzero/script/funzioni/fn_ambiente_installazione) — la gemella per chi decide, che si ferma se l'ambiente manca
> * [dbops.fn_processo_acceso_dichiarato](/dbzero/dbops/funzioni/fn_processo_acceso_dichiarato) — la sveglia di un processo, letta per descriverla

---

### 🎯 Scopo Principale

Dice in che ambiente gira questa installazione, `SVILUPPO` o `PRODUZIONE`, oppure nulla se l'ambiente non è ancora dichiarato: è la lettura per chi **descrive** e non decide.

---

### Nulla è la cosa da mostrare, non un ripiego

Un pannello o un presidio che descrive l'installazione non deve fermarsi quando l'ambiente non è dichiarato: un'installazione non dichiarata è proprio una delle cose da mostrare. Per questo la funzione risponde nulla invece di sollevare.

Il nulla non è un valore da usare per decidere. Chi decide in base all'ambiente (la sveglia di un processo, i dati di prova) usa `script.fn_ambiente_installazione`, che compone questa lettura e aggiunge il rifiuto: la riga di `dbops.installazione` si legge in un posto solo. La differenza fra le due è spiegata nella pagina della gemella.

---

### Chi la usa

* i presidi dell'installazione non dichiarata e dei dati di prova in un database di produzione;
* la sveglia dei processi letta per descriverla, e il guard sull'accensione dei processi;
* il backend, per il panorama dei processi e per il pannello dei dati di sviluppo.

---

### Test

* `db/pgtap/dbops/test-installazione-ambiente-v1.sql` — la lettura dell'ambiente, il nulla sull'installazione non dichiarata, il rifiuto della gemella.
* `db/pgtap/dbops/test-processi-accensione-v1.sql` — l'accensione dei processi, che legge l'ambiente.

---

### Note di migrazione

* 2026-10-16 — nasce, con la gemella per chi decide, quando l'accensione dei processi diventa diversa per ambiente.

---

{% include-markdown "signature-core.md" %}
