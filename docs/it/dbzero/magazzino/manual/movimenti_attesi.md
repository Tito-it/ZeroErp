## 📘 Documentazione Concettuale – Tabella `magazzino.movimenti_attesi`

> **Ultimo aggiornamento**: 6 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.movimenti](/dbzero/magazzino/tabelle/movimenti) — il registro, di cui questa è la forma «al futuro»
> * [magazzino.causali](/dbzero/magazzino/tabelle/causali) — il verso
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo delle sorgenti
>
> Approfondimento viste:
>
> * [magazzino.vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) — la disponibilità, con i blocchi
>
> Approfondimento funzioni:
>
> * [magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco) — apre un blocco manuale
> * [magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco) — lo libera
> * [script.fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) — il controllo che i blocchi fermano
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della provenienza
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga, dettaglio

---

### 🎯 Scopo Principale

**I movimenti che devono ancora accadere e che nessun documento sa dire.** Oggi è la tabella dei
**blocchi manuali**: «tienimene dieci per il cliente Rossi», senza un ordine dietro.

Quanto è impegnato da un ordine di vendita o in arrivo da un ordine al fornitore lo dicono le righe
di quei documenti: non si ricopia qui. La tabella ha la stessa forma del registro: quantità
**firmata** (negativa per ciò che uscirà, positiva per ciò che entrerà), causale che dice il verso,
sorgente a catalogo — ma qui la sorgente è **facoltativa**, perché il blocco manuale non ha
documento. Allora per chi è lo dice il **soggetto** (`soggetto_ruolo_id`) o la **nota**: un'attesa
senza sorgente, senza soggetto e senza nota è una riga muta, e il database la rifiuta
(`chk_mag_movimenti_attesi_per_chi`; una nota di soli spazi non vale).

---

### Chi scrive: solo i due verbi del blocco

Le righe le scrivono soltanto
[magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco), che apre un blocco, e
[magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco), che lo chiude. Tutte e
due chiedono il permesso *Blocca merce* (`blocca_merce`): chi può contare la merce non è per forza
chi può riservarla a un cliente.

Ne seguono tre fatti che la forma della tabella non dice:

* **ogni riga di oggi è un blocco in uscita senza sorgente**, con la causale fissa `SCARICO_VEN`
  e la quantità negativa. Le colonne della sorgente, `data_prevista` e un atteso in entrata sono
  ammessi dalla tabella, ma nessuna operazione li scrive;
* **l'apertura non guarda la disponibilità**: si può bloccare più merce di quella che c'è, e la
  vista della disponibilità mostra allora un disponibile negativo;
* **chi lo ha aperto e chi lo ha liberato** stanno in `meta` (`aperto_da`; `liberato_da`,
  `liberato_il`, `nota_liberazione`).

L'applicazione le **legge soltanto**: non può inserirle, cambiarle né cancellarle direttamente.

---

### Il ciclo di vita è una domanda sola

`stato` vale `APERTA` o `CHIUSA`, con `data_chiusura` obbligatoria se e solo se `CHIUSA`. La
*natura* dell'attesa la dicono già la causale (verso) e la sorgente (c'è un documento o no); allo
stato resta «conta ancora?». Non c'è `attivo`: sarebbe il secondo modo di dire «non conta».

Un blocco si chiude **solo con la liberazione**, a mano: l'uscita della merce non lo chiude. Un
blocco non si cancella mai.

`data_prevista` è ammessa **solo senza documento**: dove c'è un documento, la data è la sua.

---

### La sorgente, quando c'è

Ha la forma comune a tutte le tabelle che «nascono da» un documento: il tipo (`sorgente_tipo_id`),
**una** chiave del documento (`sorgente_id` o `sorgente_uid`, quella che il tipo dichiara), e se
l'attesa è per una riga o per un suo dettaglio, `sorgente_riga` e `sorgente_dettaglio`. Senza tipo
tutte vuote (`chk_mag_movimenti_attesi_sorgente_chiave`). Documento, riga e dettaglio li verifica il
guard unico `script.trgfn_guard_sorgente`, che basta al livello del documento e **blocca** la
cancellazione del documento finché un'attesa lo cita.

---

### I blocchi entrano nella disponibilità

I blocchi aperti **in uscita** contano nella disponibilità, alla grana dell'**articolo** nel
magazzino: [vw_disponibilita](/dbzero/magazzino/views/vw_disponibilita) li somma tutti,
[fn_check_disponibilita_uscita](/dbzero/script/funzioni/fn_check_disponibilita_uscita) esclude
quelli della stessa sorgente di chi chiede (lo stesso documento e, se l'attesa nomina una riga o un
dettaglio, la stessa riga e lo stesso dettaglio). Un blocco senza sorgente è quindi **sempre** di
altri, per qualunque uscita. Un atteso in entrata è merce in arrivo, non un blocco. L'indice che
serve alla disponibilità è **parziale** sulle attese `APERTA`, per articolo e magazzino.

