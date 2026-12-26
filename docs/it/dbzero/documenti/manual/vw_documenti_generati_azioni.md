## 📘 Documentazione Concettuale – Vista `documenti.vw_documenti_generati_azioni`

> **Ultimo aggiornamento**: 22 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [documenti.documenti_generati](/dbzero/documenti/tabelle/documenti_generati) — i documenti stampati
> * [config.azioni_riga](/dbzero/config/tabelle/azioni_riga) — il registro delle azioni di riga
>
> Approfondimento funzioni:
>
> * [script.fn_check_invia_email_documento](/dbzero/script/funzioni/fn_check_invia_email_documento) — il motivo di blocco di «Invia per email»
>
> Guide:
>
> * [Documenti e Stampe](/guide/documenti-e-stampe) — le stampe di un documento
> * [Gestione Mail](/guide/gestione-mail) — «Invia per email»

---

### 🎯 Scopo Principale

Le azioni di riga sui documenti stampati: per ogni documento, il motivo per cui un gesto non si può proporre, o
nessuno.

---

### Che cosa dice

Oggi un gesto solo, «Invia per email»: il primo motivo della sua check (l'azienda non scelta, la stampa senza file),
con la chiave di traduzione; nessun motivo vuol dire che il gesto si può proporre. È la superficie dell'azione nel
registro delle azioni di riga.

---

### Come si legge

Si filtra per documento: le colonne del documento stanno nella tabella dei documenti stampati, non qui. Lavora coi
diritti di chi la legge, che vede i documenti del suo perimetro. Calcola la check per ogni riga che rende.

---

### Test

* `db/pgtap/config/test-email-verbi-bozza-v1.sql` — il motivo per il super admin senza azienda e per la stampa senza
  file.

---

{% include-markdown "signature-core.md" %}
