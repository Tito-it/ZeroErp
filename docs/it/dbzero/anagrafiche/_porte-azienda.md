### 🚪 Le porte delle aziende

> **Ultimo aggiornamento**: 15 dicembre 2026

Un cliente non sceglie l'azienda di cui è cliente: la dice l'indirizzo da cui entra. Ogni azienda ha le sue
**porte** (`anagrafiche.emittenti_fiscali_porte`), uno o più indirizzi: un nome a sé, oppure un nome condiviso
con un percorso. Il portale e il negozio passano dalla stessa porta.

#### Due forme dello stesso indirizzo

Ogni porta ha due colonne per lo stesso indirizzo:

* `url`, l'**indirizzo pubblico**: quello che il super admin scrive e che va nei link mandati ai clienti, nella
  forma di `script.fn_porta_url_canonico` (schema `http` o `https`, `https` se manca; host minuscolo, `www.`
  compreso; la porta di rete solo se non è quella dello schema; il percorso con le sue maiuscole);
* `indirizzo`, la **chiave del confronto**, che ne deriva con `script.fn_porta_indirizzo_canonico` e non guarda
  maiuscole, schema, `www.` in testa, porta di rete e barra finale.

Due `CHECK` tengono le due forme legate: l'`url` è nella sua forma canonica, e l'`indirizzo` è quello che ne
deriva. Un indirizzo che non ha la forma di un indirizzo web si rifiuta (`E_PORTA_INDIRIZZO_NON_VALIDO`).

#### ⛔ Un indirizzo è di una sola azienda

La chiave del confronto è unica in tutta la tabella: un indirizzo usato, acceso o spento, non si dà a un'altra
porta (`E_PORTA_INDIRIZZO_OCCUPATO`). L'azienda di una porta non cambia (`E_PORTA_AZIENDA_IMMUTABILE`): una porta
data all'azienda sbagliata si spegne, e se ne apre un'altra. Una porta non si cancella: si spegne. Spenta, non apre
più niente, e il suo indirizzo resta occupato.

#### La porta più precisa vince

La porta di un indirizzo la trova `script.fn_porta_dell_indirizzo`, fra le sole porte accese. Un percorso combacia
solo fino a una barra (la porta `portale.it/rossi` non apre `portale.it/rossini`), e fra due porte che combaciano
vince la più lunga: chi entra da `portale.it/rossi/ordini` è della porta `portale.it/rossi`, non di `portale.it`.

#### Una porta per azienda è la principale

Da lì partono i link che non nascono da una richiesta del cliente, come l'invito dell'operatore
(`script.fn_url_porta_principale`). Un indice unico parziale vuole una sola principale per azienda, e un `CHECK`
la vuole accesa. La prima porta di un'azienda nasce principale, e così una porta nuova di un'azienda che non ne ha.
Il titolo si sposta su un'altra porta accesa, e la principale di prima lo perde. Spegnere la principale le toglie
il titolo e lascia l'azienda senza, finché non se ne indica un'altra; riaccendere una porta non le ridà il titolo.
Senza porta principale l'invito di un cliente non parte (`E_AZIENDA_SENZA_PORTA`).

#### Chi legge la porta

* **Il login**: la porta sceglie quali vesti si possono usare (`script.fn_vesti_della_porta`), le `CLIENTE`
  sull'azienda della porta e quelle dei fornitori. La porta non apre niente: sceglie fra le vesti che la
  credenziale ha già.
* **La domanda d'iscrizione**: l'azienda della domanda è quella della porta da cui arriva.
* **I link**: il reset della password riparte dalla porta da cui è stato chiesto; l'invito dalla principale.

#### Le scrive solo il super admin

Le porte le scrivono due verbi `SECURITY DEFINER` del super admin, che controllano il permesso prima di ogni altra
cosa: `anagrafiche.fn_crea_porta_emittente` apre una porta accesa, `anagrafiche.fn_modifica_porta_emittente` ne
corregge l'indirizzo, la accende o la spegne e ne decide il titolo di principale. All'applicazione resta la
lettura.

I due verbi prendono i lucchetti nello stesso ordine: l'azienda, poi (in modifica) la porta, poi l'indirizzo.

* Il lucchetto sull'**azienda** fa scegliere la principale a una scrittura alla volta.
* Il lucchetto di transazione sull'**indirizzo**, nella forma della chiave del confronto
  (`anagrafiche.fn_chiave_lucchetto_porta_indirizzo`), si prende prima del controllo dell'occupato. Due aziende che
  aprono insieme lo stesso indirizzo, o due modifiche che ci portano due porte di aziende diverse, si mettono in
  fila: la seconda aspetta il COMMIT della prima, vede la sua porta e riceve `E_PORTA_INDIRIZZO_OCCUPATO`.

⚠️ Una modifica che lascia un indirizzo lo tiene fino al suo COMMIT: un'apertura concorrente di quell'indirizzo lo
vede ancora occupato, e riceve `E_PORTA_INDIRIZZO_OCCUPATO`. Il rifiuto è prudente: riprovata dopo, passa.

La tabella non ha row level security: un indirizzo non è un dato del cliente. Ha lo storico, che legge chi legge
le porte.
