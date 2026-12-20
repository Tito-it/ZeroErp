## 📘 Documentazione Concettuale – Vista `script.vw_stradario_esteso`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario_generale](/dbzero/config/tabelle/stradario_generale) — la via senza località
> * [config.toponomastica](/dbzero/config/tabelle/toponomastica) — il toponimo della via
> * [config.stati](/dbzero/config/tabelle/stati) — lo stato del toponimo
>
> Approfondimento viste:
>
> * [script.vw_indirizzo_completo](/dbzero/script/views/vw_indirizzo_completo) — la vista che la legge
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — stradario e gerarchia geografica

---

### 🎯 Scopo Principale

La via generale con il suo toponimo e lo stato del toponimo, e il nome composto «toponimo nome»
(`indirizzo_generale`).

---

### Un mattone di `vw_indirizzo_completo`

La vista non ha lettori diretti nel backend: la legge `script.vw_indirizzo_completo`, che compone
l'indirizzo intero. Mostra tutte le vie generali, comprese quelle di un toponimo disattivato; lo
stato è vuoto quando il toponimo non ne indica uno.

Il nome composto unisce toponimo e nome della via così come sono scritti: non è la forma
normalizzata (`indirizzo_normalizzato`) che usano le ricerche.

---

{% include-markdown "signature-core.md" %}
