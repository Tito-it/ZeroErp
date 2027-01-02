## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_guard_spegnimento_storia`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini](/dbzero/vendite/tabelle/listini) — la tabella su cui è montato
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_ha_storia](/dbzero/vendite/funzioni/fn_listino_ha_storia) — che cosa vuol dire «storia»
> * [vendite.fn_programma_chiusura_versione_listino](/dbzero/vendite/funzioni/fn_programma_chiusura_versione_listino) — il rimedio: la fine della versione
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — come finisce un listino

---

### 🎯 Scopo Principale

Rifiuta lo spegnimento, con l'interruttore «Attivo», di un listino che ha **storia**.

Un listino con storia ha dato prezzi ai documenti, e quei prezzi devono restare riproducibili. Si chiude mettendo la **fine validità** alla versione
in vigore: dal giorno dopo la versione è finita.

---

### ⭐ Perché un guard suo

La regola generica «prima i figli, poi il padre» fermerebbe anche lei questo spegnimento, ma col rimedio «disattivare le righe». Su un listino con
storia quel rimedio **non si può eseguire**: versioni attivate e righe usate non si toccano. Un rifiuto con un rimedio impossibile non aiuta nessuno.
Questo guard nomina il listino e dà il rimedio vero.

---

### Quando scatta

Prima della modifica, solo quando `attivo` passa da acceso a spento. È in fase a05, e quindi parla prima della regola generica, che sta in a10.

Un listino **senza storia** passa di qui, e trova la regola generica.

---

### Codici errore

* `E_LISTINO_CON_STORIA_NON_SPEGNIBILE` — si prova a spegnere un listino con storia. È lo stato del listino a impedire la richiesta, non un dato
  sbagliato.

---

### Test

* `db/pgtap/vendite/test-listino-spegnimento-storia-v1.sql` — la storia nei suoi casi, il rifiuto col codice suo, lo spegnimento del listino senza
  storia.

---

### Note di migrazione

* 2026-10-22 — nasce; prima rispondeva la regola generica dei figli attivi.

---

{% include-markdown "signature-core.md" %}
