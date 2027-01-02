## 📘 Documentazione Concettuale – Tabella `vendite.area_geografica_fatturazione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.area_geografica_fatturazione_comuni](/dbzero/vendite/tabelle/area_geografica_fatturazione_comuni) — i comuni di un'area
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto, che può limitarsi a un'area
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) · [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) — le attività, che portano l'area
>
> Approfondimento funzioni:
>
> * [vendite.fn_select_attivita_fatturabili](/dbzero/vendite/funzioni/fn_select_attivita_fatturabili) — sceglie le attività di un lotto, anche per area

---

### 🎯 Scopo Principale

Le **aree geografiche di fatturazione**: un modo per fatturare a gruppi, scegliendo le attività di una zona.

---

### A che cosa serve un'area

L'area si scrive sull'attività di commessa, passa all'attività fatturabile, e un lotto può prendere solo le attività di un'area. Chi non la usa
la lascia vuota: il lotto prende tutto.

---

### Un'area in uso non si spegne

Finché qualcosa di attivo la cita (un comune, un'attività, un lotto), un'area non si può disattivare. Il codice è univoco e sempre in
maiuscolo. Le modifiche lasciano una versione nello storico.

---

### ⚠️ Che cosa oggi non copre

* **L'area di un'attività non si ricava dal comune.** I comuni associati all'area non li legge nessuno: l'area la dice chi scrive
  l'attività (FA-30).

---

{% include-markdown "signature-core.md" %}
