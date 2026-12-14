## 📘 Documentazione Concettuale – Tabella `pagamenti.vendite_contabili_lotti`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto di fatturazione, un lato del legame
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta contabile, l'altro lato, e il perimetro da cui la riga eredita la visibilità
> * [pagamenti.sistemazioni](/dbzero/pagamenti/tabelle/sistemazioni) — il registro che dice se una distinta è nata da una sistemazione
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che scrive il legame quando riceve un lotto
> * [vendite.fn_sync_contabili_fondo_fattura](/dbzero/vendite/funzioni/fn_sync_contabili_fondo_fattura) — la distinta del fondo, legata al lotto della fattura figlia
> * [pagamenti.trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione) — il guard che tiene fuori le distinte di sistemazione
> * [pagamenti.trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente) — il guard che tiene il lotto e la distinta nella stessa azienda

---

### 🎯 Scopo Principale

Tabella ponte fra i lotti di fatturazione (`vendite.fatturazione_lotti`) e le distinte contabili vendite (`pagamenti.vendite_contabili`): dice quali distinte sono state generate da un giro di emissione.

La coppia lotto–distinta è unica: lo stesso legame non si scrive due volte. Lo scrive
`fn_get_or_create_vendite_contabile` quando la chiamano con un lotto (oggi il sync del fondo
fattura), e la stessa funzione lo usa per ritrovare la distinta già aperta di quel lotto
invece di crearne un'altra.

🔐 L'applicazione **legge soltanto** la tabella: il legame lo scrivono solo funzioni del
proprietario.

---

### ⛔ Una distinta nata da una sistemazione non entra in un lotto

Un lotto raccoglie le fatture prodotte in un giro di emissione; una distinta di sistemazione
(rimborso o compensazione) registra una decisione presa su documenti **già emessi**, e non
appartiene a nessun giro. Il divieto lo tiene
[trgfn_vendite_contabili_lotti_guard_sistemazione](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_sistemazione),
che chiede al registro delle sistemazioni se dietro la distinta c'è un atto.

---

### 🔒 Chi la vede: chi vede la distinta

La policy di perimetro risale dalla **distinta** (`contabile_id`) all'emittente, e non nomina
il lotto. Il legame è un satellite della distinta: non è mai più chiuso della sua testata, e un
operatore non può appendere un legame alla distinta di un'altra azienda. Senza veste
applicativa la tabella non mostra niente (fail-closed).

---

### ⛔ Lotto e distinta sono della stessa azienda

Il legame dice che gli incassi della distinta vengono da quel lotto, e fra due aziende non è
vero. Chi scrive il legame è il proprietario, che la row security non filtra, e la chiave
esterna verso il lotto non guarda l'azienda: il confronto lo fa
[trgfn_vendite_contabili_lotti_guard_emittente](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_lotti_guard_emittente),
alla nascita del legame e quando ne cambia la distinta o il lotto.

---

### Codici errore

* `E_CONTABILE_SISTEMAZIONE_CON_LOTTO` — si lega a un lotto una distinta nata da una
  sistemazione (lo solleva il guard).
* `E_CONTABILE_LOTTO_ALTRA_AZIENDA` — il lotto e la distinta sono di due aziende diverse
  (tecnico).

---

### Test

* `db/pgtap/rls/test-rls-vendite-contabili-lotti.sql` — la policy risale dalla distinta e non
  dal lotto, ciascun operatore vede solo i legami delle proprie distinte (anche interne), il
  satellite non è più chiuso della testata, la scrittura sulla distinta altrui è negata, e
  senza veste è fail-closed.
* `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql` — il test 9: la distinta di una
  sistemazione non si aggancia a un lotto.
* `db/pgtap/pagamenti/test-fn-get-or-create-vendite-contabile.sql` — il legame scritto e
  riusato dalla funzione che crea le distinte.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — il legame col lotto di un'altra azienda
  rifiutato.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — la tabella in sola lettura per
  l'applicazione.

---

### Note di migrazione

* 2026-08-22 — il divieto, prima riservato alle testate con `compensazione_id` valorizzato,
  passa a tutte le distinte nate da una sistemazione: la colonna `compensazione_id` di
  `vendite_contabili` non esiste più, e il legame lo porta l'atto.
* 2026-09-10 — la tabella entra nel perimetro emittente con la sua policy, che risale dalla
  distinta.
* 2026-09-15 — le distinte interne smettono di essere visibili a tutti: anche il loro legame
  col lotto lo vede solo il loro emittente.
* 2026-12-14 — l'applicazione perde la scrittura diretta della tabella, e nasce il guard che
  tiene il lotto e la distinta nella stessa azienda.

---

{% include-markdown "signature-core.md" %}
