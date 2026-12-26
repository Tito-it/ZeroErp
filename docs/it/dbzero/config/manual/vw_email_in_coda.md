## 📘 Documentazione Concettuale – Vista `config.vw_email_in_coda`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.email_log](/dbzero/config/tabelle/email_log) — il registro da cui la vista legge
>
> Approfondimento viste:
>
> * [dbops.vw_email_da_guardare](/dbzero/dbops/views/vw_email_da_guardare) — il presidio che ci mette la soglia
>
> Guide:
>
> * [Gestione Mail](/guide/gestione-mail) — la coda e i nuovi tentativi

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **«questa email è ancora in coda?»**, cioè il processo d'invio la deve ancora prendere
in mano.

È in coda una riga che non ha un esito finale e il cui prossimo tentativo è già dovuto, o non è mai stato fissato:

* le `PENDING`;
* le `RETRY` e le `FAILED` con tentativi residui.

`SENT`, `SIMULATA` e i `FAILED` a tentativi esauriti non sono in coda.

---

### ⭐ La definizione è scritta una volta

La stessa regola serve a due lettori: il processo che spedisce e il presidio che segnala una coda ferma. Scritta in
due posti divergerebbe alla prima modifica, e il presidio guarderebbe una coda che il processo non svuota più. Vive
qui, e «esito finale» a sua volta ha una sede sola, `script.fn_email_esito_finale`.

I `FAILED` con tentativi residui sono in coda di proposito: è il recupero. Se l'account viene configurato entro quei
tentativi, la mail parte da sola.

---

### Una `PENDING` può non essere ancora dovuta

La mail che un operatore ha appena confermato la sta spedendo l'applicazione: nasce con il prossimo tentativo
spostato in avanti, e finché quel momento non arriva non è in coda. Così il processo d'invio non la prende insieme
all'operatore. Se l'esito non arriva, alla scadenza entra in coda come le altre.

---

### `dovuta_dal`: da quando la coda la deve a qualcuno

È il prossimo tentativo, dove c'è; altrimenti la nascita della riga. L'attesa fra due tentativi è legittima: il
ritardo si misura da quando la mail era **dovuta**, non da quando è nata.

---

### ⚠️ Non è un presidio

Non ha una soglia e non è iscritta fra i presidi: è una vista di dominio. Chi la legge la legge col proprio perimetro:
il processo con la sua identità tecnica, una persona con le mail che vede.

---

### Test

* `db/pgtap/dbops/test-vw-email-da-guardare.sql` — il `RETRY` in attesa non è in coda, il `FAILED` esaurito nemmeno,
  la `PENDING` dovuta sì, `SENT` e `SIMULATA` no, e `dovuta_dal` è il prossimo tentativo dove c'è.
* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — la mail appena confermata non è in coda.

---

### Note di migrazione

* 2026-09-11 — nasce, perché la regola stava nel processo d'invio e in un commento che ometteva i `FAILED`.
* 2026-12-20 — anche la `PENDING` aspetta il suo prossimo tentativo, e «esito finale» passa alla funzione comune.

---

{% include-markdown "signature-core.md" %}
