## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_scaduta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati_doc_offerte](/dbzero/config/tabelle/stati_doc_offerte) — l'esito di ogni stato
>
> Approfondimento viste:
>
> * [vendite.vw_offerte_commerciali_lista](/dbzero/vendite/views/vw_offerte_commerciali_lista) — la colonna `is_scaduta`
>
> Approfondimento funzioni:
>
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno operativo dell'azienda

---

### 🎯 Scopo Principale

Dice se un'offerta è scaduta: il cliente non ha ancora risposto, e la validità proposta è passata.

---

### La regola

* **Il cliente non ha ancora risposto**: lo stato dell'offerta non ha un esito nel vocabolario. Oggi sono la bozza e l'emessa.
* **La validità è passata**: l'ultimo giorno è prima della data di riferimento. L'ultimo giorno è compreso.

Senza una fine l'offerta non scade. Un'offerta accettata, rifiutata, superata o annullata ha un esito, e non è scaduta nemmeno se la validità è passata.

Lo stato si legge per significato e non per codice: uno stato nuovo di attesa, senza esito, entra nella regola da sé.

---

### Riceve i valori, non l'offerta

Chi la chiama passa l'esito, la validità e la data di riferimento, che è il giorno operativo dell'azienda.

* **La lista** la usa per la sua colonna, e calcola il giorno una volta sola per tutte le righe.
* **Il dettaglio** la chiama sulla riga che sta già leggendo, senza interrogare l'intera vista della lista per un solo valore.

Così lista e dettaglio dicono la stessa cosa.

---

### ⭐ Due scelte che reggono la regola

* **È pura**: dipende solo dai valori che riceve, e il database la scioglie dentro la query che la usa. Non costa una chiamata per riga.
* **Accetta l'esito vuoto**: è il caso normale, il cliente che non ha risposto. Se davanti a un vuoto rinunciasse a rispondere, tacerebbe proprio quando la risposta giusta è «sì, scaduta».

---

### La scadenza non ferma niente

È un'informazione per chi guarda: un'offerta scaduta si può ancora accettare, e nessun automatismo ne cambia lo stato.

---

### Test

* `db/pgtap/vendite/test-offerta-guard-dal-vocabolario-v1.sql` — i casi sui valori, la forma della funzione, e la scadenza letta dalla lista mentre l'esito si sposta da uno stato all'altro.

---

{% include-markdown "signature-core.md" %}
