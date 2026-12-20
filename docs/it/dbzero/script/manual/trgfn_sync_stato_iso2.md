## 📘 Documentazione Concettuale – Trigger function `script.trgfn_sync_stato_iso2`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — da dove legge il codice ISO2
> * [config.forme_giuridiche](/dbzero/config/tabelle/forme_giuridiche) — una delle due tabelle che la usano
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — l'altra
>
> Approfondimento funzioni:
>
> * [script.fn_stato_id_da_iso2](/dbzero/script/funzioni/fn_stato_id_da_iso2) — la strada opposta, dal codice ISO2 all'id

---

### 🎯 Scopo Principale

Copia nella colonna `stato_iso2` di una riga il codice ISO2 dello stato indicato da `stato_id`,
prima di ogni inserimento e di ogni modifica.

---

### Una copia del codice, tenuta dalla riga

La agganciano due tabelle di configurazione, `config.forme_giuridiche` e
`config.tipi_soggetto_dettaglio`: tutte e due hanno `stato_id` e la copia `stato_iso2`. Va bene per
qualunque tabella con quelle due colonne.

In quelle due tabelle `stato_iso2` è obbligatoria: una riga senza stato, o con uno stato che non
esiste, resta senza codice e viene rifiutata dal vincolo della colonna.

---

### ⚠️ Che cosa oggi non copre

* La copia si aggiorna solo quando si scrive la riga che la porta: se cambia il codice ISO2 di uno
  stato in `config.stati`, le righe che lo copiano restano col codice vecchio finché qualcuno non le
  riscrive.
* Nessun pgTAP la prova.

---

{% include-markdown "signature-core.md" %}
