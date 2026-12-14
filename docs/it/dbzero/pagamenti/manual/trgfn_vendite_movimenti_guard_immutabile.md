## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_movimenti_guard_immutabile`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — dove è montato
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — il rimedio a un movimento sbagliato
> * [pagamenti.fn_registra_distinta_interna](/dbzero/pagamenti/funzioni/fn_registra_distinta_interna) — chi scrive i movimenti
> * [pagamenti.trgfn_vendite_movimenti_sync_contabile_from_riga](/dbzero/pagamenti/funzioni/trgfn_vendite_movimenti_sync_contabile_from_riga) — il mirror, che dopo questo guard vede solo l'inserimento
> * [pagamenti.trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale) — lo stesso confronto sulla distinta ferma
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le colonne che il confronto ignora
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — «Registrare è irreversibile, e dichiara la propria portata»

---

### 🎯 Scopo Principale

Il movimento di incasso, una volta scritto, non cambia e non si cancella, per nessuno,
proprietario compreso. È il registro del denaro: un errore si rimedia con movimenti nuovi di
segno opposto, ripensando la riga contabile.

---

### ⭐ Un fatto non si corregge, si compensa

Il movimento lo scrive la registrazione, e da lì conta nei saldi. Il guard rifiuta ogni modifica
e ogni cancellazione: il rimedio è il ripensamento
([fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe)), che scrive lo storno e le
destinazioni in una distinta nuova e lascia il registro com'è.

Prima la garanzia stava nel fatto che l'applicazione ha solo `SELECT` sui movimenti; ora vale
anche per i verbi e per i processi di sistema, che girano come proprietario.

---

### La riscrittura identica passa

Un aggiornamento che, tolte le colonne di
[script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto), lascia
la riga identica non è un cambio, e passa: è lo stesso confronto della distinta ferma
([trgfn_vendite_contabili_guard_finale](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_finale)).

---

### Parla per primo

Scatta prima dell'aggiornamento e della cancellazione, in fase `a05` («non si tocca»), prima del
mirror dalla riga (`a10`): sull'aggiornamento di un movimento il rifiuto è questo, e il mirror
vede solo l'inserimento.

---

### Codici errore

* `E_MOVIMENTO_IMMUTABILE` — si modifica o si cancella un movimento; il valore è l'id del
  movimento.

---

### Test

* `db/pgtap/pagamenti/test-registrazione-presidi-v1.sql` — un movimento che cambia importo e uno
  che si cancella sono rifiutati, anche al proprietario; un aggiornamento che non cambia niente
  passa.

---

### Note di migrazione

* 2026-12-14 — nasce con la revisione pagamenti, giro 2b, quando nasce il movimento da
  attribuire e il mirror dalla riga smette di guardare l'aggiornamento.

---

{% include-markdown "signature-core.md" %}
