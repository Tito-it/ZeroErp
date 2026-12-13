## 📘 Documentazione Concettuale – Tabella `magazzino.magazzini`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — di chi è il magazzino
> * [anagrafiche.indirizzi_dettaglio](/dbzero/anagrafiche/tabelle/indirizzi_dettaglio) — dove sta
> * [magazzino.ubicazioni](/dbzero/magazzino/tabelle/ubicazioni) — le posizioni al suo interno
>
> Approfondimento funzioni:
>
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la risalita delle policy dal magazzino all'emittente
> * [script.fn_scope_ef_whitelist_via_magazzino](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_magazzino) — la stessa domanda, posta da verbi e guard
> * [script.trgfn_guard_emittente_scope](/dbzero/script/funzioni/trgfn_guard_emittente_scope) — la difesa in profondità sullo scope
> * [script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale) — l'emittente di default
> * [magazzino.trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni) — `usa_ubicazioni` si cambia solo a registro vuoto
> * [script.fn_magazzino_dell_emittente](/dbzero/script/funzioni/fn_magazzino_dell_emittente) — un documento nomina solo magazzini della sua azienda

---

### 🎯 Scopo Principale

**Anagrafica dei magazzini e depositi.** Un magazzino è un *luogo*, non un soggetto: il suo
indirizzo è legato ad `anagrafiche.indirizzi_dettaglio` e non passa da un ruolo anagrafico —
è la differenza rispetto a clienti, fornitori e vettori. ⚠️ `indirizzo_dettaglio_id` è
obbligatorio: serve un indirizzo prima del magazzino.

Il codice si salva in maiuscolo e senza spazi ai bordi, come ogni codice dell'operatore
(automazione CODICE_MAIUSCOLO, [script.trgfn_codice_maiuscolo](/dbzero/script/funzioni/trgfn_codice_maiuscolo)):
`mag1`, `MAG1 ` e ` Mag1` sono lo stesso codice. È unico **dentro l'azienda** (`uq_magazzini_codice`): due aziende possono
avere ciascuna il suo `CENTRALE`, e chi lavora in modalità «tutti» li distingue dall'azienda. Una
volta scritto, non si cambia.

---

### L'ancora del perimetro: `emittente_fiscale_id`

Ogni magazzino dice **di chi è**: `emittente_fiscale_id` è obbligatorio (con il default dalla
sessione, vedi sotto), con la FK verso `anagrafiche.emittenti_fiscali`. È l'**ancora** da cui
discende il perimetro di tutto il dominio — movimenti, attese, valore, inventari, rettifiche,
trasferimenti, ubicazioni e le loro note leggono l'emittente dal magazzino. Le policy
risalgono con [fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id)
in modo `magazzino`; i verbi e i guard che chiedono il perimetro di un operatore usano
`fn_scope_ef_whitelist_via_magazzino`. Un magazzino senza emittente non apparterrebbe a
nessuno e nessuno lo vedrebbe. Una volta scritto non cambia (lucchetto di colonna): movimenti,
documenti e giacenze leggono l'azienda da qui, e cambiarla li sposterebbe tutti.

Un operatore vede e scrive i magazzini del **proprio emittente** (policy
`rls_magazzini_ef_whitelist`); chi scrive deve avere l'emittente che dichiara nel proprio
perimetro (`trgfn_guard_emittente_scope`, la difesa in profondità). Il meccanismo è quello
comune: [Linee guida SQL — sezione 10](/linee-guida-sql#10-row-level-security-rls).

Il guard di scope su `movimenti`, `movimenti_attesi` e `valore_giacenza` risale da
`magazzino_id` all'emittente (modo `magazzino` di
[fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id)).

---

### Il default dell'emittente

