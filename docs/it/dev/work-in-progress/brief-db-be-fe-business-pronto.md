# Brief DB, poi BE/FE — «Questo business è pronto?», e la prova che un business arriva alla fattura

> **Aperto il** 2026-12-29 · **Ultima revisione:** 2026-12-29
> **Chi scrive:** sessione DB (`dev/db-tid`), su decisione di Tid. **A chi:** Tid, team DB, poi team BE/FE.
> **Origine:** la proposta P-2 di [analisi-modello-di-estensione](analisi-modello-di-estensione.md) §4-ter, che Tid
> tiene il 2026-12-29. Ha un brief suo perché non riguarda i moduli: serve anche a chi usa solo la parte comune.
> Lo stesso giorno Tid tiene anche P-3, la prova in CI, **dopo** la pagina: è il secondo giro di questo brief (§5-bis),
> perché usa lo stesso elenco di voci.
> **Stato:** aperto, **non iniziato**. Nessun changeSet scritto.

## ⏭️ Chi riparte — aggiornato al 2026-12-29

**Riparte: Tid, che decide quando farlo.** Non è nella roadmap del 2026-12-27 (gestione operativa, negozio, privacy).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | Quando si fa, e le domande Q-BP-1 … Q-BP-3 | §4 | — |
| 2 | sessione DB | L'analisi: per ogni voce, quale funzione o vincolo dice già la regola | §3 | 1 |
| 3 | sessione DB | La vista, coi suoi pgTAP | — | 2 |
| 4 | team BE/FE | La pagina | — | 3 |
| 5 | sessione DB | Il secondo giro: la prova in CI che un business arriva alla fattura (P-3) | §5-bis | 3 |
| 6 | chi chiude | Il brief in `work-done/` | — | 4, 5 |

**Decisioni aperte di Tid:** quando si fa; Q-BP-1 … Q-BP-3 (§4). **Da committare:** questo brief.

---

## 1. Che cosa si vuole

Una pagina che per ogni azienda e ogni business risponde: **è pronto per la prima fattura? Se no, che cosa manca?**

| Azienda | Business | Pronto? | Che cosa manca |
| --- | --- | :---: | --- |
| Energia Verde | Gas | sì | — |
| Energia Verde | Negozio | no | Nessun listino con un prezzo |
| Mobili Rossi | Mobilificio | no | Tipi di listino; registro di fatturazione |

La tabella è un esempio di come si presenta, non un dato.

## 2. Perché

Per far lavorare un business su un'azienda servono più cose, scritte in posti diversi del programma. Se ne manca una,
oggi lo si scopre quando il programma ferma l'operatore, e una alla volta.

Il caso che l'ha mostrato: un'utility creata dal pannello non poteva avere listini, perché i tipi di listino ammessi
non si scrivevano da nessuna pagina
([brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md), 2026-12-29). È stato
trovato scrivendo una guida, non da un controllo.

## 3. Da dove si parte

**Le voci da controllare** sono i passi della guida
[tipo-di-business-utility](../../guide/tipo-di-business-utility.md), §«Aggiungere un business»:

1. i ruoli ammessi per il business;
2. i tipi di listino ammessi;
3. il business acceso sull'azienda;
4. un listino con almeno un prezzo;
5. un registro di fatturazione;
6. i passi della fatturazione.

⚠️ L'elenco viene dalla guida e dalla proposta: **non è ancora un censimento**. Il primo lavoro (passo 2 del piano) è
trovare, per ogni voce, la funzione, il vincolo o il guard che oggi dice la regola, e vedere se ne mancano.

**Il precedente:** `dbops.vw_articoli_a_magazzino_prontezza` chiede «il magazzino è pronto?», perché un magazzino
vuoto non dà errori. Risponde con una riga sola, sì o no. Qui serve il dettaglio di ciò che manca, per azienda e per
business.

