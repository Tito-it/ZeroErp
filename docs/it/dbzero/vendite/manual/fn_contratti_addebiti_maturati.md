## 📘 Documentazione Concettuale – Funzione `vendite.fn_contratti_addebiti_maturati`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento viste:
>
> * [vendite.vw_dash_fatturazione_contratti](/dbzero/vendite/views/vw_dash_fatturazione_contratti) — la dashboard che la legge
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — la sede della regola
> * [vendite.fn_list_contratti_da_pushare](/dbzero/vendite/funzioni/fn_list_contratti_da_pushare) — il giro che manda gli addebiti in commessa
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — come un contratto si addebita, per chi non sviluppa

---

### 🎯 Scopo Principale

Gli addebiti maturati dei contratti a questo giro e non ancora in commessa, con quelli che non possono partire e il motivo. È una proiezione di
`vendite.fn_contratti_addebiti_maturati_con_provenienza`: le stesse righe, senza le colonne che dicono da dove viene il prezzo.

---

### ⭐ La regola non sta qui

Che cosa si addebita, quando, a che prezzo, come si storna e che cosa si scarta lo dice per intero la pagina della funzione sorella. Questa resta per chi legge la forma più corta,
la dashboard della fatturazione dei contratti e le viste a valle: contano gli addebiti pronti e quelli fermi, e non hanno bisogno della provenienza.

Così il conteggio a video e ciò che parte davvero vengono dalla stessa regola.

---

### ⚠️ Che cosa oggi non copre

* Eredita i limiti della funzione sorella. Il più importante: un'una tantum di un contratto finito o cessato prima del giro **non compare**, nemmeno fra gli scartati, e quindi la
  dashboard non la mostra (OC-3).

---

### Codici errore

Gli stessi della funzione sorella, che la nomina in entrambi i casi come origine dell'errore: `E_PUSH_SORGENTE_ID_INVALIDO` ed `E_CONFIG_MANCANTE`.

---

### Test

* `db/pgtap/vendite/test-vw-dash-contratti-giudizio-v1.sql` e `test-vw-dash-backlog-v1.sql` — gli addebiti e gli scartati nella dashboard.
* `db/pgtap/vendite/test-provenienza-prezzo-push-v1.sql` — la proiezione dice le stesse righe della funzione sorella.
* `db/pgtap/vendite/test-listino-kit-e-periodicita-v1.sql` — quote fisse e kit del listino.

---

### Note di migrazione

* 2026-10-31 — nasce estraendo la regola dal giro del push, perché la dashboard non ne scrivesse una copia (brief-db-contratto-righe-periodiche-in-commessa). La regola è poi passata
  alla funzione sorella, quando il push ha avuto bisogno anche della provenienza del prezzo.

---

{% include-markdown "signature-core.md" %}
