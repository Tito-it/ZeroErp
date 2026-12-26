## 📘 Documentazione Concettuale – Funzione `script.fn_check_accredito_annullabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi_righe_accrediti](/dbzero/vendite/tabelle/resi_righe_accrediti) — il ponte fra la riga di reso e le sue rettifiche
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le rettifiche, con la loro emissione
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — il blocco in fatturazione
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_accreditare](/dbzero/vendite/views/vw_resi_da_accreditare) — la coda accrediti, che ne mostra il primo motivo
> * [vendite.vw_resi_righe_dettaglio](/dbzero/vendite/views/vw_resi_righe_dettaglio) — le righe del reso, con lo stesso motivo
>
> Approfondimento funzioni:
>
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — il verbo, che solleva il primo motivo
> * [vendite.fn_resi_da_accreditare](/dbzero/vendite/funzioni/fn_resi_da_accreditare) — la lettura della coda accrediti
> * [script.fn_check_rinuncia_reversibile](/dbzero/script/funzioni/fn_check_rinuncia_reversibile) — legata a questa dal modo in cui l'annullo cancella il ponte
> * [script.fn_check_reso_annullabile](/dbzero/script/funzioni/fn_check_reso_annullabile) — idem, col motivo `E_RESO_ANNULLO_CON_ACCREDITO`

---

### 🎯 Scopo Principale

Elenca i motivi che impediscono di annullare l'accredito di una riga di reso. Risponde `[]` quando l'accredito si può
annullare; non scrive e non solleva errori di dominio.

È la sede unica della regola. La legge il verbo `vendite.fn_annulla_accredito_riga_reso`, che solleva il codice del
primo motivo, e la legge il lato di lettura (la coda accrediti e le righe del reso) per spegnere il pulsante e dire
perché, invece di far scoprire il vincolo sbagliando. Avere una rettifica già emessa è uno stato: il pulsante non si
nasconde, si disabilita col motivo.

---

### I tre motivi, nell'ordine

| `reason` | Codice | Quando |
| --- | --- | --- |
| `NESSUN_ACCREDITO` | `E_ACCREDITO_NON_TROVATO` | non c'è nessuna riga di ponte per quella riga di reso |
| `FUORI_PERIMETRO` | `E_ACCREDITO_ANNULLO_INCOMPLETO` | non tutte le rettifiche sono visibili a chi chiede |
| `RETTIFICA_EMESSA` | `E_ACCREDITO_ANNULLO_NON_AMMESSO` | almeno una rettifica è uscita dalla finestra |

I codici sono quelli che il verbo solleva: questa funzione non li solleva, li nomina. ⚠️ L'ordine è il contratto,
perché il verbo solleva il primo: se qui divergesse, il tooltip direbbe una cosa e l'errore un'altra.

Il primo e il secondo motivo chiudono la risposta invece di accumularsi: i successivi leggono l'insieme delle
rettifiche, e senza insieme direbbero il falso; su un insieme non visibile per intero il conteggio del terzo uscirebbe
più basso del vero.

---

### Che cosa porta un motivo

Ogni motivo porta i quattro campi della famiglia `fn_check_*` (`codice`, `reason`, `reason_key`, `dettaglio`) e un
quinto, `valori`: i pezzi che compongono la frase che l'operatore legge, gli stessi che il verbo passa al lanciatore
d'errore. Stanno qui perché quella frase non si ricomponga in due posti diversi. Le `reason_key` stanno sotto
`vendite.resi.annullo_blocco.*`.

---

### ⛔ La rettifica è bloccata per tre condizioni, e si tengono tutte e tre

Una rettifica è uscita dalla finestra se è stata emessa, oppure se la sua attività fatturabile è bloccata in
fatturazione o è già legata a una riga di fattura.

Sembrerebbe più prudente dire «esiste un'attività fatturabile, quindi è bloccata». Sarebbe sbagliato: dopo un reset di
lotto quell'attività sopravvive, sbloccata e senza riga di fattura. La scorciatoia vieterebbe per sempre l'annullo dopo
un reset legittimo.

⛔ La regola è tutto o niente: basta una rettifica bloccata per rifiutare l'intero accredito. Un annullo parziale
lascerebbe la coda a chiedere un residuo che nessuno può più soddisfare.

---

### ⚠️ Il secondo motivo dipende da chi guarda

Le rettifiche hanno la row security per emittente, il ponte no. Una rettifica fuori perimetro si legge come «non c'è»,
e uno zero qui non è un dato: la funzione chiude. Due operatori possono quindi vedere lo stesso reso col pulsante in
stati diversi; è coerente col verbo, che rifiuterebbe comunque.

Per la stessa ragione la funzione gira come chi la chiama: da proprietario risponderebbe sempre «si può», e il pulsante
resterebbe acceso su un annullo che verrà rifiutato.

---

### ⚠️ «Mai accreditato» e «già annullato» sono lo stesso motivo

Il primo motivo li copre insieme, e non è un difetto: l'annullo cancella le righe di ponte, quindi lo stato osservabile
è identico. Distinguerli richiederebbe di tenere le righe annullate, e cambierebbe insieme altre due regole che si
reggono sulla sparizione della riga: `script.fn_check_rinuncia_reversibile` e il motivo `E_RESO_ANNULLO_CON_ACCREDITO`
di `script.fn_check_reso_annullabile`. Le tre si cambiano insieme o non si cambiano.

Una riga di reso inesistente non è un motivo a sé: risponde `NESSUN_ACCREDITO`, perché la funzione legge il ponte e
non la riga. A distinguere il caso è il verbo, quando blocca la riga.

---

### Una funzione per riga, e una colonna sua

La coda accrediti la chiama una volta per riga e ne mostra il primo motivo in `annullo_blocco_codice`. È la forma
ammessa per una lista, uno scalare per riga, come le altre letture per riga della coda. La colonna è nuova, non un
allargamento di `blocco_codice`: quella risponde a «perché non posso accreditare», e il suo valore `GIA_ACCREDITATO` è
proprio la condizione che abilita l'annullo.

La funzione è `STABLE`: è una lettura, e le viste che la chiamano per riga restano letture.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — la riga di reso manca o non è positiva (tecnico).

I codici dei motivi sono nella tabella sopra: la funzione non li solleva.

---

### Test

* `db/pgtap/vendite/test-annulla-accredito-riga-reso-v1.sql` — i tre motivi e il loro ordine; un test strutturale
  verifica che il verbo chiami questa funzione e non contenga più la regola, così le due non possono divergere.
* `db/pgtap/vendite/test-vw-resi-righe-dettaglio-v1.sql` — il motivo mostrato sulle righe del reso.

---

### Note di migrazione

* 2026-08-25 — nasce su richiesta del backend: il pulsante «Annulla l'accredito» restava acceso anche quando l'annullo
  non era più possibile, e l'operatore scopriva il rifiuto solo dopo aver scritto il motivo. Il predicato esce dal
  verbo e diventa leggibile prima. Cantiere: `brief-design-note-credito-resi` §45.

---

{% include-markdown "signature-core.md" %}
