## 📘 Documentazione Concettuale – Funzione `vendite.fn_dichiara_fatture_inviate`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio, dove scrive
> * [vendite.correzioni_fatture](/dbzero/vendite/tabelle/correzioni_fatture) — una correzione aperta ferma la dichiarazione
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
>
> Approfondimento funzioni:
>
> * [script.fn_check_fattura_dichiarabile_inviata](/dbzero/script/funzioni/fn_check_fattura_dichiarabile_inviata) — i motivi che la fermano, leggibili anche prima del gesto
> * [vendite.fn_dichiara_lotto_inviato](/dbzero/vendite/funzioni/fn_dichiara_lotto_inviato) — lo stesso gesto da un lotto: sceglie le fatture e chiama questa
> * [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — la regola «è inviata», che dopo il gesto risponde sì
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — «Dichiarare inviata una fattura»

---

### 🎯 Scopo Principale

È il verbo con cui l'operatore dichiara che una o più fatture sono **uscite dall'azienda** per una strada che il programma non
vede: un invio allo SDI fatto fuori dal programma, o un'azienda che dallo SDI non passa.

Da quel momento la fattura è inviata per ogni regola che lo chiede: il numero non si libera più, il PDF si può spedire per email, il
cliente la legge nella sua area.

---

### Che cosa scrive

* Se l'ultimo tentativo di invio è ancora «da inviare», è **quello** a diventare inviato: non ne nasce un altro.
* Se la fattura non ha tentativi, ne nasce uno già inviato.

⭐ **Sul tentativo resta scritto che è una dichiarazione a mano**, chi l'ha fatta e quando: non è una risposta dello SDI, e chi legge
la storia deve poterla distinguere.

Restituisce una riga per fattura, col tentativo scritto. Non registra scarti né consegne, e non cambia lo stato fiscale della
fattura.

---

### Tutte o nessuna

Se una sola fattura dell'elenco è rifiutata, non ne viene dichiarata nessuna. I doppioni dell'elenco contano una volta.

---

### Che cosa rifiuta

Il verbo non ha una regola sua: chiede a `script.fn_check_fattura_dichiarabile_inviata` e solleva il primo motivo.

* **La fattura senza numero**: non c'è un documento da dichiarare uscito.
* **La fattura con una correzione aperta**: è vuota.
* **Quella già inviata o consegnata.**
* **Quella in invio**: l'esito lo scrive chi sta inviando.
* **Quella scartata**: si corregge, non si dichiara risolta.

⛔ La regola è per esclusione: passano solo la fattura senza tentativi e quella col tentativo «da inviare». Uno stato aggiunto al
vocabolario ferma, finché qualcuno non lo guarda.

---

### ⚠️ Non si torna indietro

Un tentativo partito non torna «da inviare» e non si cancella. Una dichiarazione sbagliata si chiude con una nota di credito.

---

### Permesso, perimetro e lucchetti

* **Il permesso** è l'azione `dichiara_fatture_inviate`.
* **Il perimetro** si controlla fattura per fattura, prima dei motivi. Il verbo scrive per conto del proprietario, quindi la fattura di
  un'altra azienda risponde come quella che non c'è.
* **Le fatture si bloccano in ordine di id**, come nel recupero dei numeri: i due verbi si aspettano, e chi arriva secondo rilegge
  la situazione. Senza, un numero si potrebbe liberare mentre la fattura viene dichiarata uscita.
* **La porta del recupero dei numeri si spegne all'ingresso**: l'applicazione potrebbe averla lasciata accesa, e da qui non si apre.

---

### ⚠️ Che cosa oggi non copre

* **Non è l'unica strada per un tentativo già inviato.** `vendite.fn_prepare_sdi_payload` accetta come parametro lo stato in cui
  aprire i tentativi, e non chiede questo permesso: il guard della tabella le impone solo che la fattura sia numerata (FA-6).

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — elenco nullo o vuoto.
* `E_PERMESSO_NEGATO` — manca l'azione.
* `E_FATTURA_NON_TROVATA` — la fattura non c'è, o è fuori dal perimetro.
* `E_DICHIARA_INVIATA_SENZA_NUMERO`, `E_DICHIARA_INVIATA_IN_CORREZIONE`, `E_DICHIARA_INVIATA_GIA_INVIATA`,
  `E_DICHIARA_INVIATA_SCARTATA`, `E_DICHIARA_INVIATA_INVIO_IN_CORSO` — i motivi della check.

---

### Test

* `db/pgtap/vendite/test-dichiara-fatture-inviate-v1.sql` — permesso, ogni rifiuto, i due modi di scrivere il tentativo, la traccia.
* `db/pgtap/vendite/test-dichiara-lotto-inviato-v1.sql` — lo stesso gesto dal lotto.

---

{% include-markdown "signature-core.md" %}
