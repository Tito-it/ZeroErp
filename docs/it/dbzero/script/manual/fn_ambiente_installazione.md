## 📘 Documentazione Concettuale – Funzione `script.fn_ambiente_installazione`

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
>
> Approfondimento funzioni:
>
> * [script.fn_ambiente_dichiarato](/dbzero/script/funzioni/fn_ambiente_dichiarato) — la stessa lettura per chi descrive, che risponde nulla invece di fermarsi
> * [maintenance.fn_sveglia_accesa](/dbzero/maintenance/funzioni/fn_sveglia_accesa) — la sveglia di un processo, che decide in base all'ambiente
> * [anagrafiche.fn_provisiona_dati_di_sviluppo](/dbzero/anagrafiche/funzioni/fn_provisiona_dati_di_sviluppo) — i dati di prova, solo in sviluppo

---

### 🎯 Scopo Principale

Dice in che ambiente gira questa installazione, `SVILUPPO` o `PRODUZIONE`, per chi deve **decidere** in base a lui; se l'ambiente non è dichiarato si ferma con un errore.

È la sede unica della domanda per chi decide: la sveglia di un processo, il provisioning dei dati di prova, i guard e le fixture che esistono solo in sviluppo.

---

### Chi decide e chi descrive

L'ambiente si legge in due modi, da due funzioni gemelle sulla stessa riga di `dbops.installazione`:

| Funzione | Per chi | Se l'ambiente manca |
| --- | --- | --- |
| `fn_ambiente_installazione` | chi **decide** (la sveglia di un processo, il provisioning dei dati di prova) | errore |
| `fn_ambiente_dichiarato` | chi **descrive** (il panorama dei processi, i presidi) | nulla |

Questa funzione compone l'altra: la lettura della riga sta in un posto solo, e qui si aggiunge il rifiuto.

---

### ⛔ Niente override e niente ripiego

Come il fuso operativo, l'ambiente non ha override (un ambiente per utente o per azienda non ha senso) e non ha ripiego. Un valore mancante non diventa «produzione per prudenza»: l'installazione va dichiarata, nella fase finale del provisioning. Anche un valore fuori dai due ammessi è un ambiente non dichiarato.

---

### Codici errore

* `E_CONFIG_MANCANTE` — l'ambiente non è dichiarato, o non è né `SVILUPPO` né `PRODUZIONE`.

---

### Test

`db/pgtap/dbops/test-installazione-ambiente-v1.sql` (la lettura e il rifiuto dell'ambiente non dichiarato) e `db/pgtap/dbops/test-processi-accensione-produzione-v1.sql` (la sveglia dei processi in produzione).

---

### Note di migrazione

* 2026-10-16 — nasce, con la gemella per chi descrive, quando l'accensione dei processi diventa diversa per ambiente.

---

{% include-markdown "signature-core.md" %}
