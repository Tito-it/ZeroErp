## 📘 Documentazione Concettuale – Tabella `vendite.commesse_attivita_log`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la riga di commessa di cui si racconta l'evento
>
> Approfondimento funzioni:
>
> * [vendite.fn_aggiungi_onere_commessa](/dbzero/vendite/funzioni/fn_aggiungi_onere_commessa) — l'onere caricato a mano
> * [vendite.fn_annulla_commessa_attivita](/dbzero/vendite/funzioni/fn_annulla_commessa_attivita) — la riga manuale annullata
> * [vendite.fn_ritira_commessa_attivita_da_sorgente](/dbzero/vendite/funzioni/fn_ritira_commessa_attivita_da_sorgente) — le righe ritirate col loro documento
> * [vendite.fn_riporta_attivita_da_emettere](/dbzero/vendite/funzioni/fn_riporta_attivita_da_emettere) — il lavoro rimesso in coda
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — l'accredito di un reso
> * [vendite.fn_annulla_accredito_riga_reso](/dbzero/vendite/funzioni/fn_annulla_accredito_riga_reso) — l'accredito annullato

---

### 🎯 Scopo Principale

Il giornale dei fatti di dominio sulle righe di commessa: quale riga, che cosa le è successo, perché e con quali valori. Lo scrivono
le funzioni del database nella stessa transazione del fatto, qualunque sia l'applicazione che le chiama.

---

### Gli eventi

Ogni evento ha un solo scrittore, e `dettaglio` porta ciò che serve a ricostruirlo.

| Evento | Chi lo scrive | Che cosa porta |
| --- | --- | --- |
| `ONERE_AGGIUNTO` | `vendite.fn_aggiungi_onere_commessa` | articolo, causale, importo, motivo, istanza utility, tipo di documento fiscale |
| `RIGA_MANUALE_ANNULLATA` | `vendite.fn_annulla_commessa_attivita` | motivo, stato di emissione precedente, prezzo e tipo di movimento |
| `RIGA_RITIRATA_DA_SORGENTE` | `vendite.fn_ritira_commessa_attivita_da_sorgente` | motivo, documento d'origine, stato precedente, prezzo e tipo di movimento |
| `RIGA_RIPORTATA_DA_EMETTERE` | `vendite.fn_riporta_attivita_da_emettere` | attività fatturabile, competenza, giro e stato di esecuzione precedenti |
| `ACCREDITO_RICHIESTO` | `vendite.fn_accredita_riga_reso` | riga di reso, riga di fattura rettificata, prezzo copiato, quantità |
| `ACCREDITO_ANNULLATO` | `vendite.fn_annulla_accredito_riga_reso` | motivo, riga di reso, riga di fattura rettificata, quantità, quante rettifiche formavano l'accredito |

Il prezzo sta nel dettaglio di chi toglie una riga perché, a distanza di mesi, la domanda è quanto valore è uscito dal giro, non solo
che è uscito.

---

### Ciò che il giornale non racconta

Non c'è un evento per la nascita di una riga da un documento, per l'approvazione, per l'emissione o per una variazione di prezzo.
Le modifiche alle colonne della riga si leggono nello storico di `vendite.commesse_attivita`.

---

### ⚠️ I nomi degli eventi non hanno un vocabolario

`evento` è obbligatorio, ma nessun vincolo e nessuna tabella ne elencano i valori: un codice scritto male entrerebbe senza errore.
L'elenco è quello qui sopra, e chi aggiunge un evento lo aggiunge anche qui.

---

### Test

* `db/pgtap/vendite/test-porta-oneri-v1.sql`, `test-annulla-commessa-attivita-v1.sql`,
  `test-ritiro-commessa-attivita-da-sorgente-v1.sql`, `test-riporta-attivita-da-emettere-v1.sql`,
  `test-annulla-accredito-riga-reso-v1.sql` — ogni verbo scrive il suo evento.
* `db/pgtap/rls/test-rls-commesse-satelliti.sql` — chi non vede la commessa non ne vede il giornale.

---

{% include-markdown "signature-core.md" %}
