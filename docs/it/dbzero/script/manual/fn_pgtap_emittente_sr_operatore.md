## 📘 Documentazione Concettuale – Funzione `script.fn_pgtap_emittente_sr_operatore`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_pgtap_emittente_operatore](/dbzero/script/funzioni/fn_pgtap_emittente_operatore) — la compagna, che sceglie l'azienda
> * [script.fn_pgtap_set_contesto_operatore](/dbzero/script/funzioni/fn_pgtap_set_contesto_operatore) — il contesto da aprire prima
> * [script.fn_pgtap_registro_fattura](/dbzero/script/funzioni/fn_pgtap_registro_fattura) — il registro della stessa azienda, per le fixture delle fatture
>
> Guide:
>
> * [Come si scrive un test pgTAP](/guide/pgtap-come-si-scrive-un-test) — l'emittente non si pesca, si deriva

---

### 🎯 Scopo Principale

Dà a una fixture pgTAP il **soggetto ruolo** dell'azienda su cui l'operatore del contesto può scrivere, per le tabelle
che riferiscono l'emittente per soggetto ruolo invece che per chiave primaria.

---

### Due chiavi per la stessa azienda, due funzioni

Alcune tabelle riferiscono l'emittente per chiave primaria (`emittente_fiscale_id`), altre per soggetto ruolo
(`emittente_soggetto_ruolo_id`, per esempio commesse e fatture). Le due chiavi non sono intercambiabili.

La scelta di **quale** azienda sta in un posto solo, `script.fn_pgtap_emittente_operatore`: questa funzione la chiede a
lei e ne traduce la chiave nel soggetto ruolo. Se la compagna solleva (nessun contesto, nessuna azienda), solleva anche
questa.

Non è una scorciatoia per aggirare le policy: rende scrivibile ciò che l'applicazione scriverebbe. Una fixture che ha
bisogno di un'azienda diversa cambia operatore di contesto.

⚠️ Lasciare la colonna vuota in una fixture non dà «una riga senza emittente», dà **nessuna riga**: su
`vendite.commesse`, per esempio, la policy dell'operatore respinge una riga il cui emittente non sta nel suo perimetro,
e un emittente assente non ci sta mai.

---

{% include-markdown "it/dbzero/dbops/_fixture-pgtap.md" %}

---

{% include-markdown "signature-core.md" %}
