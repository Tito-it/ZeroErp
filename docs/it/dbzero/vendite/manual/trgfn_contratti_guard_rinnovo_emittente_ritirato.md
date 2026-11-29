## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato`

> **Ultimo aggiornamento**: 29 novembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la scadenza `valido_al`
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la data di ritiro dell'azienda
>
> Approfondimento funzioni:
>
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — «ritirata alla data operativa»
> * [vendite.fn_cessa_contratto](/dbzero/vendite/funzioni/fn_cessa_contratto) — accorcia la scadenza: passa
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — che cosa si ferma e che cosa continua dopo il ritiro

---

### 🎯 Scopo Principale

Il contratto di un'azienda **ritirata** arriva alla sua scadenza e fattura, ma **non si rinnova**: allungare
`valido_al`, o toglierla, è respinto. Il rinnovo come contratto nuovo lo ferma già la nascita (il guard del
ritiro su `vendite.contratti`); questo trigger chiude l'altra strada, l'allungamento della scadenza di un
contratto che esiste, che il lucchetto della testata non ferma.

---

### Quando il controllo si fa e quando no

* Scatta solo quando `valido_al` cambia davvero (`BEFORE UPDATE … WHEN (OLD.valido_al IS DISTINCT FROM
  NEW.valido_al)`).
* Accorciare la scadenza passa, e così fissarne una su un contratto aperto: la cessazione
  (`vendite.fn_cessa_contratto`) e la successione (`vendite.fn_chiudi_contratto_per_successione`) la accorciano.
* Un'azienda con un ritiro programmato (data futura) rinnova fino a quel giorno.
* L'azienda si legge da invocante: `anagrafiche.emittenti_fiscali` non ha la row level security.

---

### Codici errore

* `E_CONTRATTO_AZIENDA_RITIRATA_NON_SI_RINNOVA` (conflitto di stato) — VARIADIC il numero del contratto; campo
  `valido_al`, bersaglio sull'azienda.

---

### Test

* `db/pgtap/anagrafiche/test-emittente-ritirato-v1.sql` — la scadenza che si allunga è respinta, quella che si
  accorcia passa (test 19 e 20).

---

### Note di migrazione

* 2026-11-29 — nasce col ritiro dell'azienda (brief-db-revisione-anagrafiche §27.4 D-T12-2b). La prova sullo
  scratch ha mostrato che il lucchetto della testata fuori bozza non ferma l'allungamento.

---

{% include-markdown "signature-core.md" %}
