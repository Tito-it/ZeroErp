## 📘 Documentazione Concettuale – Funzione `config.trgfn_stati_propaga_codice_iso2`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — la tabella su cui è montata
> * [config.forme_giuridiche](/dbzero/config/tabelle/forme_giuridiche) — una delle due copie del codice
> * [config.tipi_soggetto_dettaglio](/dbzero/config/tabelle/tipi_soggetto_dettaglio) — l'altra
>
> Approfondimento funzioni:
>
> * [script.trgfn_sync_stato_iso2](/dbzero/script/funzioni/trgfn_sync_stato_iso2) — l'altra metà: allinea la copia quando si scrive la riga che la porta

---

### 🎯 Scopo Principale

Quando cambia il codice ISO2 di uno stato, lo porta in `stato_iso2` delle forme giuridiche e delle nature dei soggetti
di quello stato. Senza, le copie resterebbero col codice vecchio finché qualcuno non risalva ogni riga.

È montata `AFTER UPDATE` su `config.stati`, e scatta solo se il codice è cambiato davvero.

---

### Che cosa succede

| Caso | Esito |
| --- | --- |
| il codice cambia | le copie di quello stato prendono il codice nuovo; quelle degli altri stati non si toccano |
| il codice si toglie, e lo stato ha forme giuridiche o nature dei soggetti | `E_PARAMETRO_INVALIDO`, campo `codice_iso2`: nelle copie il codice è obbligatorio |
| il codice si toglie, e nessuna riga lo copia | passa |

Il codice è un campo a due caratteri fissi: due spazi valgono come un codice assente.

---

### Le copie si scrivono dalla porta normale

L'aggiornamento passa dai trigger delle due tabelle, storico compreso. La funzione gira coi privilegi di chi modifica lo
stato, che scrive anche le due tabelle dal pannello di configurazione.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — si toglie il codice a uno stato che ha delle copie.

---

### Test

* `db/pgtap/config/test-stati-propaga-codice-iso2-v1.sql` — il cambio arriva alle due copie e solo a quelle dello stato;
  il codice tolto si rifiuta se ci sono copie, passa se non ce ne sono.

---

{% include-markdown "signature-core.md" %}
