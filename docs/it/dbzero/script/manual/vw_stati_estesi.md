## 📘 Documentazione Concettuale – Vista `script.vw_stati_estesi`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stati](/dbzero/config/tabelle/stati) — le nazioni, di cui la vista è una proiezione

---

### 🎯 Scopo Principale

Proietta le nazioni di `config.stati` portando in colonne proprie tre informazioni che la tabella tiene nel campo `extra_country`: il codice ISTAT, il codice catastale e lo stato d'utilizzo.

Qui «stato» vuol dire paese: la vista non ha a che fare con gli stati dei documenti.

---

### Che cosa aggiunge alla tabella

Le colonne anagrafiche della nazione restano quelle della tabella; le tre estratte dal campo `extra_country` escono come testo, senza tipo, e sono vuote dove la nazione non le ha. Per cambiarle si modifica `extra_country` nella tabella: la vista non ha dati suoi.

---

### ⚠️ Che cosa oggi non copre

* Nessun oggetto del database la legge, e nemmeno il backend o il frontend: chi ha bisogno dei codici ISTAT o catastali di una nazione li legge dalla tabella.

---

{% include-markdown "signature-core.md" %}
