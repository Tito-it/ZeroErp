## 📘 Documentazione Concettuale – Tabella `magazzino.magazzini`

> **Ultimo aggiornamento**: 6 dicembre 2026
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
`mag1`, `MAG1 ` e ` Mag1` sono lo stesso codice. È unico e, una volta scritto, non si
cambia.

---

### L'ancora del perimetro: `emittente_fiscale_id`

Ogni magazzino dice **di chi è**: `emittente_fiscale_id` è obbligatorio (con il default dalla
sessione, vedi sotto), con la FK verso `anagrafiche.emittenti_fiscali`. È l'**ancora** da cui
discende il perimetro di tutto il dominio — movimenti, attese, valore, inventari, rettifiche,
trasferimenti, ubicazioni e le loro note leggono l'emittente dal magazzino. Le policy
risalgono con [fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id)
in modo `magazzino`; i verbi e i guard che chiedono il perimetro di un operatore usano
`fn_scope_ef_whitelist_via_magazzino`. Un magazzino senza emittente non apparterrebbe a
nessuno e nessuno lo vedrebbe.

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
con merce dentro, la strada è un magazzino nuovo e un trasferimento. Un'area di ricezione, in
un magazzino a ubicazioni, **è** un'ubicazione.

`magazzino.trasferimenti` è il trasferimento **interno** (stesso magazzino fra ubicazioni, o
magazzini dello stesso emittente, senza trasporto); quello con trasporto è il DDT
`TRASFERIMENTO`.

---

### Il magazzino predefinito

`predefinito` segna **il** magazzino di un'azienda da cui parte la merce quando non si dice
altro: al massimo **uno per emittente** (indice unico `uq_mag_magazzini_predefinito_emittente`).
Lo legge la bolla: una bolla nata senza magazzino prende il predefinito della sua azienda
([trgfn_ddt_default_magazzino](/dbzero/vendite/funzioni/trgfn_ddt_default_magazzino)), e in
bozza lo si cambia. Nessun predefinito: la bolla resta senza, e se sposta merce il magazzino
lo chiede l'emissione.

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

L'applicazione legge questa tabella e non la scrive: ogni scrittura passa da un **verbo**, che controlla il livello dell'operatore e il perimetro prima di scrivere. Nasce con [fn_aggiungi_magazzino](/dbzero/magazzino/funzioni/fn_aggiungi_magazzino) e si modifica con [fn_modifica_magazzino](/dbzero/magazzino/funzioni/fn_modifica_magazzino). Non si elimina: si disattiva con la modifica, finché nessuna riga lo nomina.

---

### ⚠️ Che cosa oggi non copre

* **Un magazzino usato non si spegne più.** Il blocco allo spegnimento conta ogni riga che lo
  nomina, anche a saldo zero e con i documenti chiusi: un magazzino che ha avuto un solo
  movimento o una sola bolla resta attivo per sempre. È deciso che un magazzino con una storia
  non si spenga ma si ritiri con la data di ritiro (`obsoleto_dal`), come gli articoli, e che il
  ritiro chieda saldo zero e nessun documento aperto.
* **Il predefinito può restare su un magazzino spento.** Nessun vincolo lega `predefinito` ad
  `attivo`: la bolla ignora un predefinito spento e nasce senza magazzino, e l'indice unico
  impedisce di nominarne un altro finché quello spento non perde il segno. La correzione
  prevista è un vincolo che ammette il predefinito solo su un magazzino attivo.
* **Il codice è nella lista di modifica.**
  [fn_magazzini_colonne_ammesse](/dbzero/magazzino/funzioni/fn_magazzini_colonne_ammesse)
  propone `codice` fra le colonne modificabili, ma il lucchetto rifiuta ogni codice diverso: il
  form offre un campo che fallisce sempre. La correzione prevista toglie `codice` dalla lista di
  modifica.
* **L'azienda non ha il lucchetto.** Che `emittente_fiscale_id` non cambi lo dice solo la lista
  dei verbi, che non lo contiene; la tabella non lo ferma. La correzione prevista è il
  lucchetto sulla colonna.

---

### Codici errore

* `E_EMITTENTE_NON_RISOLTO` — il magazzino nasce senza emittente e chi scrive non ne ha uno
  di lavoro;
* `E_CODICE_NON_MODIFICABILE` — si prova a cambiare il codice;
* `E_ATTIVO_BLOCK_CHILDREN_EXIST`, `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` — si prova a spegnere un
  magazzino che altre righe nominano (il secondo quando la riga che lo nomina ha uno stato
  attivo: ubicazioni ed eventi);
* `E_MAG_MAGAZZINO_CON_GIACENZA` — si prova a cambiare `usa_ubicazioni` con movimenti a
  registro.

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

---

{% include-markdown "it/dbzero/magazzino/_dominio-magazzino.md" %}

---

{% include-markdown "signature-core.md" %}
