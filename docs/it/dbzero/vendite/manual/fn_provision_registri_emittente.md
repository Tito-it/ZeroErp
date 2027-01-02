## 📘 Documentazione Concettuale – Funzione `vendite.fn_provision_registri_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'azienda che nasce o si riaccende
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri che riceve
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — le famiglie di documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_provision_registri](/dbzero/vendite/funzioni/fn_provision_registri) — la regola di come nasce un registro
> * [vendite.fn_provision_registri_famiglia](/dbzero/vendite/funzioni/fn_provision_registri_famiglia) — la gemella, dal lato della famiglia
> * [vendite.trgfn_emittenti_fiscali_provision_registri](/dbzero/vendite/funzioni/trgfn_emittenti_fiscali_provision_registri) — il trigger che la chiama
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — che cosa riceve un'azienda quando nasce

---

### 🎯 Scopo Principale

Dà a un'azienda i registri di numerazione che le mancano, uno per ogni famiglia di documento attiva, fattura compresa.

Dice quanti ne ha creati, e non tocca quelli che ci sono già. Per la fattura crea il registro standard e ci collega le
coppie (tipo documento, natura) che non hanno un registro.

---

### ⭐ Scatta da sé, quando l'azienda nasce o si riaccende

Un documento non nasce se la sua azienda non ha il registro giusto. È il verso corretto, ma un'azienda nuova sarebbe
incapace di produrre documenti, e se ne accorgerebbe chi sta spedendo della merce, con un errore che parla di registri.

Per questo la creazione non è un passo da ricordare: la fa partire il trigger dell'azienda. Anche alla **riaccensione**,
perché un'azienda può nascere spenta, e mentre era spenta può essere nata una famiglia nuova.

---

### È un involucro sottile

Qui c'è solo il filtro, «questa azienda, tutte le famiglie». Codice, descrizione, forma del numero e politica stanno nella
primitiva, e chi vuole cambiare come nasce un registro cambia quella.

⛔ Un parametro in più creerebbe una seconda funzione con lo stesso nome, e il trigger continuerebbe a chiamare la vecchia.

---

### I registri nascono già formattati

Prefisso e cifre vengono dai default della famiglia. ⛔ Non è un abbellimento: chi numera legge la forma **solo** dal
registro, e uno senza prefisso darebbe numeri nudi senza nessun errore, proprio nel momento in cui nessuno guarda.

---

### Ripetibile senza danni

Chiamarla due volte non crea doppioni. Un registro di cui qualcuno ha cambiato la serie o la politica resta com'è: quella è
una decisione.

Con un'azienda assente risponde zero e non solleva: la chiama un trigger, e una riga senza quel dato non è un errore di
dominio.

---

### Test

* `db/pgtap/vendite/test-registro-fattura-nasce-con-emittente-v1.sql` — i registri di un'azienda che nasce, fattura
  compresa.
* `db/pgtap/vendite/test-numero-prefisso-registro-v1.sql` — nascono col prefisso della famiglia.

---

### Note di migrazione

* 2026-09-01 — la regola passa alla primitiva, quando nasce la gemella per famiglia.
* 2026-10-18 — anche la fattura: prima la porta dava i soli registri degli altri documenti.

---

{% include-markdown "signature-core.md" %}
