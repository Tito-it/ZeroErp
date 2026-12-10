## 📘 Documentazione Concettuale – Tabella `magazzino.ubicazioni`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — di chi è l'ubicazione
> * [config.tipi_ubicazione](/dbzero/config/tabelle/tipi_ubicazione) — il tipo di posizione
>
> Approfondimento viste:
>
> * [magazzino.vw_giacenza_ubicazione](/dbzero/magazzino/views/vw_giacenza_ubicazione) — che cosa c'è in ogni posizione
>
> Approfondimento funzioni:
>
> * [magazzino.trgfn_ubicazioni_guard_parent](/dbzero/magazzino/funzioni/trgfn_ubicazioni_guard_parent) — il padre nello stesso magazzino, niente cicli

---

### 🎯 Scopo Principale

**Le posizioni dentro un magazzino**: dove fisicamente sta la merce. La posizione è
descritta da coordinate progressive — `area`, `corsia`, `scaffale` e seguenti — e il **tipo**
viene da `config.tipi_ubicazione` (`PICK`, `STORAGE`, `STAGING`, `BUFFER`, `IN_TRANSIT`,
`DAMAGED`). `parent_id` rende le ubicazioni gerarchiche: un'area contiene corsie, che
contengono scaffali.

`tipo_id` è obbligatorio, `parent_id` no (le ubicazioni di primo livello non hanno padre).
Il codice è unico dentro il magazzino e si salva in maiuscolo, senza spazi ai bordi, come
ogni codice dell'operatore. A differenza del codice del magazzino, si può cambiare: i
movimenti nominano l'ubicazione per id.

---

### La gerarchia vive dentro un magazzino

Il padre di un'ubicazione è **dello stesso magazzino**, e la catena dei padri non torna mai
su sé stessa: lo fa rispettare
[trgfn_ubicazioni_guard_parent](/dbzero/magazzino/funzioni/trgfn_ubicazioni_guard_parent).
Le query ricorsive possono contare sull'assenza di cicli. Il picker del drawer propone solo le
ubicazioni del magazzino: rispecchia la regola, non la sostituisce.

**`magazzino_id` non si cambia** dopo la creazione (lock delle colonne): un'ubicazione è una
posizione *dentro* un magazzino, e le figlie e i movimenti registrati la nominano insieme a
lui. Per spostarla se ne crea una nel magazzino giusto, e quella vecchia si disattiva se
nessuna riga la nomina, altrimenti si ritira.

---

### Una posizione per movimento

Un movimento del registro porta **una** ubicazione (`movimenti.ubicazione_id`): uno
spostamento fra due posizioni dello stesso magazzino è una coppia di righe, un'uscita
dall'una e un'entrata nell'altra, e
[vw_giacenza_ubicazione](/dbzero/magazzino/views/vw_giacenza_ubicazione) mostra che cosa c'è
in ciascuna. Che l'ubicazione appartenga al magazzino della riga lo controlla la primitiva di
scrittura. Un asset non porta la propria ubicazione: dove si trova lo dice il registro.

Un'ubicazione nominata da movimenti, attese, righe di inventario, di rettifica o di
trasferimento (in partenza o in arrivo), prelievi (come ubicazione o come arrivo) o rientri,
o che ha figlie attive, non si spegne. Per le figlie contano solo quelle attive; per tutte le
altre conta ogni riga, a qualunque stato.

---

### Uno scaffale tolto si ritira

Un'ubicazione che ha ospitato merce non si spegne più: si **ritira**, con `obsoleto_dal`. Le regole
sono quelle del [magazzino](/dbzero/magazzino/tabelle/magazzini), viste su quella sola posizione:
saldo zero, nessun documento aperto che la nomini, data non futura. In più:

* non deve contenere ubicazioni ancora in uso: prima i ripiani, poi lo scaffale;
* torna in uso, togliendo la data, solo se quella che la contiene è in uso.

Ritirare il **magazzino** non chiede di ritirare prima le sue ubicazioni.

---

### Chi può vedere e scrivere

Un'ubicazione appartiene all'emittente del suo magazzino (`rls_ubicazioni_ef_whitelist`, via
magazzino). Meccanismo comune: [Linee guida SQL — sezione 10 RLS](/linee-guida-sql#10-row-level-security-rls).

---

### Chi scrive

L'applicazione legge questa tabella e non la scrive: ogni scrittura passa da un **verbo**, che controlla il livello dell'operatore e il perimetro prima di scrivere. Nasce con [fn_aggiungi_ubicazione](/dbzero/magazzino/funzioni/fn_aggiungi_ubicazione) e si modifica con [fn_modifica_ubicazione](/dbzero/magazzino/funzioni/fn_modifica_ubicazione). Non si elimina: si disattiva con la modifica finché nessuna riga la nomina, e da usata si ritira con la data `obsoleto_dal`.

---

### Codici errore

* `E_MAG_UBICAZIONE_PADRE_DI_ALTRO_MAGAZZINO` — il padre sta in un altro magazzino (campo
  `parent_id`);
* `E_MAG_UBICAZIONE_PADRE_CICLICO` — il padre scelto chiuderebbe un ciclo (campo `parent_id`);
* `E_MAG_UBICAZIONE_MAGAZZINO_IMMUTABILE` — si prova a cambiare `magazzino_id`;
* `E_ATTIVO_BLOCK_SI_RITIRA` — si prova a spegnere un'ubicazione che altre righe nominano: la
  strada è la data di ritiro;
* `E_MAG_RITIRO_*` — il ritiro ha un motivo contro (la tabella è in
  [fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile));
* `E_MAG_UBICAZIONE_PADRE_RITIRATO` — si toglie la data a un'ubicazione contenuta in una ritirata.

---

### Test

* `db/pgtap/magazzino/test-ubicazioni-guard-parent-v1.sql` — il padre nello stesso
  magazzino, i cicli di ogni lunghezza, `magazzino_id` immutabile;
* `db/pgtap/magazzino/test-ritiro-magazzini-ubicazioni-v1.sql` — il ritiro, motivo per motivo.

---

### Note di migrazione

* 2026-09-15 — `brief-db-magazzino-lotto-1-terreno-vuoto` (§4.10): il movimento passa a una
  sola ubicazione per riga; l'asset smette di portare la propria.
* 2026-09-21 — `brief-db-magazzino-anagrafiche-guard-ubicazioni-e-codici` (R-1): il guard sul padre e il
  lock di `magazzino_id`.
* 2026-11-22 — in sola lettura per l'applicazione: la scrivono i verbi (`brief-db-magazzino-tutte-le-scritture-dal-verbo`, Lotto 1).
* 2026-12-10 — `brief-db-revisione-magazzino`: entra `obsoleto_dal` e il ritiro.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