⛔ **Il vincolo: la pagina non ricopia le regole.** Chiede alle funzioni che già rispondono. Una regola scritta due
volte prima o poi dà due risposte: la pagina dice «pronto» e il programma ferma lo stesso (regola del 2).

## 4. Le domande per Tid

- **Q-BP-1 — Chi la vede.** Il super admin soltanto, che è chi accende un business, oppure anche l'amministratore
  dell'azienda, per i suoi business.
- **Q-BP-2 — «Pronto» fin dove.** Fino alla prima fattura, com'è proposto, oppure fino al primo documento (preventivo
  o ordine), che chiede meno cose.
- **Q-BP-3 — Solo pagina, o anche spia.** Una pagina da aprire, oppure anche un avviso che suona da sé, come fa oggi il
  presidio del magazzino.

## 5. Che cosa resta fuori

- Il business in un pacchetto (P-4 dell'analisi): rimandato da Tid il 2026-12-29, a quando due business veri sono stati
  configurati a mano. Viene dopo questo brief.
- L'assistente che prepara il business (P-5): rimandato da Tid il 2026-12-29. Chiede prima questa pagina, la prova del
  §5-bis e il pacchetto (P-4).
- I moduli: quando esisteranno, «il modulo è acceso» potrà essere una voce in più. Non si predispone adesso.

## 5-bis. Il secondo giro: la prova che un business arriva alla fattura (P-3)

> Tenuta da Tid il 2026-12-29, **dopo** la pagina. Non iniziata.

**Che cosa si vuole.** Per ogni business dichiarato supportato, un test che gira in CI e fa il percorso da solo: crea
il business, lo accende su un'azienda di prova, crea cliente, listino e prezzo, fa un ordine, arriva alla fattura. Se un
passo si ferma, il test è rosso. «Supportiamo la ferramenta» diventa un'affermazione che la CI può smentire.

**La differenza con la pagina.** La pagina guarda la **configurazione di un'azienda** («ti manca il listino»). La prova
guarda il **programma** («con la configurazione giusta, il business arriva alla fattura»).

**Perché dopo la pagina.** L'analisi del §3 produce l'elenco di ciò che serve a un business. La prova costruisce i suoi
dati da quello stesso elenco: fatta prima, l'elenco si scriverebbe due volte.

**Da dove si parte.** Da «Base», il commercio generico: è il percorso che tutti i business condividono. Il test si
fabbrica i suoi soggetti, non legge quelli che trova: sul database ricostruito da zero non ce ne sono (regola zero,
corollario sui test).

**Il limite.** Prova il percorso del database. Il percorso a video resta un collaudo a mano.

⚠️ **Da verificare per prima cosa:** quanto del percorso dall'ordine alla fattura è già coperto dai pgTAP che
esistono. Se lo è in buona parte, il giro costa meno, e la prova li compone invece di riscriverli.

## 6. Brief vicini e guide verificate

**Brief vicini verificati (2026-12-29),** cercando in `work-in-progress/` «prontezza», «è pronto», «primo avvio»:
nessuno copre il tema.

| Documento | Perché non basta |
| --- | --- |
| [analisi-modello-di-estensione](analisi-modello-di-estensione.md) | È l'origine (P-2), e parla dei moduli |
| [brief-db-be-fe-tipi-di-listino-per-utility](brief-db-be-fe-tipi-di-listino-per-utility.md) | Chiude **una** delle voci, non le guarda tutte |
| [collaudo-in-app-magazzino](collaudo-in-app-magazzino.md) | Nomina la prontezza del magazzino, il precedente del §3 |

**Guide verificate:**

| Guida | Esito |
| --- | --- |
| tipo-di-business-utility, §«Aggiungere un business» | Coerente: i suoi passi sono le voci da controllare. Quando la pagina esiste, la guida la nomina |

Le altre guide vanno verificate con `scripts/guide_coinvolte.py` quando l'analisi del §3 ha l'elenco degli oggetti.

---

{% include-markdown "signature-core.md" %}
