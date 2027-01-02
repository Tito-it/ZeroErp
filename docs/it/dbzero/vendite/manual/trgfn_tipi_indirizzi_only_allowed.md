## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_tipi_indirizzi_only_allowed`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali tipi di indirizzo ammette ogni documento
> * [config.tipi_indirizzi](/dbzero/config/tabelle/tipi_indirizzi) — il catalogo dei tipi
> * [vendite.preventivi_indirizzi](/dbzero/vendite/tabelle/preventivi_indirizzi) · [vendite.ordini_indirizzi](/dbzero/vendite/tabelle/ordini_indirizzi) · [vendite.ddt_indirizzi](/dbzero/vendite/tabelle/ddt_indirizzi) · [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) · [vendite.offerte_commerciali_indirizzi](/dbzero/vendite/tabelle/offerte_commerciali_indirizzi) · [vendite.contratti_indirizzi](/dbzero/vendite/tabelle/contratti_indirizzi) · [acquisti.ddt_indirizzi](/dbzero/acquisti/tabelle/ddt_indirizzi) — gli indirizzi dei documenti
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — i tipi di indirizzo e chi li usa

---

### 🎯 Scopo Principale

Controlla che un indirizzo messo su un documento sia di un tipo che quel documento ammette: la fatturazione su una fattura, la
consegna su una bolla.

È un guard solo per tutte le tabelle degli indirizzi dei documenti, comprese quelle della bolla d'acquisto. Scatta quando la riga nasce e quando
ne cambia il tipo.

---

### I tipi ammessi sono configurazione

Quali tipi vanno su quale documento lo dice `config.tipi_indirizzi_allowed`, e solo lei. L'**ambito** è il codice della sorgente del
documento (`PREVENTIVO`, `ORDINE_VENDITA`, `DDT_VENDITA`, `FATTURA`, `OFFERTA_COMMERCIALE`, `CONTRATTO`, `DDT_ACQUISTO`), e il montaggio lo
passa come argomento. Cambiare gli ammessi vuol dire cambiare la configurazione, non il programma.

⛔ **Un documento senza configurazione non ammette nessun tipo.** Non c'è un elenco di riserva scritto nel codice: in dubbio si rifiuta.

---

### Quando un documento nasce da un altro

Gli indirizzi si copiano, per esempio dal preventivo all'ordine o dall'offerta al contratto, filtrando sugli stessi ammessi. Le righe generate
passano questo controllo per costruzione.

---

### Codici errore

* `E_TIPO_INDIRIZZO` — il tipo non è ammesso per il documento, non esiste o manca. Il contesto porta il documento e i tipi ammessi.

---

### Note di migrazione

* 2026-10-20 — l'ambito è il codice della sorgente del documento, non più un nome suo.
* 2026-07-11 — un solo guard per tutti i documenti, con gli ammessi letti solo dalla configurazione.

---

{% include-markdown "signature-core.md" %}
