## 📘 Documentazione Concettuale – Funzione `script.fn_get_ruolo_emittenti_sr_ids`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti del ruolo, da cui si leggono le aziende
>
> Approfondimento funzioni:
>
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'azienda di un conto
> * [script.fn_scope_ruolo_perimetro](/dbzero/script/funzioni/fn_scope_ruolo_perimetro) — il confronto col perimetro di chi guarda
> * [script.fn_ruolo_in_perimetro](/dbzero/script/funzioni/fn_ruolo_in_perimetro) — la domanda completa su un ruolo
> * [anagrafiche.fn_crea_cliente](/dbzero/anagrafiche/funzioni/fn_crea_cliente) — la creazione del cliente, che la chiede per il ruolo già presente
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — il soggetto e i suoi ruoli

---

### 🎯 Scopo Principale

Dice con quali aziende un soggetto-ruolo ha un billing account. L'elenco è vuoto se non ne ha nessuno.

Un'azienda è nominata col suo soggetto-ruolo di emittente, non con l'id dell'emittente fiscale: chi confronta l'elenco
deve usare un perimetro nella stessa moneta.

---

### ⭐ È un fatto, non un permesso

Risponde con **tutte** le aziende del ruolo, anche quelle che chi chiede non vede. Per questo gira coi diritti del
proprietario: letti con gli occhi di chi chiede, i conti direbbero «le aziende che vedo io», e la policy dei conti
si rieseguirebbe per ogni riga.

Il permesso lo decide chi la chiama, confrontando l'elenco col perimetro. ⛔ Il risultato non si mostra a un operatore così
com'è: direbbe con quali altre aziende lavora un cliente.

⚠️ Vale finché la row security dei conti non è forzata anche sul proprietario.

---

{% include-markdown "signature-core.md" %}
