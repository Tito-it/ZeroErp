## 📘 Documentazione Concettuale – Vista `anagrafiche.vw_soggetti_ruoli_stato`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — i ruoli, una riga della vista per ciascuno
> * [anagrafiche.fornitori](/dbzero/anagrafiche/tabelle/fornitori), [anagrafiche.gestori](/dbzero/anagrafiche/tabelle/gestori), [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali), [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers), [anagrafiche.vettori](/dbzero/anagrafiche/tabelle/vettori), [anagrafiche.psp](/dbzero/anagrafiche/tabelle/psp), [anagrafiche.risorse_umane](/dbzero/anagrafiche/tabelle/risorse_umane) — le specializzazioni
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il legame col conto, che la legge
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_conti_legami_guard_ruolo_acceso](/dbzero/anagrafiche/funzioni/trgfn_conti_legami_guard_ruolo_acceso) — il legame col conto nasce su un ruolo acceso
> * [script.fn_e_obsoleto](/dbzero/script/funzioni/fn_e_obsoleto) — il predicato del ritiro
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — i ruoli, le specializzazioni, che cosa vuol dire un ruolo acceso

---

### 🎯 Scopo Principale

Dice, per ogni ruolo, se è **acceso** e se **si sceglie per il nuovo**. Il ruolo non ha un suo `attivo`: la sua
accensione sta nella specializzazione, che è una tabella diversa per ogni tipo. Chi propone un ruolo (un picker) e chi
ne pretende uno acceso (un guard) leggono qui la stessa risposta, senza scrivere ognuno la mappa «tipo di ruolo →
tabella».

---

### Le colonne

| Colonna | Che cosa dice |
| --- | --- |
| `soggetto_ruolo_id`, `soggetto_id`, `tipo_ruolo_id`, `codice_interno` | il ruolo e il suo tipo |
| `specializzazione` | la tabella attesa per il tipo (`anagrafiche.vettori`…), vuota se il tipo non ne ha una con una riga per ruolo |
| `attivo` | l'interruttore della specializzazione; vuoto se la riga manca |
| `obsoleto_dal` | la data di ritiro, dove la specializzazione la ha (l'emittente e il reseller) |
| `acceso` | il tipo non ha specializzazione, oppure la sua riga c'è ed è accesa |
| `ritirato` | la data di ritiro è raggiunta alla data operativa |
| `utilizzabile` | acceso e non ritirato: il ruolo si sceglie per il nuovo |

`acceso`, `ritirato` e `utilizzabile` non sono mai vuoti.

---

### Come decide

* **I ruoli con una specializzazione**: fornitore, gestore, emittente, reseller, vettore, PSP, risorsa umana. La mappa sta nella vista, per `codice_interno`, che non cambia.
* **Il fornitore e il reseller hanno una riga per azienda** sullo stesso ruolo: il ruolo è acceso se una riga lo è. Il
  reseller è ritirato quando lo sono tutte le righe accese (`obsoleto_dal` è la data più lontana fra loro, vuota se una non ha
  ritiro). La vista legge sotto la row level security di chi la interroga: l'operatore vede lo stato del ruolo
  nella sua azienda, e i controlli che devono vederle tutte (lo spegnimento del soggetto, il legame di un ruolo
  col conto) la leggono coi diritti del proprietario.
* **Un ruolo del tipo senza la sua riga** non è acceso: non si sceglie, e chi lo usa lo rifiuterebbe comunque.
* **Il gestore** non ha interruttore: è acceso se la riga c'è.
* **Il cliente e l'istituto di credito** hanno più righe per ruolo (una per billing account, una per filiale): lo
  stato è della riga, non del ruolo. Qui contano come i ruoli senza specializzazione (venditore, distributore,
  processo automatico), che nessun interruttore spegne: accesi.
* **Il soggetto non entra.** Un ruolo nasce su un soggetto acceso, e un soggetto con ruoli non si spegne: l'acceso del
  ruolo dipende solo dalla specializzazione.
* **Che cosa resta fuori.** Lo stato del fornitore che blocca gli ordini dice «si ordina», non «acceso». La validità
  della risorsa umana descrive il rapporto di lavoro, e nessuno la legge per scegliere. Se uno dei due diventerà
  «si sceglie», entra qui e non in chi legge.

È `security_invoker`: `anagrafiche.fornitori` e `anagrafiche.resellers` hanno la row level security, e chi legge vede il
proprio perimetro. L'applicazione ha solo `SELECT`.

---

### Test

* `db/pgtap/anagrafiche/test-ruolo-acceso-v1.sql` — ogni specializzazione con una riga per ruolo è nella vista (dalle
  dipendenze, non dal nome); una riga per ruolo; i casi costruiti: senza specializzazione, cliente, vettore senza
  riga, acceso e spento, gestore, azienda ritirata oggi e col ritiro futuro.

---

{% include-markdown "signature-core.md" %}