Se chi crea il magazzino non indica l'emittente, lo mette il trigger
`trg_magazzini_a10_default_emittente_ins` — il building block unico
[script.trgfn_default_emittente_fiscale](/dbzero/script/funzioni/trgfn_default_emittente_fiscale)
in modo `SOLLEVA` — con l'emittente di lavoro di chi scrive (attivo di sessione, o
assegnato). Il verbo di nascita non riceve l'azienda: per l'operatore la riga la prende sempre da qui. Un
super admin in modalità «tutti gli emittenti», senza un emittente di lavoro, legge
`E_EMITTENTE_NON_RISOLTO` e deve prima scegliere l'azienda su cui lavorare. Il default scatta
**prima** del guard di scope (l'ordine dei trigger segue il nome): riempie, poi lo scope
giudica.

Un magazzino nasce solo su un'azienda attiva e non ritirata: i controlli generati rifiutano
un emittente spento o con la data di ritiro.

---

### Le regole che il magazzino porta con sé

* nessuna operazione di magazzino attraversa due emittenti: un trasferimento fra un
  magazzino di A e uno di B è rifiutato (`trgfn_trasferimenti_guard_stesso_emittente`);
* un magazzino nominato da movimenti, attese, valori di giacenza, inventari, rettifiche,
  trasferimenti (in partenza o in arrivo), bolle (come magazzino o come arrivo), resi,
  ubicazioni o eventi degli asset (in partenza o in arrivo) non si spegne (guard generati dal
  framework delle automazioni). Per ubicazioni ed eventi contano solo le righe attive; per
  tutti gli altri conta ogni riga, a qualunque stato;
* è storicizzato e la sua storia porta il perimetro dell'emittente (mappa
  `dbops.storico_scope_policy`, modo `EF`).

---

### Le ubicazioni le decide il magazzino

`usa_ubicazioni` (default `false`): con `true` **ogni** movimento — e ogni riga di inventario o
rettifica — nomina un'ubicazione del magazzino, attiva; con `false` non può nominarne una. Lo
stesso stampo di `requires_lotto`/`requires_serial` sull'articolo: o sempre o mai. Esiste perché
un conteggio per ubicazione, su merce a registro senza posizione, avrebbe **raddoppiato** la
giacenza. Si decide alla nascita e si cambia solo a registro vuoto
([trgfn_magazzini_guard_usa_ubicazioni](/dbzero/magazzino/funzioni/trgfn_magazzini_guard_usa_ubicazioni)):
con merce dentro, la strada è un magazzino nuovo e un trasferimento. Non si spegne nemmeno mentre
è aperto un trasferimento fra due suoi scaffali, che senza ubicazioni non si registrerebbe più. Un'area di ricezione, in
un magazzino a ubicazioni, **è** un'ubicazione.

`magazzino.trasferimenti` è il trasferimento **interno** (stesso magazzino fra ubicazioni, o
magazzini dello stesso emittente, senza trasporto); quello con trasporto è il DDT
`TRASFERIMENTO`.

---

### Un magazzino che chiude si ritira

Un magazzino che ha avuto merce non si spegne: lo nominano movimenti e documenti, per sempre. Quando
chiude si **ritira**, scrivendo `obsoleto_dal` con [fn_modifica_magazzino](/dbzero/magazzino/funzioni/fn_modifica_magazzino).
Ritirato vuol dire **vuoto**, e vuoto resta:

* si ritira solo se ogni posizione è a zero, non ci sono blocchi aperti e nessun documento può
  **ancora** muovere merce lì. Contano le bozze, la bolla emessa e non spedita (annullandola la merce
  torna) e la bolla di trasferimento non ancora arrivata
  ([fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile));
* la data va dal giorno dell'ultimo movimento a oggi: **non si programma**. Il saldo zero di oggi non
  vale per domani;
* su un magazzino ritirato non nasce niente di nuovo (documenti, blocchi, ubicazioni), non si
  propone a bolle e resi, e non si registra nessun movimento, **storni compresi**.

Per correggere qualcosa di vecchio si toglie la data, si corregge, e si ritira di nuovo a vuoto. Un
reso confermato non tiene aperto il magazzino, anche se si può ancora annullare: se lo si annulla
dopo il ritiro, il movimento è rifiutato.

---

### Il magazzino predefinito

`predefinito` segna **il** magazzino di un'azienda da cui parte la merce quando non si dice
altro: al massimo **uno per emittente** (indice unico `uq_mag_magazzini_predefinito_emittente`).
Lo legge la bolla: una bolla nata senza magazzino prende il predefinito della sua azienda
([trgfn_ddt_default_magazzino](/dbzero/vendite/funzioni/trgfn_ddt_default_magazzino)), e in
bozza lo si cambia. Nessun predefinito: la bolla resta senza, e se sposta merce il magazzino
lo chiede l'emissione.

