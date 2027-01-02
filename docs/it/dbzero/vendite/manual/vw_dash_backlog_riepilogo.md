## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_backlog_riepilogo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.motivi_fermo](/dbzero/config/tabelle/motivi_fermo) — la classe di ogni motivo
>
> Approfondimento viste:
>
> * [vendite.vw_dash_backlog_documenti](/dbzero/vendite/views/vw_dash_backlog_documenti) — i documenti che conta
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — la lente del backlog

---

### 🎯 Scopo Principale

I contatori in testa alla pagina del backlog: per ogni classe e per ogni area, quanti documenti sono fermi, quanto valgono, quante unità e da quanti
giorni aspetta il più vecchio.

Le classi sono tre: da recuperare, da sollecitare al cliente, anomalie. I fermi fisiologici sono già fuori dalla lista dei documenti.

---

### ⚠️ Qui il valore che manca è zero

Nell'elenco dei documenti un'area senza misura in euro ha il valore vuoto. Nei contatori la somma diventa **zero**: per offerte, contratti e resi
vuol dire «non si misura», non «non vale niente».

Regole di classe, perimetro e visibilità sono quelle dell'elenco.

---

### Test

* `db/pgtap/vendite/test-vw-dash-backlog-v1.sql` — i contatori contro l'elenco.

---

{% include-markdown "signature-core.md" %}
