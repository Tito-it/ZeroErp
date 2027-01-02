## 📘 Documentazione Concettuale – Tabella `vendite.fatture_sdi_eventi`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_sdi](/dbzero/vendite/tabelle/fatture_sdi) — i tentativi di invio, con lo stato corrente
> * [config.stati_sdi](/dbzero/config/tabelle/stati_sdi) — gli stati di un tentativo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — partita, inviata, e i tentativi di invio

---

### 🎯 Scopo Principale

La **cronologia degli eventi** di un tentativo di invio allo SDI: cambi di stato, notifiche, errori di trasporto, contenuti ricevuti.

Oggi è **vuota per costruzione**: nessuna funzione del database e nessun servizio la scrive, perché l'integrazione che riceve gli esiti dello
SDI non c'è ancora.

---

### Che cosa racconterà una riga

* Ogni evento è di **un tentativo**, non della fattura.
* Lo stato è facoltativo: un evento può essere solo tecnico o informativo.
* L'origine distingue ciò che arriva dallo SDI da ciò che annota il sistema.
* Il codice dell'evento serve a riconoscere la codifica di chi lo manda; il contenuto esteso sta nei metadati.

---

### ⛔ Lo stato del tentativo non si legge da qui

Lo stato corrente sta su `vendite.fatture_sdi`, ed è da lì che si risponde a «la fattura è partita» e «la fattura è inviata».

---

### ⚠️ Un evento trattiene il suo tentativo

La chiave verso il tentativo non cancella a cascata: un tentativo che ha eventi non si toglie finché ci sono loro. Per questo chi cancella un
tentativo ancora da inviare, cioè il recupero dei numeri e l'apertura di una correzione, toglie prima i suoi eventi.

---

### ⚠️ Che cosa oggi non copre

* **È una cronologia per intenzione, non per vincolo**: niente impedisce di modificare o cancellare un evento scritto.

---

{% include-markdown "signature-core.md" %}
