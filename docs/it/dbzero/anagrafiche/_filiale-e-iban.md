### 🏦 La filiale, il suo sportello e l'IBAN dei suoi conti

> **Ultimo aggiornamento**: 12 dicembre 2026

Una filiale (`anagrafiche.bank_branches`) è uno sportello di una banca: il codice della banca e il codice della
filiale (in Italia l'ABI e il CAB), sotto il ruolo `BANK_B` del soggetto che è la banca. Ogni conto del registro
(`anagrafiche.conti_bancari`) nomina la sua filiale. Due regole tengono insieme questi dati: lo sportello esiste
una volta nel paese, e l'IBAN di un conto porta i codici della sua filiale. Ognuna si può rompere da più lati, e
ogni lato ha il suo guard; la regola, però, sta in una funzione sola, che tutti i lati chiamano.

#### La forma di confronto

Codice della banca, codice della filiale e BIC si scrivono in una forma sola: senza spazi, trattini o altri
separatori, in maiuscolo, e un campo vuoto è `NULL`. Gli zeri in testa restano: sono parte del codice. È la forma di
`script.fn_normalizza_codice_bancario`, la stessa dell'IBAN e del BIC del conto.

La applica `anagrafiche.trgfn_bank_branches_normalize`, in fase `a01`, a ogni nascita e a ogni modifica della
filiale, prima di chiunque la giudichi: il formato dei codici (`chk_bank_branches_codici_fmt`, da 1 a 16 lettere o
cifre), quello del BIC (`check_bank_branches_bic_swift_fmt`), l'unicità dello sportello e la coerenza con gli IBAN
leggono il valore già normalizzato. Così un codice scritto «03069-» e lo stesso scritto «03069» sono un codice
solo. Le funzioni di confronto ricevono i valori già in questa forma e non la ricalcolano.

#### ⭐ Lo sportello esiste una volta nel paese

Due filiali con lo stesso codice della banca e lo stesso codice della filiale, nel **paese del soggetto della
banca** (`soggetti.stato_id`), sono lo stesso sportello: la seconda è rifiutata con `E_FILIALE_DUPLICATA`. In due
paesi diversi gli stessi codici sono due sportelli, perché ogni paese ha la sua numerazione. Il vincolo unico della
tabella (`uq_bank_branches_soggetto_ruolo_bank_branch_code`) dice di meno: vale dentro la stessa banca, e non
vedrebbe lo stesso sportello registrato sotto due soggetti.

La domanda «c'è già una filiale con questi codici in questo paese?» la fa `anagrafiche.fn_filiale_stessi_codici`,
che risponde con la filiale che li ha (la minore, se fossero più d'una), escludendo quella che si sta scrivendo.
La regola si può rompere da due lati, e ognuno ha il suo guard, in fase `a12`:

* **dalla filiale** (`anagrafiche.trgfn_bank_branches_guard_unica_per_paese`): quando nasce, e quando cambiano i
  suoi codici o la banca a cui appartiene. Il campo dell'errore è `branch_code`;
* **dal soggetto della banca** (`anagrafiche.trgfn_soggetti_guard_filiali_unica_per_paese`): quando cambia il suo
  stato, ogni filiale dei suoi ruoli deve restare unica nel paese nuovo. Il campo dell'errore è `stato_id`.

Due scritture concorrenti dello stesso sportello nello stesso paese si mettono in fila: entrambi i guard prendono,
prima di guardare, un lucchetto di transazione sulla terna paese, codice della banca, codice della filiale. La
seconda aspetta la prima, e dopo il suo COMMIT la vede.

#### ⭐ L'IBAN porta i codici della sua filiale

Dove l'IBAN contiene il codice della banca e quello dello sportello, sono quelli della filiale del conto. In quali
posizioni stanno lo dichiara lo stato dell'IBAN, trovato dalle sue prime due lettere, in `config.stati`
(`iban_pos_banca`, `iban_len_banca`, `iban_pos_filiale`, `iban_len_filiale`: tutte e quattro o nessuna). Oggi le
dichiarano l'Italia e San Marino; un paese si aggiunge con la sua riga, senza toccare i guard.

La domanda la fa `anagrafiche.fn_iban_coerente_con_filiale`: dati l'IBAN e i due codici, risponde vero se l'IBAN li
porta nelle posizioni dichiarate. Risponde vero anche quando lo stato dell'IBAN non dichiara le posizioni, o non è
censito: lì il confronto non si fa. Il paese che conta è quello dell'IBAN, non quello del soggetto della banca.

Anche questa regola si rompe da due lati, ciascuno col suo guard in fase `a12`:

* **dal conto** (`anagrafiche.trgfn_conti_bancari_guard_iban_filiale`): quando il conto nasce, e quando cambia la
  sua filiale (l'IBAN non cambia: ha il suo lucchetto). Rifiuto `E_CONTO_IBAN_FILIALE_INCOERENTE`, col campo
  `bank_branch_id`: a sbagliare, di solito, è la filiale scelta;
* **dalla filiale** (`anagrafiche.trgfn_bank_branches_guard_iban_conti`): quando cambiano il codice della banca o
  quello della filiale, ogni conto che ci sta deve continuare a portarli. Rifiuto
  `E_FILIALE_CODICI_CONTI_INCOERENTI`, col campo `bank_code`. Conta ogni conto della filiale, anche spento o
  ritirato: l'IBAN resta quello.

Una filiale sbagliata su un conto si corregge spostando il conto sulla filiale giusta; i codici di una filiale si
correggono solo se gli IBAN dei suoi conti li portano già.

#### Chi giudica che cosa

| Si scrive | Che cosa cambia | Guard | Codice |
| --- | --- | --- | --- |
| una filiale | nasce, codici, banca | `trgfn_bank_branches_guard_unica_per_paese` | `E_FILIALE_DUPLICATA` |
| una filiale | codici | `trgfn_bank_branches_guard_iban_conti` | `E_FILIALE_CODICI_CONTI_INCOERENTI` |
| un soggetto | stato | `trgfn_soggetti_guard_filiali_unica_per_paese` | `E_FILIALE_DUPLICATA` |
| un conto | nasce, filiale | `trgfn_conti_bancari_guard_iban_filiale` | `E_CONTO_IBAN_FILIALE_INCOERENTE` |

Tutti girano dopo le normalizzazioni (`a01`) della loro tabella, e una riga mancante (un ruolo o una filiale che
non esistono) la lasciano alla chiave esterna: non parlano al suo posto.

#### ⚠️ Che cosa oggi non copre

* **L'IBAN di uno stato che non dichiara le posizioni** non si confronta con la filiale. Né la cifra di controllo
  dell'IBAN né il BIC della filiale contro quello del conto sono verificati.
* **Il conto e il cambio dei codici in contemporanea.** Il guard del conto legge i codici della filiale senza
  aspettare chi li sta cambiando: un conto scritto su una filiale mentre un'altra transazione, non ancora chiusa,
  ne cambia i codici vede quelli vecchi, e il guard della filiale non vede il conto non ancora confermato. Le due
  scritture passano entrambe, e il conto resta con un IBAN che non porta i codici nuovi. L'unicità dello sportello
  ha il suo lucchetto; questa regola no.
* **La filiale nuova e il cambio di stato della sua banca in contemporanea.** Il lucchetto dello sportello è sulla
  terna col paese: la filiale che nasce prende quello del paese che legge, cioè lo stato vecchio, e il soggetto che
  cambia stato prende quelli del paese nuovo per le sole filiali che vede, già confermate. Le due scritture non si
  incontrano, e la filiale nuova può finire, nel paese nuovo, accanto a uno sportello con gli stessi codici.
