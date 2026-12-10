## 📘 Documentazione Concettuale – Tabella `magazzino.movimenti_attesi`

> **Ultimo aggiornamento**: 10 dicembre 2026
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
> * [magazzino.fn_consuma_blocchi](/dbzero/magazzino/funzioni/fn_consuma_blocchi) e [magazzino.fn_riapri_blocchi_consumati](/dbzero/magazzino/funzioni/fn_riapri_blocchi_consumati) — l'uscita lo consuma, l'annullo lo riapre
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

### Chi scrive: i due verbi del blocco, e la bolla

A mano le righe le scrivono soltanto
[magazzino.fn_apri_blocco](/dbzero/magazzino/funzioni/fn_apri_blocco), che apre un blocco, e
[magazzino.fn_libera_blocco](/dbzero/magazzino/funzioni/fn_libera_blocco), che lo chiude. Tutte e
due chiedono il permesso *Blocca merce* (`blocca_merce`): chi può contare la merce non è per forza
chi può riservarla a un cliente.

Da sé le scrivono l'emissione e l'annullo di una bolla: l'uscita **consuma** i blocchi del
destinatario, e il suo storno li **riapre**. Non chiedono `blocca_merce`: la riserva l'ha già decisa
chi l'ha aperta.

Ne seguono tre fatti che la forma della tabella non dice:

* **ogni riga di oggi è un blocco in uscita senza sorgente**, con la causale fissa `SCARICO_VEN`
  e la quantità negativa. Le colonne della sorgente, `data_prevista` e un atteso in entrata sono
  ammessi dalla tabella, ma nessuna operazione li scrive;
* **l'apertura non guarda la disponibilità**: si può bloccare più merce di quella che c'è, e la
  vista della disponibilità mostra allora un disponibile negativo;
* **chi lo ha aperto e chi lo ha liberato** stanno in `meta` (`aperto_da`; `liberato_da`,
  `liberato_il`, `nota_liberazione`), e così da dove viene un blocco nato da un altro
  (`residuo_del_blocco`, `riaperto_dal_blocco`).

L'applicazione le **legge soltanto**: non può inserirle, cambiarle né cancellarle direttamente.

---

### Il ciclo di vita è una domanda sola

`stato` vale `APERTA` o `CHIUSA`, con `data_chiusura` obbligatoria se e solo se `CHIUSA`. La
*natura* dell'attesa la dicono già la causale (verso) e la sorgente (c'è un documento o no); allo
stato resta «conta ancora?». Non c'è `attivo`: sarebbe il secondo modo di dire «non conta».

Un blocco si chiude in due modi: lo **libera** una persona, o lo **consuma** l'uscita verso il suo
beneficiario. Solo nel secondo caso la riga porta `consumato_da_movimento_id` e `consumo_qta`,
valorizzate insieme e solo su una riga `CHIUSA`. Un blocco non si cancella mai, e una riga chiusa non
si riapre: se l'uscita ne prende solo una parte il **residuo** è un blocco nuovo, e se l'uscita viene
stornata la quantità consumata torna come blocco nuovo.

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
dettaglio, la stessa riga e lo stesso dettaglio) e i blocchi manuali del **beneficiario** dell'uscita.
Un blocco con la sola nota non è di nessuno, e conta per tutti. Un atteso in entrata è merce in arrivo, non un blocco. L'indice che
serve alla disponibilità è **parziale** sulle attese `APERTA`, per articolo e magazzino.

---

### Un blocco sta sull'articolo

Un blocco manuale non porta lotto, seriale né ubicazione: lo dice un vincolo della tabella, e il verbo
di apertura lo rifiuta prima con la sua frase (`E_MAG_BLOCCO_SOLO_ARTICOLO`). I blocchi si contano per
articolo e magazzino, e una grana più fine prometterebbe una riserva che nessun controllo fa.

`lotto_id`, `asset_id` e `ubicazione_id` restano per un'attesa **con** documento, come sul registro:
lotto e seriale devono essere dell'azienda del magazzino, e con un asset la quantità è uno.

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

### Codici errore

* `E_MAG_BLOCCO_NON_TROVATO` — il blocco da liberare non esiste, è fuori perimetro o non è un
  blocco manuale;
* `E_MAG_BLOCCO_GIA_CHIUSO` — il blocco è già stato liberato, o l'ha consumato un'uscita;
* `E_MAG_BLOCCO_SOLO_ARTICOLO` — un blocco aperto con lotto, seriale o ubicazione;
* `E_MAG_MOVIMENTO_VERSO_INCOERENTE` — la quantità non ha il segno della causale.

---

### Test

* `db/pgtap/magazzino/test-movimenti-attesi-forma-v1.sql` — i vincoli e i guard della
  tabella, provati con scritture dirette dal proprietario;
* `db/pgtap/magazzino/test-blocco-manuale-e-porta-lotto3-v1.sql` — apertura e liberazione del
  blocco, e la postura: che cosa l'app può e non può eseguire;
* `db/pgtap/magazzino/test-blocco-beneficiario-v1.sql` — il consumo, il residuo, la riapertura
  all'annullo, il beneficiario nel suo ruolo;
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
* 2026-12-10 — `brief-db-revisione-magazzino`: il blocco è del suo beneficiario e l'uscita lo consuma
  (`consumato_da_movimento_id`, `consumo_qta`); un blocco manuale sta solo sull'articolo.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
