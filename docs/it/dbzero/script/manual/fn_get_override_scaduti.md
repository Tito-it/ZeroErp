## 📘 Documentazione Concettuale – Funzione `script.fn_get_override_scaduti`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_override_aree](/dbzero/config/tabelle/user_override_aree) — le eccezioni su un'area
> * [config.user_override_azioni](/dbzero/config/tabelle/user_override_azioni) — le eccezioni su un'azione
> * [config.user_override_oggetti](/dbzero/config/tabelle/user_override_oggetti) — le eccezioni su un oggetto
>
> Guide:
>
> * [Architettura dei permessi e delle autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) — override e loro validità

---

### 🎯 Scopo Principale

Elenca le eccezioni ai permessi (override su aree, azioni e oggetti) già scadute, con una descrizione leggibile e i giorni passati dalla scadenza.

---

### Che cosa conta come scaduto

Un override è scaduto quando ha una data di fine e quella data è prima della data operativa. La tolleranza esclude quelli scaduti da meno dei giorni indicati; senza tolleranza escono tutti. Un override senza data di fine non scade mai. L'elenco parte dai più vecchi.

---

### ⚠️ Che cosa oggi non copre

**Nessuno la usa.** Nessun oggetto del database la chiama, nessun processo pianificato la lancia, e il backend e il frontend non la leggono: la prova solo il suo test. Non serve a far valere le scadenze: un override scaduto smette di valere da sé, perché ogni catena dei permessi lo legge solo se è valido alla data operativa, e la storia delle modifiche agli override sta nello storico.

---

### Test

`db/pgtap/script/test-permessi-funzioni-risoluzione.sql`: un override scaduto compare, uno scaduto da poco è escluso dalla tolleranza.

---

{% include-markdown "signature-core.md" %}
