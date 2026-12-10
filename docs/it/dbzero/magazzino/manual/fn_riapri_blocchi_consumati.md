## 📘 Documentazione Concettuale – Funzione `magazzino.fn_riapri_blocchi_consumati`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti_attesi](/dbzero/magazzino/tabelle/movimenti_attesi) — dove nascono i blocchi riaperti
>
> Approfondimento funzioni:
>
> * [magazzino.fn_storna_movimenti_sorgente](/dbzero/magazzino/funzioni/fn_storna_movimenti_sorgente) — chi la chiama, per ogni movimento stornato
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) — il contrario

---

### 🎯 Scopo Principale

**Riapre i blocchi che un'uscita aveva consumato**, quando quell'uscita viene stornata. Ritorna quanti
ne ha aperti.

---

### ⭐ Perché si riaprono da sé

Il blocco diceva «questi pezzi sono per Rossi». La bolla per Rossi lo consuma, poi si annulla: la
consegna non è avvenuta e la merce rientra. Se il blocco restasse chiuso, la merce promessa a Rossi
diventerebbe libera per tutti senza che nessuno l'abbia deciso.

---

### Un blocco nuovo, non quello di prima

Per ogni blocco consumato nasce un blocco nuovo e aperto, della quantità **consumata da quell'uscita**,
con lo stesso beneficiario e la stessa nota; `meta` ricorda da quale viene. Il blocco chiuso resta
com'è: è la storia di ciò che è successo.

Se il consumo era stato parziale, il residuo è già un blocco suo, e dopo l'annullo i blocchi aperti
sono due. La quantità riservata torna quella di prima.

---

### ⚠️ Non ricorda di essere già passata

Chiamata due volte sullo stesso movimento riaprirebbe due volte. La protegge chi la chiama: un
movimento si storna una volta sola, e lo garantisce il vincolo sul registro. È riservata:
l'applicazione non la esegue.

---

### Codici errore

* `E_MAG_CHIAMATA_NON_VALIDA` — il movimento manca o non è un identificativo valido.

---

### Test

* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — annullata la bolla, i due blocchi tornano per
  quanto era stato consumato, e il riservato è quello di prima.

---

### Note di migrazione

* 2026-12-10 — nasce con `brief-db-revisione-magazzino`.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
