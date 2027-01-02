## 📘 Documentazione Concettuale – Vista `vendite.vw_dash_aperto_riepilogo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_dash_aperto_documenti](/dbzero/vendite/views/vw_dash_aperto_documenti) — i documenti che conta
> * [vendite.vw_dash_competenza_mensile](/dbzero/vendite/views/vw_dash_competenza_mensile) — «il mese è completo?»
> * [vendite.vw_dash_backlog_riepilogo](/dbzero/vendite/views/vw_dash_backlog_riepilogo) — «che cosa è fermo, e da quanto?»
>
> Guide:
>
> * [Cruscotti fatturazione](/guide/cruscotti-fatturazione) — le tre lenti viste dall'operatore

---

### 🎯 Scopo Principale

Le card della situazione aperta: quanti documenti ci sono nel serbatoio e quanto valgono, per area e per fase. Risponde a «com'è messo, adesso, il lavoro che
deve ancora arrivare in commessa?».

---

### Come si legge

* Le fasi presenti sono **aperto**, **in attesa** e **in corso**. I documenti chiusi sono già fuori dal serbatoio.
* Il valore di offerte e contratti è **vuoto**, non zero: quelle aree si contano e basta, e uno zero direbbe che non valgono niente.
* Non c'è un asse del tempo: il mese e l'anzianità sono delle altre due lenti.

Perimetro e visibilità sono quelli dell'elenco dei documenti: la card e l'elenco che si apre da lei contano le stesse righe.

---

### Test

* `db/pgtap/vendite/test-vw-dash-aperto-v1.sql` — le card contro l'elenco.

---

{% include-markdown "signature-core.md" %}
