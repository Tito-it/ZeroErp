## 📘 Documentazione Concettuale – Tabella `vendite.area_geografica_fatturazione_comuni`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.area_geografica_fatturazione](/dbzero/vendite/tabelle/area_geografica_fatturazione) — l'area
> * [config.comuni](/dbzero/config/tabelle/comuni) — il comune

---

### 🎯 Scopo Principale

Associa i **comuni** alle aree geografiche di fatturazione.

---

### Un comune può stare in più aree

La stessa coppia di area e comune compare una volta sola, ma niente impedisce che un comune stia in due aree. Chi volesse ricavare l'area da un
comune deve aspettarsi più di una risposta.

L'associazione si può sospendere senza cancellarla. A un'area spenta non si aggiungono comuni.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la legge.** Né le funzioni del database né l'applicazione ricavano un'area dai comuni: compilarla non cambia quali attività entrano in
  un lotto (FA-30).

---

{% include-markdown "signature-core.md" %}
