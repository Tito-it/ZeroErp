### 🔎 Il soggetto da verificare

> **Ultimo aggiornamento**: 29 dicembre 2026

Un soggetto nato da una **domanda d'iscrizione** ha dati che nessun operatore ha ancora guardato: lo dice il segno
`anagrafiche.soggetti.da_verificare`. Finché è acceso, il soggetto **non riceve né documenti fiscali né merce**. Il segno
vale per il soggetto, non per un suo cliente: tutti i billing account del soggetto, in ogni azienda, sono fermi
allo stesso modo.

#### Chi lo accende, chi lo spegne

* **Lo accende** solo la conferma di una domanda d'iscrizione che fa nascere il soggetto: la conferma col link
  (`anagrafiche.fn_conferma_iscrizione`) e l'approvazione dell'operatore (`anagrafiche.fn_approva_iscrizione`),
  che passano entrambe da `anagrafiche.fn_applica_conferma_iscrizione`. Una domanda che trova il soggetto già
  esistente non lo accende: il soggetto resta com'era.
* **Lo spegne** solo la verifica, `anagrafiche.fn_verifica_soggetto`: un operatore col livello `TUTTO` sul
  cliente, e solo se la sua azienda ha un billing account del soggetto (la regola la dice
  `anagrafiche.fn_check_verifica_soggetto`). Lo verifica l'azienda che lo serve; il soggetto che nessuna
  azienda serve (nessun billing account con un'azienda) lo verifica il SUPER_ADMIN.
* **Nessun altro lo scrive.** Il guard `anagrafiche.trgfn_soggetti_guard_da_verificare` rifiuta un soggetto che
  nasce col segno acceso, e un segno che cambia, a chiunque non sia il proprietario della tabella
  (`script.fn_is_proprietario_tabella`). I due verbi sono `SECURITY DEFINER`, e girano da proprietario: sono le
  sole strade. Il salvataggio di un form che riscrive il segno com'era passa.

I soggetti che crea un operatore nascono verificati: la colonna vale falso di default. Chi ha verificato un
soggetto, e quando, lo dice lo storico dei soggetti (`storico.soggetti`): il segno non ha colonne sue per
l'autore.

Approvare una domanda e verificare il soggetto sono **due gesti**. Una nuova domanda che trova un soggetto ancora
da verificare non si aggancia da sola: la conferma la passa all'operatore (`RICHIESTA`, motivo `DA_VERIFICARE`,
da `anagrafiche.fn_esito_conferma_iscrizione`).

#### Che cosa ferma

| Dove | Chi lo dice | Che cosa succede |
| --- | --- | --- |
| l'emissione della fattura | `script.fn_check_fattura_emettibile`, primo motivo | la fattura non passa da bozza a emessa (`E_FATTURA_SOGGETTO_DA_VERIFICARE`) |
| l'emissione della bolla | `script.fn_check_ddt_emittibile` lo nomina fra i motivi, e lo solleva `vendite.trgfn_ddt_guard_cliente_emissione` | la bolla non passa a emessa, e la merce non parte (`E_DDT_SOGGETTO_DA_VERIFICARE`) |
| la ricevuta dello shop | `shop.trgfn_ricevute_guard_soggetto_da_verificare`, alla nascita | la ricevuta non nasce (`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`) |
| il cruscotto della competenza | `vendite.vw_dash_competenza_gruppi` | la riga da emettere porta il motivo del blocco e non si prende |

Il soggetto si cerca sul billing account del documento: per la fattura è il conto su cui si fattura, cioè il
padre quando il conto della riga ne ha uno, e il cruscotto lo legge sullo stesso conto. Per la bolla è il conto
della bolla stessa, che abbia un ordine alle spalle oppure no: una bolla senza conto non ha un soggetto da
verificare, e il freno non scatta.

L'ordine si accetta, anche quello che il cliente conferma da sé nel negozio dell'area clienti
([Negozio dell'area clienti](/guide/negozio-area-clienti)), e la bozza della fattura e quella della bolla nascono:
si fermano la consegna della merce e il documento fiscale. Dopo la verifica i freni tacciono da soli, perché
leggono il segno nel momento in cui giudicano.

#### Una regola, due porte

Il soggetto da verificare di un billing account ha **un corpo solo**,
`anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`, e lo si raggiunge da due lati:

* i **freni** (la fattura, la bolla, la ricevuta) chiamano la porta `SECURITY DEFINER`,
  `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, che legge il billing account anche fuori dal
  perimetro di chi scrive: un freno che non vede il conto non deve lasciar passare il documento;
* il **cruscotto** chiama il nucleo, `SECURITY INVOKER`: la vista resta nella catena della row level security, e
  una riga che chi guarda non vede non ha niente da dire.

Tutte e due rispondono l'id del soggetto, o `NULL` quando non c'è niente da fermare. Il nome del soggetto, nella
frase dell'errore, lo legge chi solleva.
