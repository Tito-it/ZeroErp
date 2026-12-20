## 📘 Documentazione Concettuale – Funzione `script.fn_check_famiglia_documento_disattivabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.famiglie_documento](/dbzero/vendite/tabelle/famiglie_documento) — la riga che si vuole spegnere
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — i registri accesi sulla famiglia, primo motivo
>
> Approfondimento viste:
>
> * [vendite.vw_famiglie_documento_lista](/dbzero/vendite/views/vw_famiglie_documento_lista) — l'elenco, che spegne il cestino e dice perché
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_famiglie_documento_guard_disattivazione](/dbzero/vendite/funzioni/trgfn_famiglie_documento_guard_disattivazione) — il guard, che la chiama e solleva il primo motivo
> * [config.fn_sorgente_tabella](/dbzero/config/funzioni/fn_sorgente_tabella) — dice in quale tabella vivono i documenti della famiglia
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — il presidio che questa funzione difende
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — conta gli stessi documenti con lo stesso predicato
> * [script.fn_check_famiglia_documento_struttura_modificabile](/dbzero/script/funzioni/fn_check_famiglia_documento_struttura_modificabile) — l'altro divieto sulla stessa riga
>
> Guide:
>
> * [Numerazione dei documenti e codici](/guide/numerazione-documenti-e-codici) — famiglie, registri e contatori
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — la sorgente che dichiara la tabella del documento

---

### 🎯 Scopo Principale

Dice perché una famiglia di documento non si può spegnere; se si può, risponde con un elenco vuoto.

La stessa risposta serve a due lettori: l'**elenco delle famiglie**, che tiene spento il cestino e mostra il motivo, e il
**guard** sulla tabella, che rifiuta lo spegnimento col primo motivo. Così il pulsante spento e il rifiuto non possono
dire due cose diverse.

---

### ⛔ Che cosa si difende: non un catalogo, un presidio

Spegnere una famiglia sembra nascondere una voce da un elenco. Non è così.

Il controllo che risponde «questo cliente ha già documenti presso questo emittente?»
(`anagrafiche.fn_ba_ha_storia_emittente` e la sua gemella) scorre solo le famiglie **attive**. Una famiglia spenta esce
dal giro, e da quel momento i suoi documenti smettono di trattenere il billing account presso l'emittente che li ha
numerati.

⚠️ Nessun errore e nessuna riga di diario: il controllo guarda semplicemente in un posto in meno. È il difetto peggiore,
perché non si vede.

---

### ⭐ Due motivi, e il rimediabile va per primo

| Ordine | Motivo | Quando | Si può rimediare? |
| --- | --- | --- | --- |
| 1 | `HA_REGISTRI_ATTIVI` | esiste un registro **acceso** su questa famiglia | sì: si spengono i registri |
| 2 | `HA_DOCUMENTI_NUMERATI` | esiste un documento della famiglia che **porta un numero** | no: quei numeri sono usciti |

Il guard solleva il primo motivo: all'operatore va detta per prima la cosa su cui può fare qualcosa.

⚠️ Il primo motivo guarda i registri accesi, non la loro esistenza: un registro spento non numera più niente, e tenerlo
in conto vieterebbe per sempre di spegnere una famiglia già ritirata.

Il secondo motivo usa lo stesso predicato del presidio: non basta che il documento esista, deve avere un numero non
vuoto, cioè aver consumato il contatore.

---

### ⭐ La tabella dei documenti la dichiara la sorgente

Le tabelle dei documenti non sono scritte dentro la funzione: per la famiglia si chiede alla sorgente con lo stesso
codice interno quale sia la sua tabella (`config.fn_sorgente_tabella`), e la colonna del numero si legge dalla famiglia.
Il conteggio si compone dinamicamente su quella tabella.

* Una famiglia nuova entra nel controllo il giorno in cui nasce, senza che nessuno debba ricordarsi di aggiungerla.
* Una sorgente che non dichiara una tabella non conta niente: il secondo motivo non si presenta e la check risponde,
  non esplode.

---

### ⚠️ Gira coi privilegi del proprietario, e qui è obbligatorio

Le tabelle dei documenti hanno la RLS per emittente. Un conteggio fatto coi privilegi di chi chiama tornerebbe zero
all'operatore che non vede quei documenti, e zero qui significa «si può spegnere»: sarebbe un via libera che non
fallisce mai. Per questo la funzione è `SECURITY DEFINER`, come `anagrafiche.fn_get_storia_emittente_ba` che conta gli
stessi documenti per lo stesso genere di presidio.

La gemella sulla struttura invece gira coi privilegi di chi chiama, e non è un'incoerenza: legge solo tabelle senza RLS.

---

### Che cosa porta ogni motivo

* Il **codice** è riusato, non coniato: `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` per i registri ed
  `E_ATTIVO_BLOCK_CHILDREN_EXIST` per i documenti, gli stessi del guard generico di disattivazione, con la stessa frase.
* La **reason_key** sta sotto `amministrazione.famiglie_documento.disattiva_blocco`.
* Non ci sono **valori**: le frasi dei due codici non hanno segnaposti.
* Il **dettaglio** porta la famiglia, il suo codice interno, quanti registri o documenti trattengono e, per i documenti,
  la tabella; il guard lo porta nel contesto del registro errori.

La check non scrive niente e non solleva errori di dominio: il rifiuto è del guard.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — identificativo assente o non positivo, oppure famiglia inesistente: «si può
  spegnere» su una riga che non esiste sarebbe una frase senza senso, quindi qui si solleva invece di rispondere vuoto.
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE`, `E_ATTIVO_BLOCK_CHILDREN_EXIST` — non li solleva: sono i codici che porta nei motivi.

---

### Test

* `test-famiglie-documento-crud-v1.sql` — una famiglia con registri accesi non si spegne, una senza figli sì, e
  riaccendere è sempre lecito.
* `test-bersaglio-guard-attivo-v1.sql` — i motivi non portano valori, perché le frasi dei due codici non ne hanno.

---

### Note di migrazione

* 2026-09-01 — nasce col CRUD dei registri di numerazione, quando le famiglie diventano modificabili dall'interfaccia.
* 2026-10-20 — la tabella dei documenti si legge dalla sorgente della famiglia e non più da colonne della famiglia, che
  sono state ritirate.

---

{% include-markdown "signature-core.md" %}
