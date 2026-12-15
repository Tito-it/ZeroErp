## 📘 Documentazione Concettuale – Funzione `script.fn_check_riga_contabile_eliminabile`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga di cui si chiede se si elimina
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, su cui stanno tutti i motivi
> * [pagamenti.vendite_contabili_stati](/dbzero/pagamenti/tabelle/vendite_contabili_stati) — le bandiere `is_final`, `righe_lavorabili` e `is_registrata`
>
> Approfondimento funzioni:
>
> * [script.fn_check_riga_contabile_eliminabile_su_distinta](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta) — la metà che giudica la distinta, sede dei motivi; le liste chiamano quella
> * [pagamenti.trgfn_vendite_contabili_righe_guard_contenuto](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_contenuto) — il guard che la chiama e solleva il primo motivo
> * [pagamenti.fn_elimina_riga_contabile](/dbzero/pagamenti/funzioni/fn_elimina_riga_contabile) — il gesto «togli la riga»
> * [script.fn_check_riga_contabile_lavorabile](/dbzero/script/funzioni/fn_check_riga_contabile_lavorabile) — la check delle altre decisioni sulla riga
> * [script.fn_raise_primo_motivo_se_presente](/dbzero/script/funzioni/fn_raise_primo_motivo_se_presente) — il rubinetto con cui il guard solleva
> * [script.fn_check_ordine_annullabile](/dbzero/script/funzioni/fn_check_ordine_annullabile) — il modello della forma `fn_check_*`
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la riga che si elimina e il contenuto che si ferma
> * [Linee guida SQL](/linee-guida-sql) — il pattern `fn_check_*` (§12.5) e il perimetro una volta per istruzione (§13.2)

---

### 🎯 Scopo Principale

Elenca, in ordine, i motivi che impediscono di **eliminare** una riga contabile, cioè portarla ad
`attivo = false` oppure cancellarla. Risponde `[]` quando si può: la riga sta in una distinta
**`MANUALE` in `BOZZA`**.

Una riga digitata male su una bozza manuale non è un fatto (non è denaro arrivato, è un errore
di battitura) e deve potersi togliere. «Scarta» racconta il contrario (*denaro arrivato, non
nostro*) e **conta nella quadratura**: senza l'eliminazione, un errore di digitazione su una
manuale con totale dichiarato non avrebbe via d'uscita.

---

### ⭐ Una sede sola per il predicato

Il guard **non riscrive** il predicato: la **chiama** e solleva il codice del primo motivo con
`script.fn_raise_primo_motivo_se_presente`. Il backend legge lo stesso elenco, sul dettaglio di
una riga, per spegnere il cestino col perché. Tooltip e rifiuto non possono divergere, perché la
regola sta scritta in un posto solo.

---

### ⭐ Lettura e giudizio in due metà

Questa funzione **legge**: la riga e la sua testata sotto la row security, con i due guard di
chiamata. Poi **delega** i motivi a
[`fn_check_riga_contabile_eliminabile_su_distinta`](/dbzero/script/funzioni/fn_check_riga_contabile_eliminabile_su_distinta),
che li giudica sulla testata.

⛔ **Una lista non la chiama per riga.** Ogni chiamata è un'istruzione a sé, e ricalcolerebbe il
perimetro dell'utente per ogni riga della lista. La lista ha già letto la testata e chiama la
metà su distinta. Il guard e il dettaglio restano qui, perché hanno bisogno della lettura e del
404.

---

### I motivi, nell'ordine in cui li nomina

L'ordine è il **contratto**: il guard solleva il primo, e lo specifico batte il generico.

| # | `reason` | Quando | `codice` | `valori` |
| --- | --- | --- | --- | --- |
| 1a | `DISTINTA_ANNULLATA` | la testata è in uno stato con le righe ferme e non registrato ([`righe_lavorabili` e `is_registrata` false](/dbzero/pagamenti/tabelle/vendite_contabili_stati): oggi `ANNULLATA`), per **ogni** origine | `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` | `(codice distinta)` |
| 1b | `DISTINTA_FINALE` | **in alternativa** alla 1a: la finale registrata (oggi `CHIUSA`), per **ogni** origine | **riuso** `E_RIGA_CONTABILE_DISTINTA_FINALE` | `(codice distinta, chiusa \| annullata)` |
| 2 | `DISTINTA_NON_MANUALE` | l'origine non è `MANUALE` | `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE` | `(codice distinta, arrivata da un file \| prodotta dal sistema)` |
| 3 | `DISTINTA_VALIDATA` | `MANUALE`, non finale, **non in `BOZZA`** | `E_RIGA_CONTABILE_DISTINTA_VALIDATA` | `(codice distinta)` |

> ⭐ **1a e 1b si escludono.** Sotto un'annullata le righe si leggono soltanto, e il rimedio non
> è quello di una chiusa (sotto la registrata si ripensa): un `DISTINTA_FINALE` messo dietro
> aggiungerebbe al `motivi` del contesto un secondo rimedio, e sbagliato. La domanda si fa alle
> bandiere di catalogo e non a `is_final`: `CHIUSA` e `ANNULLATA` sono entrambe finali, entrambe
> con le righe ferme, e le distingue `is_registrata`.