Il predefinito è sempre **in uso**: attivo e non ritirato (`chk_magazzini_predefinito_in_uso`). Per
spegnerlo o ritirarlo si toglie prima il segno, di norma mettendolo su un altro.

⚠️ Il **reso** non usa il predefinito: la merce resa rientra, di norma, nel magazzino da cui
era partita la bolla d'origine
([trgfn_resi_default_magazzino](/dbzero/vendite/funzioni/trgfn_resi_default_magazzino)).

---

### Un documento nomina solo magazzini della sua azienda

Bolla e reso possono indicare soltanto magazzini del **proprio emittente**. La regola sta in un
punto solo, [script.fn_magazzino_dell_emittente](/dbzero/script/funzioni/fn_magazzino_dell_emittente),
che legge il magazzino con i permessi di chi scrive: un magazzino di un'altra azienda risponde
come uno che non esiste, così il rifiuto non rivela niente fuori dal perimetro.

---

### Chi scrive

L'applicazione legge questa tabella e non la scrive: ogni scrittura passa da un **verbo**, che controlla il livello dell'operatore e il perimetro prima di scrivere. Nasce con [fn_aggiungi_magazzino](/dbzero/magazzino/funzioni/fn_aggiungi_magazzino) e si modifica con [fn_modifica_magazzino](/dbzero/magazzino/funzioni/fn_modifica_magazzino). Non si elimina: si disattiva con la modifica finché nessuna riga lo nomina, e da usato si ritira con la data `obsoleto_dal`.

---

### Codici errore

* `E_EMITTENTE_NON_RISOLTO` — il magazzino nasce senza emittente e chi scrive non ne ha uno
  di lavoro;
* `E_CODICE_NON_MODIFICABILE` — si prova a cambiare il codice;
* `E_ATTIVO_BLOCK_SI_RITIRA` — si prova a spegnere un magazzino che altre righe nominano: la strada
  è la data di ritiro;
* `E_MAG_MAGAZZINO_CON_GIACENZA`, `E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO` — si prova a cambiare
  `usa_ubicazioni` con movimenti a registro, o con merce partita verso questo magazzino;
* `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` — si spengono le ubicazioni con un trasferimento
  aperto fra due scaffali del magazzino;
* `E_MAG_MAGAZZINO_EMITTENTE_IMMUTABILE` — si prova a cambiare l'azienda;
* `E_MAG_PREDEFINITO_NON_IN_USO` — si spegne o si ritira il predefinito, o si nomina predefinito un
  magazzino spento o ritirato;
* `E_MAG_RITIRO_*` — il ritiro ha un motivo contro (la tabella è in
  [fn_check_magazzino_ritirabile](/dbzero/script/funzioni/fn_check_magazzino_ritirabile)).

---

### Note di migrazione

* 2026-09-15 — `brief-db-magazzino-lotto-1-terreno-vuoto` (§4.7, §4.10; analisi carico e
  scarico, §7-sexies, M-6): entra `emittente_fiscale_id` obbligatorio, ancora del perimetro.
  Lo stesso giorno chiude il punto aperto del default (`brief-db-emittente-di-default-un-bb-solo`,
  decisione di Tid): prima, dal pannello generico, un magazzino senza emittente moriva con
  `23502`.
* 2026-09-17 — decisione D-L2-g: il trasferimento con trasporto è il DDT `TRASFERIMENTO`,
  `magazzino.trasferimenti` resta quello interno.
* 2026-09-18 — entra `usa_ubicazioni` (Lotto 2).
* 2026-09-28 — entra `predefinito` (Lotto 3); il reso prende il magazzino della bolla
  d'origine (Lotto 3-bis).
* 2026-11-22 — in sola lettura per l'applicazione: la scrivono i verbi (`brief-db-magazzino-tutte-le-scritture-dal-verbo`, Lotto 1).
* 2026-12-10 — `brief-db-revisione-magazzino`: entra `obsoleto_dal` e il ritiro; il codice è unico per azienda, l'azienda ha il
  lucchetto, il predefinito è sempre in uso.
* 2026-12-12 — `brief-db-revisione-magazzino`: le ubicazioni non si spengono sotto un trasferimento aperto fra due scaffali.

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
