## 📘 Documentazione Concettuale – Funzione `script.fn_list_parameters_for_user`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.parameters](/dbzero/config/tabelle/parameters) — il catalogo, col default e la famiglia
> * [config.parameter_overrides](/dbzero/config/tabelle/parameter_overrides) — gli override, uno per parametro e ambito
>
> Approfondimento funzioni:
>
> * [script.fn_get_parameter_full](/dbzero/script/funzioni/fn_get_parameter_full) — la cascata, a cui la lista chiede il valore risolto
>
> Guide:
>
> * [Configurazione e gestione parametri](/guide/configurazione-e-gestione-parametri) — le due famiglie e la cascata

---

### 🎯 Scopo Principale

Restituisce tutti i parametri del catalogo, uno per riga, con il default, l'override di ciascun livello mostrato, il valore risolto e la famiglia del parametro, per l'utente, i gruppi, l'azienda e la categoria cliente passati.

È la lista della UI di gestione dei parametri: mostra a colpo d'occhio il valore effettivo di ogni parametro e da quale livello viene, con gli id che servono al backend per togliere un override.

---

### Una riga per parametro, per costruzione del modello

Per ogni livello mostrato (azienda, gruppo, utente, categoria cliente) la lista legge l'override di quel livello. Una riga per parametro la garantiscono i vincoli, non la query: ogni override ha esattamente un ambito, e ce n'è al più uno per parametro e ambito. Per il gruppo, dove l'utente può stare in più gruppi, la lista prende l'override con l'id più basso, lo stesso criterio della cascata; per questo il gruppo non espone un id d'override. Contano solo gli override accesi.

Il livello «funzione» della cascata non è mostrato: è un ambito di chi chiede, non si gestisce dalla UI. Un ambito non passato lascia vuote le colonne del suo livello.

---

### ⭐ Il valore risolto non ricopia la cascata

Il valore risolto lo chiede a `script.fn_get_parameter_full`, con gli stessi ambiti e senza la funzione: quello che la UI mostra è per costruzione il valore che il sistema usa.

---

### La famiglia decide che cosa offre la UI

La lista dice per ogni parametro se ammette override (`ammette_override`). Dove non li ammette, la UI non offre l'override: i livelli sono vuoti e il valore risolto è il default, perché i guard sugli override impediscono che ne esista uno.

Dice anche se il parametro è una soglia di autorizzazione (`soglia_autorizzazione`): lì l'override, di
qualunque ambito, lo scrive solo un super admin, e la UI non lo offre agli altri.

---

### Quanti hanno un valore loro

A chi amministra la lista dice anche per quanti utenti (`utenti_personalizzati`) e per quante categorie
cliente (`categorie_personalizzate`) il parametro ha un override acceso. Il conteggio è del parametro:
non cambia con l'utente o la categoria passati.

Sono vuote quando il conteggio è zero, e sempre per chi non è super admin. Conta chi è in sessione, non
l'utente passato, che può essere un altro. Quanti hanno un'eccezione è la stessa informazione, in numero,
dell'elenco dei nomi, che il backend riserva a chi amministra.

---

### Chi la usa

Il backend, per la vista di gestione dei parametri.

---

### Test

* `db/pgtap/script/test-fn-list-parameters-for-user.sql` — la firma, i livelli, il valore risolto uguale a quello della cascata, una riga per parametro.
* `db/pgtap/script/test-fn-list-parameters-personalizzati-v1.sql` — i due conteggi, chi li legge, e le colonne della lista delle impostazioni.
* `db/pgtap/config/test-parameters-ammette-override-v1.sql` — la famiglia esposta dalla lista.
* `db/pgtap/config/test-parameter-overrides-guard-soglia-v1.sql` — la soglia esposta dalla lista.

---

### Note di migrazione

* 2026-04-03 — nasce, con i livelli azienda, gruppo e utente; il 2026-04-06 entra l'id dell'override d'azienda.
* 2026-05-19 — entra il livello categoria cliente.
* 2026-10-07 — ogni livello legge solo il suo ambito, e il valore risolto passa alla cascata invece di ricopiarla. Prima un override misto compariva come personale, con un id che la cancellazione rifiutava, e duplicava la riga.
* 2026-10-25 — entra la famiglia del parametro.
* 2026-11-09 — esce il livello sessione della cascata; colonne e firma non cambiano.
* 2026-12-25 — entra `soglia_autorizzazione`, in coda alle colonne.
* 2026-12-26 — entrano `utenti_personalizzati` e `categorie_personalizzate`, in coda alle colonne.

---

{% include-markdown "signature-core.md" %}