---

### Lotto, seriale, ubicazione

`lotto_id`, `asset_id` e `ubicazione_id` come sul registro: l'atteso eredita gli obblighi
dell'articolo e del magazzino (il verbo di apertura li giudica con la stessa regola dei movimenti),
lotto e seriale devono essere dell'azienda del magazzino, e con un asset la quantità è uno. Il
controllo di disponibilità non li legge: somma i blocchi per articolo.

---

### ⚠️ Un'attesa ferma per sempre lo spegnimento dei suoi padri

La tabella non ha `attivo`, e il blocco allo spegnimento conta ogni riga figlia: un'attesa, anche
`CHIUSA`, impedisce di spegnere il magazzino, l'articolo, il lotto, l'asset, l'ubicazione, la
causale e il tipo di sorgente che nomina.

---

### Chi può vedere

`magazzino_id` è obbligatorio: è l'ancora del perimetro. Un operatore **vede** le attese dei
magazzini del **proprio emittente** (policy `rls_movimenti_attesi_ef_whitelist`, via magazzino).
Meccanismo comune: [Linee guida SQL — sezione 10](/linee-guida-sql#10-row-level-security-rls).

---

### ⚠️ Che cosa oggi non copre

* **Il blocco ferma anche il suo beneficiario.** Il controllo di disponibilità non legge il
  soggetto del blocco: il blocco «per Rossi» ferma anche la bolla per Rossi. È deciso che il blocco
  non fermi l'uscita verso il suo soggetto.
* **L'uscita non consuma il blocco.** Quando la merce esce il blocco resta aperto e continua a
  contare, finché qualcuno non lo libera. È deciso che l'uscita verso il soggetto lo consumi.
* **La grana fine è decorativa.** Il blocco accetta lotto, seriale e ubicazione, ma il controllo
  somma i blocchi per magazzino e articolo: un blocco sul seriale S non impedisce che S esca. È
  deciso che il blocco valga solo per articolo: il verbo di apertura rifiuterà lotto, seriale e
  ubicazione.

---

### Codici errore

* `E_MAG_BLOCCO_NON_TROVATO` — il blocco da liberare non esiste, è fuori perimetro o non è un
  blocco manuale;
* `E_MAG_BLOCCO_GIA_CHIUSO` — il blocco è già stato liberato;
* `E_MAG_MOVIMENTO_VERSO_INCOERENTE` — la quantità non ha il segno della causale.

---

### Test

* `db/pgtap/magazzino/test-movimenti-attesi-forma-v1.sql` — i vincoli e i guard della
  tabella, provati con scritture dirette dal proprietario;
* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — apertura e liberazione del
  blocco, e la postura: che cosa l'app può e non può eseguire;
* `db/pgtap/magazzino/test-sorgente-registro-v1.sql` — le attese con documento, scritte dal
  proprietario, proprie o altrui per documento, riga e dettaglio.

---

### Note di migrazione

* 2026-09-15 — la tabella si chiamava `reservations` ed è stata **rinominata**, non rifatta,
  con tutto ciò che portava il suo nome: chiave, sequenza, vincoli, indici, trigger
  (`brief-db-magazzino-lotto-1-terreno-vuoto`, §4.5; analisi carico e scarico, §7-bis). Escono
  il riferimento libero `doc_*`, il ciclo a quattro stati (`planned`, `picked`, `fulfilled`,
  `cancelled`) e `attivo`; entrano la sorgente a catalogo, la causale, il soggetto e la nota,
  lotto e asset.
* 2026-09-18 — i blocchi in uscita entrano nella disponibilità e l'app perde la
  cancellazione (Lotto 2).
* 2026-09-28 — i due verbi del blocco, e l'app passa a sola lettura
  (`brief-db-magazzino-lotto-3-scarico-da-ddt`).
* 2026-11-06 — nascono `sorgente_id` e `sorgente_dettaglio`.
* 2026-11-08 — la sorgente passa al modello comune: la chiave del documento al posto di quella
  della riga, il guard unico al posto del guard tipizzato, i tipi «foglia» di magazzino escono dal
  catalogo; il controllo di disponibilità riconosce le attese proprie per documento, riga e
  dettaglio.
* 2026-12-06 — la pagina dice chi scrive oggi (i soli verbi del blocco): la «merce prelevata non
  ancora uscita» che la tabella prevedeva non la scrive nessuna operazione.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
