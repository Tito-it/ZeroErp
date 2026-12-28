### 💡 Il soggetto acceso, i suoi ruoli e i suoi contatti

> **Ultimo aggiornamento**: 28 dicembre 2026

Il soggetto è un censimento di pochi dati: il «non più» di un rapporto si dice sul **ruolo** (il fornitore
spento, il cliente chiuso), non sul soggetto. Il soggetto si spegne (`anagrafiche.soggetti.attivo` a falso)
quando non ha più niente di acceso; spento, non entra in niente di nuovo e resta leggibile. Due regole lo
reggono, e una terza lo accompagna:

* **un ruolo acceso ha sempre il soggetto acceso**;
* **un soggetto ha sempre almeno un contatto**, di qualunque contesto;
* spegnere o riaccendere il soggetto riallinea l'accesso delle credenziali delle sue vesti.

#### ⭐ Un ruolo acceso ha il soggetto acceso

Che un ruolo sia acceso lo dice una vista sola, `anagrafiche.vw_soggetti_ruoli_stato`: il ruolo che ha una
specializzazione (azienda, vettore, PSP, risorsa umana) è acceso quando la sua riga c'è ed è accesa; il fornitore e
il reseller, che hanno una riga per azienda, quando almeno una è accesa; il gestore
quando la sua riga c'è; il ruolo che non ha interruttore
(cliente, istituto di credito, venditore, distributore, processo automatico) finché esiste. La vista non legge
il soggetto, e la regola si tiene dai due lati:

| Lato | Chi lo tiene | Quando |
| --- | --- | --- |
| il soggetto si spegne | `anagrafiche.trgfn_soggetti_guard_ruoli_accesi`: nessun ruolo acceso, altrimenti `E_SOGGETTO_RUOLI_ACCESI` coi ruoli nella frase. Legge la vista fuori dalla row level security (`SECURITY DEFINER`): il fornitore o il reseller acceso di un'altra azienda conta anche per chi non lo vede, che però legge solo `E_MODIFICA_RISERVATA_AMMINISTRATORE` | solo nel passaggio da acceso a spento |
| una specializzazione si accende | `anagrafiche.trgfn_specializzazione_guard_soggetto_acceso`, su fornitori, aziende, PSP, reseller, vettori e gestori: il soggetto del ruolo è acceso, altrimenti `E_RUOLO_SOGGETTO_SPENTO` | la riga che nasce accesa, che passa ad accesa, o che cambia ruolo restando accesa; il gestore, sempre acceso, quando nasce e quando cambia ruolo |
| una risorsa umana si accende | il controllo generato dall'automazione `ATTIVO` sulla sua chiave verso il soggetto | al COMMIT |
| un ruolo nasce | il controllo generato dall'automazione `ATTIVO` su `anagrafiche.soggetti_ruoli` | al COMMIT |

La specializzazione che si accende legge la riga del soggetto con un lucchetto condiviso (`FOR SHARE`), e lo
spegnimento del soggetto modifica quella riga: le due scritture, in due transazioni, si mettono in fila, e la
seconda vede la prima.

L'ordine è quindi fisso: si spengono i ruoli, poi il soggetto; si riaccende il soggetto, poi i ruoli. Riaccendere
il soggetto non chiede niente.

#### Che cos'altro ferma lo spegnimento, e che cosa no

Oltre ai ruoli accesi, lo spegnimento lo fermano i blocchi generati dall'automazione `ATTIVO` sul soggetto
(`dbops.trgfn_prevent_deactivate_if_children`): le risorse umane attive, i titoli IVA attivi, e finché esistono le
istanze e le pratiche.

**Le parti del soggetto non lo fermano**: contatti, dati societari, indirizzi, legami dei conti, immagine. Restano col
soggetto spento e restano modificabili: il telefono di un ex fornitore si corregge.

⚠️ Il cliente, l'istituto di credito, il venditore, il distributore, il processo automatico e il gestore non hanno
un interruttore, e un ruolo nominato da un documento non si cancella: il soggetto che ha avuto uno di questi
ruoli, o un'istanza, o una pratica, non si spegne mai. È un limite voluto: un ex cliente resta un soggetto acceso
col cliente chiuso.

#### Un soggetto ha sempre un contatto

Basta un contatto, di qualunque contesto (del soggetto, di un suo ruolo, di una sua istanza), anche senza
recapiti: la regola chiede un riferimento, non che il soggetto si possa raggiungere. Si giudica in due punti,
tutti e due al COMMIT, così che l'ultimo contatto si possa sostituire nella stessa transazione:

* **alla nascita del soggetto**, `anagrafiche.trgfn_soggetti_guard_soggetto_contatti`: il soggetto si scrive per
  primo e il contatto dopo;
* **quando un contatto se ne va**, `anagrafiche.trgfn_contatti_guard_soggetto_senza_contatti`: cancellato, o
  passato a un altro soggetto. Si giudica il soggetto che il contatto lascia.

Il rifiuto è `E_SOGGETTO_NO_CONTATTI`, col bersaglio `SOGGETTO` sul soggetto giudicato
(`script.fn_bersaglio_di_riga`): chi vede il rifiuto apre il soggetto
e ne corregge i contatti. La cancellazione del soggetto porta via i suoi contatti senza giudicarli.
Due transazioni che tolgono ciascuna l'ultimo contatto di un contesto diverso dello stesso soggetto si mettono in
fila sulla riga del soggetto (`FOR NO KEY UPDATE`), e la seconda trova il soggetto senza contatti.

Una modifica del soggetto non giudica i contatti, e lo spegnimento non li tocca.

#### L'accesso segue il soggetto

«Il soggetto è attivo» è una condizione perché una veste sia utilizzabile (`script.fn_veste_utilizzabile`). Per
questo, quando il soggetto si spegne o si riaccende, `anagrafiche.trgfn_soggetti_sync_auth_user_active` riallinea
ogni credenziale che ha una veste su un suo ruolo. La veste di un ruolo spento può essere ancora accesa (un
fornitore spento col suo accesso al portale): la credenziale si spegne col soggetto, se non le resta un'altra
veste utilizzabile.
