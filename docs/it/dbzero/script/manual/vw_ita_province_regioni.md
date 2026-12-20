## 📘 Documentazione Concettuale – Vista `script.vw_ita_province_regioni`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.province](/dbzero/config/tabelle/province) — la provincia, e la sua provincia accisa
> * [config.regioni](/dbzero/config/tabelle/regioni) — la regione, col codice ISTAT e il Mezzogiorno
> * [config.stati](/dbzero/config/tabelle/stati) — lo stato della regione
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la gerarchia geografica

---

### 🎯 Scopo Principale

Le province con la loro regione e il loro stato, insieme ai dati italiani che stanno nel campo
`extra_country`: i codici ISTAT di provincia, regione e stato, il codice catastale dello stato,
il segno del Mezzogiorno e la provincia accisa.

---

### I dati italiani si leggono da `extra_country`

* Il codice ISTAT della provincia esce su tre cifre, quello della regione su due, con gli zeri in
  testa.
* Il Mezzogiorno è un carattere, come lo scrive la regione.
* La provincia accisa è un'altra provincia, indicata per id nel campo `extra_country` della
  provincia; quando manca, le colonne dell'accisa sono vuote.

Si vedono solo le province che hanno una regione, e le regioni che hanno uno stato.

---

### ⚠️ Che cosa oggi non copre

* **Oggi nessuno la usa**: nessuna vista, funzione, pgTAP, né il backend o il frontend la leggono.

---

{% include-markdown "signature-core.md" %}
