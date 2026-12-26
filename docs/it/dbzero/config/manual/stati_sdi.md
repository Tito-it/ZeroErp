## 📘 Documentazione Concettuale – Tabella `config.stati_sdi`

> **Ultimo aggiornamento**: 24 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio, che portano lo stato
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture)
>
> Approfondimento funzioni:
>
> * [vendite.fn_fattura_partita_sdi](/dbzero/vendite/funzioni/fn_fattura_partita_sdi) — partita
> * [vendite.fn_fattura_inviata_sdi](/dbzero/vendite/funzioni/fn_fattura_inviata_sdi) — inviata
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Il vocabolario degli **stati di un tentativo di invio** al Sistema di Interscambio. È separato dallo stato del
documento (`config.stati_doc_fiscale`).

---

### Gli stati

| Stato | Vuol dire | La fattura è partita | La fattura è inviata |
| --- | --- | --- | --- |
| `DA_INVIARE` | il file è preparato, non è uscito niente | no | no |
| `IN_INVIO` | l'invio è cominciato e l'esito non è ancora scritto | sì | no |
| `INVIATA` | lo SDI ha ricevuto il file | sì | sì |
| `CONSEGNATA` | lo SDI lo ha consegnato al destinatario | sì | sì |
| `SCARTATA` | lo SDI lo ha rifiutato | sì | no |

⭐ `IN_INVIO` si scrive **prima** di chiamare lo SDI. Se la chiamata resta senza risposta, la fattura risulta
partita: nel dubbio il suo numero non si libera.

Le ultime due colonne valgono sull'ultimo tentativo per «inviata», su un tentativo qualunque per «partita».

---

### Campi chiave

* **Identità**: `id`, `codice`, `codice_interno`. Le regole leggono `codice_interno`.
* **Ordine**: `ordine`, la progressione.
* **Governance**: `attivo`, `meta`.

---

### Regole

* Un tentativo in uno stato diverso da `DA_INVIARE` esiste solo su una fattura numerata.
* Un tentativo uscito da `DA_INVIARE` non ci torna e non si cancella.
* Uno stato nuovo conta da subito come «partito», e non conta come «inviato» finché la regola non lo nomina.

---

{% include-markdown "signature-core.md" %}
