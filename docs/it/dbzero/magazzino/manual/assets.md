## 📘 Documentazione Concettuale – Tabella `magazzino.assets`

> **Ultimo aggiornamento**: 10 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — il modello (`requires_serial`)
> * [config.assets_ownership](/dbzero/config/tabelle/assets_ownership) — di chi è la proprietà
> * [config.stati_assets](/dbzero/config/tabelle/stati_assets) — lo stato nel ciclo di vita
> * [magazzino.eventi_assets](/dbzero/magazzino/tabelle/eventi_assets) — che cosa gli è successo
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — `asset_id`: dove è passato
>
> Approfondimento viste:
>
> * [dbops.vw_magazzino_dipendenze_inverse](/dbzero/dbops/views/vw_magazzino_dipendenze_inverse) — il registro non nomina i processi che lo usano
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la risalita di eventi e note all'asset
> * [script.trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba) — il cliente legato è dell'azienda dell'asset
> * [script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale) — l'emittente di default

---

### 🎯 Scopo Principale

**Il pezzo serializzato**: l'istanza fisica di un bene con matricola — un contatore,
un'apparecchiatura, una stampante — che il magazzino sposta **uno alla volta**
(`movimenti.asset_id`, con quantità 1). Un asset è un bene che esce dal magazzino ma non
smette di essere nostro: installato presso un cliente, in comodato, in riparazione.

Ogni asset dice: che cosa è (`articolo_id`), la sua **matricola** (`seriale`), di chi
è la **proprietà** (`ownership_id`: nostro, in conto deposito, del cliente — è la dimensione
per la merce di terzi), in che **stato** è (`stato_id`), e — facoltativo — presso quale
billing account si trova.

---

### L'asset non sa sotto quale contratto sta

L'asset fa parte del **registro** del magazzino, che è un servizio usato dai processi e non
deve conoscerli ([vista di controllo](/dbzero/dbops/views/vw_magazzino_dipendenze_inverse)):
per questo non porta il contratto sotto cui il bene si trova. Se un contratto dovrà sapere
quali beni ha in carico, il legame nascerà **nel contratto**, e punterà all'asset.

---

### L'asset non è il suo GPS

**Dove si trova** lo dice il registro: l'ultimo movimento che nomina l'asset. L'asset non
porta un magazzino né un'ubicazione da tenere allineati a mano. Ciò che porta in proprio è
invece **di chi è** — `emittente_fiscale_id`, obbligatorio — perché un asset installato
presso un cliente non è in nessun magazzino, ma è sempre di un emittente. È la seconda ancora
del perimetro (la prima è il magazzino).

---

### Chi può vedere e scrivere

Un operatore vede e scrive gli asset del **proprio emittente** (policy
`rls_assets_ef_whitelist`, diretta); chi scrive deve avere quell'emittente nel perimetro
(`trgfn_guard_emittente_scope`). Gli eventi dell'asset e le sue note risalgono a lui: le
loro policy chiedono l'emittente dell'asset a `fn_resolve_emittente_fiscale_id`, in modo
`asset`. Meccanismo comune:
[Linee guida SQL — sezione 10](/linee-guida-sql#10-row-level-security-rls).

L'emittente lo mette `trg_assets_a10_default_emittente_ins` — il building block
[script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale)
in modo `SOLLEVA` — con l'emittente di lavoro di chi scrive: il verbo di nascita non riceve
l'azienda. Chi non ha un emittente di lavoro (un super admin in modalità «tutti gli
emittenti») legge `E_EMITTENTE_NON_RISOLTO` e deve prima scegliere l'azienda su cui lavorare.

Il cliente a cui l'asset è legato (`billing_account_id`, facoltativo) è dell'azienda
dell'asset: un billing account che risolve un altro emittente è rifiutato
([trgfn_doc_guard_emittente_ba](/dbzero/script/funzioni/trgfn_doc_guard_emittente_ba),
`E_DOC_EMITTENTE_BA_INCOERENTE`).

---

### Le reti

* `uq_mag_assets_emittente_articolo_seriale` — la matricola è unica per **azienda e articolo**, come
  il codice del lotto: due articoli, o due aziende, possono averne una uguale. Da sola non individua
  un pezzo;
* la matricola si salva in maiuscolo e senza spazi ai lati (`magazzino.trgfn_assets_seriale_normalizzato`):
  `sn1` e `SN1` sono lo stesso pezzo. Non può essere vuota (`chk_mag_assets_seriale_non_vuoto`);
* articolo e azienda non cambiano dopo la nascita (lucchetto di colonna);
* un asset nominato da eventi attivi, movimenti, attese, righe di inventario, rettifica
  o trasferimento, o prelievi non si spegne (per le righe conta ogni riga, a
  qualunque stato; una nota non lo impedisce), e non si assegna a un articolo, uno stato, una proprietà o un emittente
  spenti (guard generati dal framework);
* `tx_id`, audit e storicizzazione, con il perimetro dell'emittente congelato nella storia.

---

### Chi scrive

L'applicazione legge questa tabella e non la scrive: ogni scrittura passa da un **verbo**, che controlla il livello dell'operatore e il perimetro prima di scrivere. Nasce con [fn_aggiungi_asset](/dbzero/magazzino/funzioni/fn_aggiungi_asset); un verbo di modifica non c'è ancora, e quindi oggi un asset non si spegne dall'applicazione. Non si elimina.

---

### La fine di un pezzo è uno stato

Un asset non ha una data di ritiro: la sua fine la dice lo **stato** (`DISMISSED`) e l'evento che la
racconta. Un pezzo con una storia resta attivo.

---

### Codici errore

* `E_EMITTENTE_NON_RISOLTO` — l'asset nasce e chi scrive non ha un emittente di lavoro;
* `E_DOC_EMITTENTE_BA_INCOERENTE` — il cliente legato non è dell'azienda dell'asset;
* `E_ATTIVO_BLOCK_CHILDREN_EXIST`, `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` — si prova a spegnere un
  asset che altre righe nominano (il secondo per gli eventi attivi);
* `E_MAG_ASSET_ARTICOLO_IMMUTABILE`, `E_MAG_ASSET_EMITTENTE_IMMUTABILE` — si prova a cambiare
  l'articolo o l'azienda;
* `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO` — la matricola in maiuscolo non sta nella colonna.

---

### Test

* `db/pgtap/magazzino/test-identita-magazzino-lotto-seriale-v1.sql` — la matricola, i lucchetti,
  i magazzini dell'evento.

---

### Note di migrazione

* 2026-09-15 — `brief-db-magazzino-lotto-1-terreno-vuoto` (§4.7; analisi carico e scarico,
  §7-quater, §7-sexies): escono `magazzino_id`, `ubicazione_id` e il testo `ubicazione`, tre
  colonne per dire *dove è adesso* da tenere allineate a mano; entra `emittente_fiscale_id`
  con il suo default. La tabella esce dal registro del debito RLS («quale delle due chiavi
  nullable, billing account o contratto, porta il perimetro?»): la risposta è stata la terza
  chiave.
* 2026-10-01 — esce il collegamento al contratto di vendita sotto cui il bene si trova: non
  lo leggeva e non lo scriveva nessuno.
* 2026-11-22 — in sola lettura per l'applicazione: la scrivono i verbi (`brief-db-magazzino-tutte-le-scritture-dal-verbo`, Lotto 1).
* 2026-12-10 — `brief-db-revisione-magazzino`: la matricola è unica per azienda e articolo (prima su tutto il database) e si
  salva normalizzata; articolo e azienda prendono il lucchetto; una nota non impedisce più lo
  spegnimento.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