Le `reason_key` sono `pagamenti.righe.elimina_reason.{distinta_annullata, distinta_finale,
distinta_non_manuale, distinta_validata}`: un **debito verso il frontend**, perché senza la voce
nei locales il cestino spento ha il tooltip vuoto.

> ⚠️ **Nessun motivo «riga registrata».** Tutti i motivi stanno sulla testata. Una riga
> registrata (`POSTATA`, `DA_ATTRIBUIRE`) sta sotto la distinta `CHIUSA` che l'ha registrata, da
> cui non si sposta, e la ferma il motivo 1b.
>
> ⚠️ **Il motivo 3 è scritto solo per la manuale.** Su una `GENERATA` «torna in bozza» non è un
> rimedio (la riapertura è della sola manuale), e un tooltip che lo suggerisse manderebbe a fare
> un gesto destinato a fallire: lì parla il motivo 2, e basta. Su una `GENERATA` chiusa l'array
> porta **1 e 2**: il guard solleva il primo, il backend può mostrarli tutti.
>
> ⭐ **Un riuso, due conii.** `E_RIGA_CONTABILE_DISTINTA_FINALE` esiste già per il guard
> d'ingresso con lo stesso messaggio e gli stessi due valori: è la stessa condizione da una porta
> in più, non un accumulo.

---

### ⚠️ `SECURITY INVOKER`, e legge sotto la row security

Legge la riga **e** la sua testata con i diritti di chi chiama. Una riga che **non si legge**
(inesistente, o di un altro) solleva `E_RIGA_CONTABILE_NON_TROVATA` (404), con la **stessa**
risposta per i due casi: la convenzione no-leak di casa. ⛔ Rispondere `[]` sarebbe *«si può
eliminare»* detto di una cosa che non si vede: un fail-open silenzioso.

La riga e la testata non si vedono sempre insieme. La policy della riga la apre per due strade,
l'emittente della distinta **oppure** quello della fattura; la testata si vede solo dalla prima.
Chi vede la riga soltanto dalla fattura non trova la testata, e riceve lo stesso
`E_RIGA_CONTABILE_NON_TROVATA`.

---

### ⚠️ Che cosa oggi non copre

* **Chi vede la riga dalla fattura riceve «riga non trovata».** Il rifiuto è giusto, il codice
  no: quell'operatore la riga la vede, e il cestino e il guard gli rispondono come se non
  esistesse.

---

### Codici errore

| Codice | Classe | Quando |
| --- | --- | --- |
| `E_RIGA_CONTABILE_DISTINTA_ANNULLATA` | `CONFLITTO_STATO` | motivo 1a, lo stesso codice della quinta mossa del guard sulla distinta finale |
| `E_RIGA_CONTABILE_DISTINTA_FINALE` | `CONFLITTO_STATO` | motivo 1b, riusato |
| `E_RIGA_CONTABILE_DISTINTA_NON_MANUALE` | `CONFLITTO_STATO` | motivo 2 |
| `E_RIGA_CONTABILE_DISTINTA_VALIDATA` | `CONFLITTO_STATO` | motivo 3, lo stesso codice della porta 2 del guard del contenuto |
| `E_RIGA_CONTABILE_NON_TROVATA` | `NON_TROVATO` | la riga, o la sua testata, non si legge |
| `E_PAGAMENTI_CHIAMATA_NON_VALIDA` | `TECNICO` | `p_riga_id` nullo o `<= 0`: un chiamante rotto, non un dato dell'operatore |

I primi quattro sono **nominati** nell'array, non sollevati: li solleva il guard.

---

### Il pattern `fn_check_*`

**Funzione pura**: `STABLE`, nessuna scrittura, nessun raise di dominio (salvo i due guard di
chiamata). Ritorna `[]` se l'azione è permessa, altrimenti un array JSONB **ordinato** di
`{codice, reason, reason_key, dettaglio, valori}`: chi solleva prende il **primo**. ⛔ Il
`reason` non porta il prefisso `E_`, riservato ai codici a catalogo.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-eliminazione-v1.sql` — la check su bozza, generata,
  validata e chiusa, l'ordine dei motivi, il guard che solleva il primo, i guard di chiamata, e
  la stessa risposta della metà su distinta.
* `db/pgtap/pagamenti/test-righe-distinta-annullata-congelate-v1.sql` — sotto un'annullata il
  motivo `DISTINTA_ANNULLATA`, e uno solo.

---

### Note di migrazione

* 2026-09-14 — nasce dal primo collaudo in-app della distinta manuale, insieme al guard del
  contenuto (brief-db-riga-manuale-nasce-abbinata-ed-elimina-riga).
* 2026-09-30 — il motivo `DISTINTA_ANNULLATA` e l'alternativa fra 1a e 1b
  (brief-db-righe-distinta-annullata-fuori-dalle-code).
* 2026-10-21 — i motivi passano nella metà su distinta; qui restano la lettura e i guard di
  chiamata.
* 2026-12-14 — revisione pagamenti, giro 2b: la `CHIUSA` perde `righe_lavorabili`, e il motivo
  1a chiede anche che la distinta non sia registrata; la riga registrata non si sposta più fuori
  dalla sua distinta chiusa.

---

{% include-markdown "signature-core.md" %}
