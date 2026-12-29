#!/usr/bin/env python3
# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Guardrail CI — le forme che passano la lettura e muoiono all'apply
#
# COSA PRESIDIA. Diciannove regole scritte nella documentazione e ricadute piu'
#   volte, ognuna con la sua sede. Hanno in comune che si vedono LEGGENDO il
#   file, senza database, e che la prova a mano spesso non le prende:
#
#   sqlcheck-booleano      una sqlCheck che attende t/f/true/false: Liquibase
#                          legge un boolean come t/f, e la condizione scritta
#                          «true» non e' mai soddisfatta (linee-guida-sql §11.13)
#   punto-e-virgola        un dollar-quote chiuso e subito dopo un'altra
#                          istruzione senza `;`: e' il corpo copiato dalla doc
#                          auto-generata, che finisce con `$function$` nudo
#                          (liquibase-setup-workflow §2)
#   begin-atomic-da-solo   un `BEGIN ATOMIC` che divide il suo `sql:` con
#                          un'altra istruzione: pgjdbc dopo l'END non spezza
#                          piu', e il server rifiuta i comandi multipli
#                          (linee-guida-sql §5c)
#   log-cinque-argomenti   `fn_log_and_raise_error` chiamata con cinque
#                          argomenti: la firma variadica non si risolve, il
#                          variadico vuoto va scritto (`VARIADIC ARRAY[]::text[]`)
#                          (Messaggi di Errore e Generazione Log)
#   unique-ignorato        `where:` su `addUniqueConstraint` (Liquibase lo
#                          ignora: nasce un vincolo totale) e un change dentro
#                          `columns:` di `addColumn` (non eseguito)
#                          (linee-guida-sql §11.12)
#   messaggi-segnaposto    nel CSV dei messaggi d'errore un `%` non seguito da
#                          `s` o `%`, o un `id` ripetuto: format() solleva 22023
#                          e l'errore di dominio sparisce (Messaggi di Errore)
#   csv-fine-riga-misti    un CSV di migrations_v2 con righe che finiscono in
#                          `\r\n` e righe in `\n`: e' l'append fatto con
#                          csv.writer (CRLF di default), e la verifica di §11.2
#                          (COPY in una temp table) muore su un «ritorno carrello
#                          non quotato» (linee-guida-sql §11.2)
#   jsonb-punto-di-domanda l'operatore jsonb `?` scritto nella forma che si
#                          rompe: singolo FUORI da un dollar-quote (JDBC lo prende
#                          per un segnaposto), raddoppiato DENTRO un corpo (resta
#                          `??`). La forma che vale ovunque e' jsonb_exists()
#                          (linee-guida-sql §11.12)
#   django-alla-create     in 00_schema/20_code, un riferimento a `django.*` che si
#                          risolve alla CREATE: un `%TYPE` su una colonna django,
#                          una funzione LANGUAGE sql o una vista che lo nomina, una
#                          FK verso django. Al CREATE lo schema puo' non esistere
#                          (linee-guida-sql §5g e §11.9)
#   type-perso             un parametro o una colonna di RETURNS TABLE che nella
#                          revisione precedente della STESSA funzione era ancorato
#                          con `%TYPE` e torna a un tipo nudo senza il commento che
#                          ne dice la ragione: e' il corpo ripreso dalla doc
#                          auto-generata, che scioglie i tipi (linee-guida-sql §5g)
#   id-senza-type          un parametro o una colonna di RETURNS TABLE di nome
#                          `*_id` con un tipo nudo e senza la ragione accanto: un
#                          id e' quasi sempre il riflesso di una colonna, e si
#                          ancora con `%TYPE` (linee-guida-sql §5g; Tid 2026-11-12:
#                          la regola intera resta alla revisione, il guardrail
#                          guarda gli id)
#   cella-vuota-string     un caricatore il cui CSV ha una cella vuota in una
#                          colonna dichiarata STRING (senza defaultValue) e
#                          testo nullable nella tabella: Liquibase la scrive '',
#                          e l'assenza ha due forme. Qualunque `nullValue:` il
#                          caricatore dichiari: Liquibase lo ignora, e l'assenza
#                          si scrive `NULL` (linee-guida-sql §11.2). La
#                          nullabilita' si legge dalla doc auto-generata. Guarda
#                          tutti i caricatori, perche' un append a un CSV non fa
#                          nascere un changeSet nuovo; i casi noti stanno in
#                          CELLA_VUOTA_DEBITO, che non tiene righe morte
#   null-grafia            una cella che e' la parola null in una grafia diversa
#                          da `NULL`: il caricatore la riconosce lo stesso, ma la
#                          convenzione e' una, e chi legge il CSV senza Liquibase
#                          cerca `NULL` (linee-guida-sql §11.2)
#   nullvalue-ignorato     un caricatore che dichiara `nullValue:`: Liquibase non
#                          ha quell'attributo e lo ignora senza errore, quindi la
#                          riga dice una regola che non succede (linee-guida-sql
#                          §11.2). Il segnaposto vero e' `nullPlaceholder`, per
#                          colonna. Tutta la storia: i 210 attributi sono usciti
#                          dai changelog mergiati il 2026-11-13, a checksum
#                          invariato (brief-db-token-null-dei-seed, giro C)
#   date-trunc             `date_trunc(` nel codice di un changeSet. Su una data
#                          passa dal fuso della sessione (la variante e' su
#                          timestamptz): il mese e' script.fn_mese_di, la fine
#                          del mese script.fn_fine_mese_di. Su un istante tronca
#                          nel fuso della sessione: il giorno aziendale e'
#                          script.fn_giorno_operativo. Si ricopia da solo quando
#                          una vista viva si ricrea dalla sua definizione
#                          (linee-guida-sql §11.10)
#   fine-mese-intervallo   la fine del mese scritta con l'intervallo «1 mese -
#                          1 giorno» nel codice di un changeSet: e'
#                          script.fn_fine_mese_di anche senza date_trunc, quando
#                          il primo del mese arriva da una variabile. Non e' la
#                          regola: make_interval(months => n) - 1 giorno (fine di
#                          un periodo di n mesi) e + 1 mese (aritmetica dei mesi)
#                          (linee-guida-sql §11.10)
#   mesi-intervallo        mesi sommati con un interval nel codice di un
#                          changeSet: make_interval(months => …) o un letterale
#                          di mesi ('1 month', '1 mon'). n mesi dopo un giorno e'
#                          script.fn_mesi_dopo, i mesi di un tratto
#                          script.fn_mesi_del_tratto; su un istante si passa
#                          prima da script.fn_giorno_operativo (linee-guida-sql
#                          §11.10)
#   log-tx-id-della-riga   una funzione di log (fn_log_and_raise_error,
#                          fn_log_error_only, fn_raise_primo_motivo_se_presente,
#                          fn_log) che riceve come tx_id qualcosa che non e' NULL
#                          ne' il p_tx_id di un involucro: un NEW.tx_id o il
#                          tx_id letto da una riga e' la scrittura precedente di
#                          quella riga, non la transazione dell'errore
#                          (linee-guida-sql §5, Messaggi di Errore)
#   involucro-tx-id-della-riga  la stessa regola per chi chiama un involucro:
#                          una funzione che riceve p_tx_id e lo passa come
#                          tx_id a una funzione di log (script.fn_cliente_dal_
#                          billing_account, anagrafiche.fn_guard_indirizzi_
#                          obbligatori_*…). Gli involucri si riconoscono dalla
#                          storia dei changelog, in ordine di applicazione: non
#                          c'e' un elenco da tenere. Non vede un involucro che
#                          inoltra p_tx_id a un altro involucro invece che al log
#   pgtap-pgagent-owner  un pgTAP che legge `pgagent.*` senza
#                          `-- pgtap-runner: owner` nelle prime 80 righe: il
#                          runner lo esegue come applicazione, che sullo schema
#                          pgagent non ha USAGE (guida pgTAP)
#   seed-id-non-iscritto   un loadData/loadUpdateData il cui CSV porta la colonna
#                          `id` con numeri interi, su una tabella che non e'
#                          iscritta a dbops.seed_tabelle_per_id
#                          (80_data/sql/dbops/seed_tabelle_per_id.csv): senza
#                          la riga la sequenza dell'id non parte dalla soglia
#                          dell'installazione, e una riga nuova del CSV puo'
#                          arrivare sull'id di una riga creata dall'installazione
#                          (linee-guida-sql §11.2)
#   csv-id-sopra-soglia    un id scritto in un CSV di seed dalla soglia
#                          dell'installazione in su: 100000, oppure 10000 dove
#                          l'id e' smallint. Quei numeri li distribuisce la
#                          sequenza. ⚠️ La stessa coppia di numeri sta in
#                          dbops.fn_tabelle_id_riservato(): si cambiano insieme
#                          (linee-guida-sql §11.2)
#
# PERIMETRO. Le regole sui changelog guardano solo `changes`, mai `rollback`,
#   e un perimetro per regola: dalla storia intera quando la storia e' pulita,
#   da quando la regola e' presidiata quando un changelog mergiato la viola
#   (i file mergiati non si toccano). I CSV e i pgTAP si guardano tutti.
#
# ECCEZIONI: si DICHIARANO in testa al file (YAML, `#`; pgTAP, `--`):
#     # <regola>: ammesso — <perche', in chiaro>
#   e il cancello le stampa come debito dichiarato invece di fermarsi.
#
# ⚠️ COSA NON PRESIDIA: non e' un parser SQL. Riconosce commenti, letterali e
#   dollar-quote (scripts/_guardrail_comune.py) e cerca forme precise; un SQL
#   sbagliato in un altro modo lo vede solo il migrate.
#
# Uso (read-only, nessun database):
#   python scripts/guardrail_forme_changeset.py              # perimetro
#   python scripts/guardrail_forme_changeset.py --tutto      # storia intera, per misurare
#   python scripts/guardrail_forme_changeset.py <file>...    # solo questi (YAML, CSV o pgTAP)
# Exit 0 se pulito, 1 se trova una forma non dichiarata.
# ------------------------------------------------------------

from __future__ import annotations

import csv
import io
import re
import sys
from pathlib import Path
from typing import Callable

import yaml

# ⭐ Lettura dei changelog e primitive lessicali in un posto solo.
import _guardrail_comune as gc

PGTAP = gc.ROOT / "db" / "pgtap"
MESSAGGI = gc.BASE / "80_data" / "sql" / "config" / "messaggi_errore.csv"

Violazione = tuple[str, str]   # (dove, estratto)


# ── Regole sui changeSet ────────────────────────────────────────────────


# Scopo: le sqlCheck di un nodo di preConditions, a qualunque profondita'
#        (and/or/not le annidano).
def _sql_check(nodo) -> list[dict]:
    fuori: list[dict] = []
    if isinstance(nodo, dict):
        for k, v in nodo.items():
            if k == "sqlCheck" and isinstance(v, dict):
                fuori.append(v)
            else:
                fuori.extend(_sql_check(v))
    elif isinstance(nodo, list):
        for v in nodo:
            fuori.extend(_sql_check(v))
    return fuori


def sqlcheck_booleano(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for chk in _sql_check(cs.get("preConditions")):
        atteso = str(chk.get("expectedResult", "")).strip().lower()
        if atteso in ("t", "f", "true", "false"):
            fuori.append((f"preConditions, sqlCheck expectedResult «{chk.get('expectedResult')}»",
                          " ".join(str(chk.get("sql", "")).split())[:150]))
    return fuori


# Le parole che aprono un'istruzione nuova: dopo un dollar-quote chiuso, una di
# queste senza `;` in mezzo vuol dire che il `;` manca. `LANGUAGE`, `SET`,
# `IMMUTABLE`… dopo un corpo sono clausole della stessa istruzione, e non ci sono.
ISTRUZIONE_NUOVA_RE = re.compile(
    r"(COMMENT|GRANT|REVOKE|CREATE|ALTER|DROP|SELECT|DO|INSERT|UPDATE|DELETE|PERFORM)\b",
    re.IGNORECASE)


# Scopo: la posizione del primo carattere che non e' spazio ne' commento, da `i`.
def _salta_vuoto(sql: str, i: int) -> int:
    n = len(sql)
    while i < n:
        if sql[i].isspace():
            i += 1
        elif sql.startswith("--", i):
            fine = sql.find("\n", i)
            i = n if fine < 0 else fine
        elif sql.startswith("/*", i):
            i = gc.fine_commento_blocco(sql, i).pos
        else:
            break
    return i


def punto_e_virgola(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        for d in gc.dollar_di_primo_livello(sql):
            dopo = _salta_vuoto(sql, d.fine)
            m = ISTRUZIONE_NUOVA_RE.match(sql, dopo)
            if m:
                riga = sql.count("\n", 0, d.chiusura) + 1
                fuori.append((f"sql, riga ~{riga}: dopo il {d.tag} di chiusura comincia "
                              f"«{m.group(1)}» senza `;`",
                              sql[d.chiusura:dopo + 40].replace("\n", " ⏎ ")[:150]))
    return fuori


BEGIN_ATOMIC_RE = re.compile(r"\bBEGIN\s+ATOMIC\b", re.IGNORECASE)
CREATE_RE = re.compile(r"^CREATE\b", re.IGNORECASE)
END_FINALE_RE = re.compile(r"\bEND\s*;?\s*$", re.IGNORECASE)


def begin_atomic_da_solo(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not BEGIN_ATOMIC_RE.search(sql):
            continue
        testo = gc.spoglia(sql, prosa_dopo_is=True).strip()
        quanti = len(BEGIN_ATOMIC_RE.findall(testo))
        if not quanti:
            continue
        if quanti > 1 or not CREATE_RE.match(testo) or not END_FINALE_RE.search(testo):
            riga = testo.count("\n", 0, BEGIN_ATOMIC_RE.search(testo).start()) + 1
            fuori.append((f"sql, riga ~{riga}: il `sql:` con il BEGIN ATOMIC contiene "
                          "altre istruzioni", testo.split("\n", 1)[0][:150]))
    return fuori


CHIAMATA_LOG_RE = re.compile(r"\bfn_log_and_raise_error\s*\(", re.IGNORECASE)
FUNCTION_PRIMA_RE = re.compile(r"\bFUNCTION\s+(?:\w+\.)?$", re.IGNORECASE)


# Scopo: gli argomenti di primo livello della chiamata che apre in `i` (sulla
#        parentesi), in un testo gia' spogliato di commenti e letterali.
def _argomenti(testo: str, i: int) -> list[str]:
    profondita, inizio, fuori = 0, i + 1, []
    for j in range(i, len(testo)):
        c = testo[j]
        if c in "([":
            profondita += 1
        elif c in ")]":
            profondita -= 1
            if profondita == 0:
                fuori.append(testo[inizio:j])
                return fuori
        elif c == "," and profondita == 1:
            fuori.append(testo[inizio:j])
            inizio = j + 1
    return fuori


def log_cinque_argomenti(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not CHIAMATA_LOG_RE.search(sql):
            continue
        testo = gc.spoglia(sql, prosa_dopo_is=True)
        for m in CHIAMATA_LOG_RE.finditer(testo):
            # La firma della funzione stessa (CREATE/COMMENT/DROP FUNCTION …) non
            # e' una chiamata.
            if FUNCTION_PRIMA_RE.search(testo[max(0, m.start() - 40):m.start()]):
                continue
            argomenti = _argomenti(testo, m.end() - 1)
            if len(argomenti) == 5 and not any("VARIADIC" in a.upper() for a in argomenti):
                riga = testo.count("\n", 0, m.start()) + 1
                fuori.append((f"sql, riga ~{riga}: fn_log_and_raise_error con cinque argomenti",
                              " ".join(testo[m.start():m.start() + 150].split())))
    return fuori


CHIAMATA_LOG_TX_RE = re.compile(
    r"\b(fn_log_and_raise_error|fn_log_error_only|fn_raise_primo_motivo_se_presente|fn_log)\s*\(",
    re.IGNORECASE)
# NULL (lo prende il log), il tx_id di un involucro che lo inoltra (p_tx_id, o
# $5 in una funzione LANGUAGE sql come script.fn_log), o la transazione in corso
# chiesta per nome: le forme dicono la stessa transazione.
TX_AMMESSO_RE = re.compile(
    r"^(NULL(\s*::\s*uuid)?|p_tx_id|\$5|(dbops\.)?fn_get_or_create_session_tx_id\(\s*\))$",
    re.IGNORECASE)


# Scopo: una chiamata a una funzione di log che le passa un tx_id come quinto
#        argomento. Il tx_id di un errore e' la transazione in cui succede, e lo
#        prende il log quando riceve NULL; un NEW.tx_id, o il tx_id letto da una
#        riga, e' la transazione della scrittura precedente di quella riga
#        (D-7 di brief-db-tx-id-segue-ultima-modifica). Passa NULL, o il p_tx_id
#        di un involucro che lo inoltra.
def log_tx_id_della_riga(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not CHIAMATA_LOG_TX_RE.search(sql):
            continue
        testo = gc.spoglia(sql, prosa_dopo_is=True)
        for m in CHIAMATA_LOG_TX_RE.finditer(testo):
            # La firma della funzione di log stessa (CREATE/COMMENT/DROP FUNCTION …).
            if FIRMA_PRIMA_RE.search(testo[max(0, m.start() - 60):m.start()]):
                continue
            argomenti = _argomenti(testo, m.end() - 1)
            if len(argomenti) < 5:
                continue
            quinto = " ".join(argomenti[4].split())
            if not TX_AMMESSO_RE.match(quinto):
                riga = testo.count("\n", 0, m.start()) + 1
                fuori.append((f"sql, riga ~{riga}: {m.group(1)} riceve il tx_id «{quinto}»",
                              " ".join(testo[m.start():m.start() + 150].split())))
    return fuori


# ── involucro-tx-id-della-riga: chi chiama un involucro del log ─────────

# Gli involucri visti fin qui nella storia, in ordine di applicazione: nome
# della funzione (senza schema) -> posizione di p_tx_id fra gli argomenti in
# ingresso. Lo aggiorna main() file per file, prima delle regole, cosi' una
# regola vede le funzioni come sono a quel punto della storia.
INVOLUCRI: dict[str, int] = {}
# Le funzioni di log hanno la loro regola (log-tx-id-della-riga), e anche loro
# inoltrano p_tx_id l'una all'altra: qui non entrano. `log` e' script.log, che
# non si cerca per nome nudo (e' anche il logaritmo).
FUNZIONI_DI_LOG = frozenset({"fn_log_and_raise_error", "fn_log_error_only",
                             "fn_raise_primo_motivo_se_presente", "fn_log", "log"})
# La firma, non una chiamata: anche DROP FUNCTION IF EXISTS, che porta i tipi.
FIRMA_PRIMA_RE = re.compile(r"\bFUNCTION\s+(?:IF\s+EXISTS\s+)?(?:\w+\.)?$", re.IGNORECASE)
NOMINATO_TX_RE = re.compile(r"^p_tx_id\s*(?:=>|:=)\s*(.*)$", re.IGNORECASE | re.DOTALL)


# Scopo: le funzioni create in un blocco, come {nome senza schema: posizione di
#        p_tx_id o None}. Un involucro riceve p_tx_id e lo passa come tx_id a
#        una funzione di log; None dice che la funzione, ridefinita, non lo e'
#        (piu'). Le voci OUT non contano: non si passano nella chiamata.
def _involucri(sql: str) -> dict[str, int | None]:
    fuori: dict[str, int | None] = {}
    pulito = gc.spoglia(sql, prosa_dopo_is=True)
    if not CREATE_FUNZIONE_NOME_RE.search(pulito):
        return fuori
    for a, b in gc.istruzioni(sql):
        m = CREATE_FUNZIONE_NOME_RE.search(sql, a, b)
        if not m or not CREATE_FUNZIONE_NOME_RE.match(gc.spoglia(sql[a:b]).lstrip()):
            continue
        nome = m.group(1).replace('"', "").lower().split(".")[-1]
        posizione, ingressi = None, 0
        voci, _dopo = _voci(sql, m.end() - 1)
        for va, vb in voci:
            parole = gc.spoglia(sql[va:vb], prosa_dopo_is=False).split()
            if not parole or parole[0].upper() == "OUT":
                continue
            if parole[0].upper() in MODI:
                parole = parole[1:]
            if parole and parole[0].strip('"').lower() == "p_tx_id":
                posizione = ingressi
            ingressi += 1
        inoltra = False
        if posizione is not None:
            corpo = gc.spoglia(sql[a:b], prosa_dopo_is=True)
            for c in CHIAMATA_LOG_TX_RE.finditer(corpo):
                argomenti = _argomenti(corpo, c.end() - 1)
                if len(argomenti) >= 5 and " ".join(argomenti[4].split()).lower() == "p_tx_id":
                    inoltra = True
                    break
        fuori[nome] = posizione if inoltra and nome not in FUNZIONI_DI_LOG else None
    return fuori


# Scopo: una chiamata a un involucro del log (INVOLUCRI) che gli passa come
#        p_tx_id un tx_id di riga. L'involucro lo inoltra al log, quindi vale
#        la regola di log-tx-id-della-riga: NULL, o il p_tx_id di un altro
#        involucro. Riconosce l'argomento per posizione e per nome (=>, :=).
def involucro_tx_id_della_riga(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    if not INVOLUCRI:
        return fuori
    chiamata_re = re.compile(r"\b(" + "|".join(map(re.escape, INVOLUCRI)) + r")\s*\(",
                             re.IGNORECASE)
    for _sezione, sql in gc.blocchi_sql(cs):
        if not chiamata_re.search(sql):
            continue
        testo = gc.spoglia(sql, prosa_dopo_is=True)
        for m in chiamata_re.finditer(testo):
            # La firma dell'involucro stesso (CREATE/COMMENT/DROP FUNCTION …).
            if FIRMA_PRIMA_RE.search(testo[max(0, m.start() - 60):m.start()]):
                continue
            argomenti = [" ".join(a.split()) for a in _argomenti(testo, m.end() - 1)]
            nominati = [NOMINATO_TX_RE.match(a) for a in argomenti]
            valore = next((n.group(1).strip() for n in nominati if n), None)
            if valore is None:
                posizione = INVOLUCRI[m.group(1).lower()]
                if len(argomenti) <= posizione or "=>" in argomenti[posizione] \
                        or ":=" in argomenti[posizione]:
                    continue
                valore = argomenti[posizione]
            if not TX_AMMESSO_RE.match(valore):
                riga = testo.count("\n", 0, m.start()) + 1
                fuori.append((f"sql, riga ~{riga}: l'involucro {m.group(1)} riceve il tx_id «{valore}»",
                              " ".join(testo[m.start():m.start() + 150].split())))
    return fuori


def unique_ignorato(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for cambio in gc.cambi(cs):
        auc = cambio.get("addUniqueConstraint")
        if isinstance(auc, dict) and "where" in auc:
            fuori.append(("addUniqueConstraint con `where:`, che Liquibase ignora",
                          f"{auc.get('tableName')} ({auc.get('columnNames')}): where {auc.get('where')}"))
        ac = cambio.get("addColumn")
        if isinstance(ac, dict):
            for col in ac.get("columns") or []:
                if isinstance(col, dict):
                    estranee = [k for k in col if k != "column"]
                    if estranee:
                        fuori.append(("addColumn con un change dentro `columns:`, che non viene eseguito",
                                      f"{ac.get('tableName')}: {', '.join(estranee)}"))
    return fuori


# Scopo: l'operatore jsonb `?` nella forma che si rompe. Fuori da un dollar-quote
#        JDBC prende un `?` singolo per un segnaposto, e va raddoppiato; dentro un
#        corpo il raddoppio resta letterale. Un dollar-quote dopo IS e' prosa.
def jsonb_punto_di_domanda(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori: list[Violazione] = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if "?" not in sql:
            continue
        pezzi_fuori: list[tuple[int, str]] = []
        corpi: list[tuple[int, str]] = []
        inizio = 0
        for d in gc.dollar_di_primo_livello(sql):
            pezzi_fuori.append((inizio, sql[inizio:d.apertura]))
            if not gc.IS_PRIMA_RE.search(gc.spoglia(sql[:d.apertura]).rstrip()):
                corpi.append((d.corpo, sql[d.corpo:d.chiusura]))
            inizio = d.fine
        pezzi_fuori.append((inizio, sql[inizio:]))
        for base, pezzo, vietato, dove in (
                [(b, t, 1, "fuori da un dollar-quote: JDBC lo prende per un segnaposto")
                 for b, t in pezzi_fuori]
                + [(b, t, 2, "dentro un corpo: il raddoppio resta `??`") for b, t in corpi]):
            pulito = gc.spoglia(pezzo, prosa_dopo_is=True)
            for m in re.finditer(r"\?+", pulito):
                if len(m.group(0)) == vietato:
                    riga = sql.count("\n", 0, base) + pulito.count("\n", 0, m.start()) + 1
                    fuori.append((f"sql, riga ~{riga}: `{m.group(0)}` {dove}; si scrive jsonb_exists()",
                                  pulito.split("\n")[pulito.count("\n", 0, m.start())].strip()[:150]))
    return fuori


DJANGO_TYPE_RE = re.compile(r"\bdjango\.\w+\.\w+%TYPE", re.IGNORECASE)
DJANGO_RE = re.compile(r"\bdjango\.\w+", re.IGNORECASE)
CREATE_FUNZIONE_RE = re.compile(r"^\s*CREATE\s+(?:OR\s+REPLACE\s+)?(?:FUNCTION|PROCEDURE)\b", re.IGNORECASE)
CREATE_VISTA_RE = re.compile(r"^\s*CREATE\s+(?:OR\s+REPLACE\s+)?(?:MATERIALIZED\s+)?VIEW\b", re.IGNORECASE)
LANGUAGE_SQL_RE = re.compile(r"\bLANGUAGE\s+sql\b", re.IGNORECASE)
FK_DJANGO_RE = re.compile(r"\bREFERENCES\s+django\.", re.IGNORECASE)


def django_alla_create(cs: dict, percorso: Path) -> list[Violazione]:
    try:
        fase = percorso.relative_to(gc.BASE).parts[0]
    except ValueError:
        fase = "00_schema" if "00_schema" in percorso.parts else (
            "20_code" if "20_code" in percorso.parts else "")
    if fase not in ("00_schema", "20_code"):
        return []
    fuori: list[Violazione] = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not DJANGO_RE.search(sql):
            continue
        for a, b in gc.istruzioni(sql):
            pulito = gc.spoglia(sql[a:b], prosa_dopo_is=True)
            if not DJANGO_RE.search(pulito):
                continue
            motivo = None
            if DJANGO_TYPE_RE.search(pulito):
                motivo = "`%TYPE` su una colonna di django"
            elif CREATE_FUNZIONE_RE.search(pulito) and LANGUAGE_SQL_RE.search(pulito):
                motivo = "una funzione LANGUAGE sql che nomina django"
            elif CREATE_VISTA_RE.search(pulito):
                motivo = "una vista che nomina django"
            elif FK_DJANGO_RE.search(pulito):
                motivo = "una FK verso django fuori da 90_end"
            if motivo:
                testa = len(sql[a:b]) - len(sql[a:b].lstrip())
                riga = sql.count("\n", 0, a + testa) + 1
                fuori.append((f"sql, istruzione da riga ~{riga}: {motivo}",
                              " ".join(pulito.split())[:150]))
    return fuori


# ── type-perso: la storia delle firme, in ordine di applicazione ─────────

CREATE_FUNZIONE_NOME_RE = re.compile(
    r"\bCREATE\s+(?:OR\s+REPLACE\s+)?FUNCTION\s+([\w.\"]+)\s*\(", re.IGNORECASE)
RETURNS_TABLE_RE = re.compile(r"\s*RETURNS\s+TABLE\s*\(", re.IGNORECASE)
MODI = ("IN", "OUT", "INOUT", "VARIADIC")

Firma = dict[str, tuple[bool, bool]]   # voce -> (ha %TYPE, ha la ragione accanto)


# Scopo: le voci fra le parentesi che aprono in `i`, come (inizio, fine) nel
#        testo ORIGINALE, saltando commenti, letterali e dollar-quote.
def _voci(sql: str, i: int) -> tuple[list[tuple[int, int]], int]:
    profondita, inizio, fuori, j, n = 0, i + 1, [], i, len(sql)
    while j < n:
        if sql.startswith("--", j):
            fine = sql.find("\n", j)
            j = n if fine < 0 else fine
            continue
        if sql.startswith("/*", j):
            j = gc.fine_commento_blocco(sql, j).pos
            continue
        if sql[j] == "'":
            j = gc.fine_letterale(sql, j).pos
            continue
        c = sql[j]
        if c == "(":
            profondita += 1
        elif c == ")":
            profondita -= 1
            if profondita == 0:
                fuori.append((inizio, j))
                return fuori, j + 1
        elif c == "," and profondita == 1:
            fuori.append((inizio, j))
            inizio = j + 1
        j += 1
    return fuori, n


# Scopo: (nome della voce, ha %TYPE, ha la ragione accanto) per una voce della
#        firma. La ragione e' un commento sulla stessa riga del nome, o una riga
#        di solo commento subito sopra.
def _voce(sql: str, a: int, b: int, saltare_modo: bool) -> tuple[str, bool, bool] | None:
    testo = gc.spoglia(sql[a:b], prosa_dopo_is=False)
    parole = testo.split()
    if saltare_modo and parole and parole[0].upper() in MODI:
        parole = parole[1:]
    if len(parole) < 2:
        return None
    nome = parole[0].strip('"').lower()
    m = re.search(r"\b" + re.escape(parole[0]) + r"\b", sql[a:b])
    pos = a + (m.start() if m else 0)
    righe = sql.split("\n")
    r = sql.count("\n", 0, pos)
    ragione = "--" in righe[r] or (r > 0 and righe[r - 1].strip().startswith("--"))
    return nome, "%TYPE" in testo.upper(), ragione


# Scopo: le firme delle funzioni create in un blocco, come {nome: Firma}.
def _firme(sql: str) -> dict[str, Firma]:
    fuori: dict[str, Firma] = {}
    pulito = gc.spoglia(sql, prosa_dopo_is=True)
    if not CREATE_FUNZIONE_NOME_RE.search(pulito):
        return fuori
    for a, b in gc.istruzioni(sql):
        m = CREATE_FUNZIONE_NOME_RE.search(sql, a, b)
        if not m or not CREATE_FUNZIONE_NOME_RE.match(gc.spoglia(sql[a:b]).lstrip()):
            continue
        nome = m.group(1).replace('"', "").lower()
        firma: Firma = {}
        voci, dopo = _voci(sql, m.end() - 1)
        for va, vb in voci:
            v = _voce(sql, va, vb, saltare_modo=True)
            if v:
                firma["parametro " + v[0]] = (v[1], v[2])
        rt = RETURNS_TABLE_RE.match(sql, dopo)
        if rt:
            colonne, _ = _voci(sql, rt.end() - 1)
            for va, vb in colonne:
                v = _voce(sql, va, vb, saltare_modo=False)
                if v:
                    firma["colonna " + v[0]] = (v[1], v[2])
        fuori[nome] = firma
    return fuori


# Scopo: le voci `*_id` con un tipo nudo e senza ragione accanto.
def id_senza_type(firme_ora: dict[str, Firma]) -> list[Violazione]:
    fuori: list[Violazione] = []
    for nome, ora in firme_ora.items():
        nudi = [voce for voce, (ancorato, ragione) in ora.items()
                if voce.endswith("_id") and not ancorato and not ragione]
        if nudi:
            fuori.append((f"{nome}: un id con tipo nudo, senza %TYPE ne' ragione accanto",
                          ", ".join(nudi)[:150]))
    return fuori


# Scopo: le voci che nella firma precedente della stessa funzione erano ancorate
#        con %TYPE e ora sono tipi nudi, senza ragione accanto.
def type_perso(firme_prima: dict[str, Firma], firme_ora: dict[str, Firma]) -> list[Violazione]:
    fuori: list[Violazione] = []
    for nome, ora in firme_ora.items():
        prima = firme_prima.get(nome)
        if not prima:
            continue
        persi = [voce for voce, (ancorato, _r) in prima.items()
                 if ancorato and voce in ora and not ora[voce][0] and not ora[voce][1]]
        if persi:
            fuori.append((f"{nome}: perso il %TYPE della revisione precedente",
                          ", ".join(persi)[:150]))
    return fuori


# ── cella-vuota-string, null-grafia ─────────────────────────────────────

# ⚠️ Liquibase 5.0.4 NON ha un attributo `nullValue` su loadData/loadUpdateData
#   e lo ignora senza errore (misurato il 2026-11-12, brief-db-token-null-dei-seed
#   §1): una cella vuota su una colonna STRING e' '' sotto qualunque nullValue, e
#   la parola null, in ogni grafia, e' NULL. Per questo la regola guarda tutti i
#   caricatori, non solo quelli con `nullValue: ""` (la forma di prima, che non
#   vedeva i casi sotto `nullValue: "NULL"`).
#
# I caricatori che oggi scrivono '' in una colonna testo nullable: debito noto,
# con la decisione che lo chiude. Una riga che non viola piu' e' una riga morta, e
# il cancello la segnala: si toglie nello stesso giro in cui si corregge il mirror.
# Un caso nuovo si corregge, non si registra qui.
# Vuoto dal 2026-11-13: le ultime due righe (sistema_codici.separatore, dove '' e'
#   il valore) sono uscite quando la doc rigenerata ha detto NOT NULL, dopo
#   90_end/20261112-53 (brief-db-token-null-dei-seed D1).
CELLA_VUOTA_DEBITO: dict[str, str] = {}
COLONNA_DOC_RE = re.compile(r"^\|\s*(\w+)\s*\|\s*([^|]+?)\s*\|\s*(YES|NO)\s*\|")
TESTO_RE = re.compile(r"^(text|character varying|varchar|character|char)\b", re.IGNORECASE)


# Scopo: le colonne di TESTO nullable di una tabella, dalla doc auto-generata
#        (solo li' una cella vuota diventa ''); None se la pagina non c'e'.
def _nullable(schema: str, tabella: str) -> dict[str, bool] | None:
    pagina = gc.ROOT / "docs" / "it" / "dbzero" / schema / "tabelle" / f"{tabella}.md"
    if not pagina.exists():
        return None
    fuori: dict[str, bool] = {}
    for riga in pagina.read_text(encoding="utf-8").split("\n"):
        m = COLONNA_DOC_RE.match(riga)
        if m:
            fuori[m.group(1)] = m.group(3) == "YES" and bool(TESTO_RE.match(m.group(2)))
    return fuori


# Scopo: i caricatori di un changeSet, ciascuno col suo CSV.
def _caricatori(cs: dict, percorso: Path) -> list[tuple[str, dict, Path]]:
    fuori: list[tuple[str, dict, Path]] = []
    for cambio in gc.cambi(cs):
        for tipo in ("loadData", "loadUpdateData"):
            ld = cambio.get(tipo)
            if not isinstance(ld, dict) or not ld.get("file"):
                continue
            csv_path = (percorso.parent / ld["file"]) if ld.get("relativeToChangelogFile") \
                else (gc.ROOT / "db" / "changelog" / ld["file"])
            fuori.append((tipo, ld, csv_path))
    return fuori


def cella_vuota_string(cs: dict, percorso: Path) -> list[Violazione]:
    fuori: list[Violazione] = []
    for tipo, ld, csv_path in _caricatori(cs, percorso):
        nullable = _nullable(ld.get("schemaName", "public"), ld.get("tableName", ""))
        if not csv_path.exists() or nullable is None:
            continue
        # Una colonna con defaultValue prende il default sulla cella vuota.
        stringhe = {c["name"] for col in ld.get("columns") or [] if isinstance(col, dict)
                    for c in [col.get("column")]
                    if isinstance(c, dict) and str(c.get("type", "")).upper() == "STRING"
                    and not any(str(k).startswith("defaultValue") for k in c)}
        with csv_path.open(encoding="utf-8", newline="") as fh:
            vuote = sorted({col for r in csv.DictReader(fh) for col, v in r.items()
                            if v == "" and col in stringhe and nullable.get(col)})
        if vuote:
            fuori.append((f"{tipo} di {ld.get('schemaName')}.{ld.get('tableName')}: celle vuote in "
                          "colonne STRING testo nullable, scritte come '' (l'assenza si scrive NULL)",
                          ", ".join(vuote)[:150]))
    return fuori


def null_grafia(cs: dict, percorso: Path) -> list[Violazione]:
    fuori: list[Violazione] = []
    for tipo, ld, csv_path in _caricatori(cs, percorso):
        if not csv_path.exists():
            continue
        with csv_path.open(encoding="utf-8", newline="") as fh:
            colonne = sorted({col for r in csv.DictReader(fh) for col, v in r.items()
                              if isinstance(v, str) and v.lower() == "null" and v != "NULL"})
        if colonne:
            fuori.append((f"{tipo} di {ld.get('schemaName')}.{ld.get('tableName')}: la parola null "
                          "scritta in una grafia diversa da NULL", ", ".join(colonne)[:150]))
    return fuori


# ⭐ Le due soglie di dbops.fn_tabelle_id_riservato(): sotto, l'id e' del
#   programma (i CSV); da li' in su dell'installazione (la sequenza). Il cancello
#   non ha un database: chi cambia una soglia nella funzione la cambia anche qui.
PRIMO_ID_INSTALLAZIONE = 100000
PRIMO_ID_INSTALLAZIONE_SMALLINT = 10000
REGISTRO_SEED_PER_ID = gc.BASE / "80_data" / "sql" / "dbops" / "seed_tabelle_per_id.csv"
# Tabelle con un caricamento per id nella storia e poi ritirate (DROP TABLE): i
#   changelog mergiati non si toccano, e una tabella che non esiste non si
#   iscrive (il pgTAP dbops/test-id-riservato-seed-per-id-v1 la darebbe rossa).
SEED_PER_ID_RITIRATE: dict[tuple[str, str], str] = {
    ("config", "scope_policy"): "ritirata da 80_data/20261224-20",
}
INTERO_RE = re.compile(r"^\d+$")
_iscritte_cache: set[tuple[str, str]] | None = None


# Scopo: le tabelle iscritte al registro dei seed per id, dal suo CSV.
def _iscritte() -> set[tuple[str, str]]:
    global _iscritte_cache
    if _iscritte_cache is None:
        _iscritte_cache = set()
        if REGISTRO_SEED_PER_ID.exists():
            with REGISTRO_SEED_PER_ID.open(encoding="utf-8", newline="") as fh:
                _iscritte_cache = {(r.get("schema_name", ""), r.get("table_name", ""))
                                   for r in csv.DictReader(fh)}
    return _iscritte_cache


# Scopo: gli id interi che il CSV di un caricatore scrive ([] se non porta la
#        colonna `id`, o se la porta non intera: un uuid non ha una sequenza).
def _id_del_csv(csv_path: Path) -> list[int]:
    if not csv_path.exists():
        return []
    with csv_path.open(encoding="utf-8", newline="") as fh:
        lettore = csv.DictReader(fh)
        if "id" not in (lettore.fieldnames or []):
            return []
        return [int(v) for r in lettore for v in [(r.get("id") or "").strip()] if INTERO_RE.match(v)]


# Scopo: la soglia dell'installazione per l'id di una tabella. Il tipo si legge
#        dalla doc auto-generata; ⚠️ senza la pagina (tabella nata in questo
#        giro, doc non ancora rigenerata) vale la soglia piu' bassa: il
#        cancello chiude, non apre.
def _primo_id_installazione(schema: str, tabella: str) -> int:
    pagina = gc.ROOT / "docs" / "it" / "dbzero" / schema / "tabelle" / f"{tabella}.md"
    if not pagina.exists():
        return PRIMO_ID_INSTALLAZIONE_SMALLINT
    for riga in pagina.read_text(encoding="utf-8").split("\n"):
        m = COLONNA_DOC_RE.match(riga)
        if m and m.group(1) == "id":
            return (PRIMO_ID_INSTALLAZIONE_SMALLINT if m.group(2).strip().lower() == "smallint"
                    else PRIMO_ID_INSTALLAZIONE)
    return PRIMO_ID_INSTALLAZIONE_SMALLINT


def seed_id_non_iscritto(cs: dict, percorso: Path) -> list[Violazione]:
    fuori: list[Violazione] = []
    for tipo, ld, csv_path in _caricatori(cs, percorso):
        chiave = (str(ld.get("schemaName", "public")), str(ld.get("tableName", "")))
        if chiave in SEED_PER_ID_RITIRATE or chiave in _iscritte() or not _id_del_csv(csv_path):
            continue
        fuori.append((f"{tipo} di {chiave[0]}.{chiave[1]}: il CSV scrive l'id e la tabella non e' "
                      "iscritta a dbops.seed_tabelle_per_id",
                      f"aggiungere la riga {chiave[0]},{chiave[1]} a {gc.rel(REGISTRO_SEED_PER_ID)}"))
    return fuori


def csv_id_sopra_soglia(cs: dict, percorso: Path) -> list[Violazione]:
    fuori: list[Violazione] = []
    for tipo, ld, csv_path in _caricatori(cs, percorso):
        ids = _id_del_csv(csv_path)
        if not ids:
            continue
        schema, tabella = str(ld.get("schemaName", "public")), str(ld.get("tableName", ""))
        soglia = _primo_id_installazione(schema, tabella)
        alti = sorted(i for i in ids if i >= soglia)
        if alti:
            fuori.append((f"{tipo} di {schema}.{tabella}: {len(alti)} id del CSV dalla soglia "
                          f"dell'installazione ({soglia}) in su: quei numeri li distribuisce la sequenza",
                          ", ".join(str(i) for i in alti[:8])))
    return fuori


def nullvalue_ignorato(cs: dict, percorso: Path) -> list[Violazione]:
    return [(f"{tipo} di {ld.get('schemaName')}.{ld.get('tableName')}: `nullValue:` non esiste "
             "per Liquibase (lo ignora): l'assenza si scrive NULL nella cella", f"nullValue: {ld['nullValue']!r}")
            for tipo, ld, _csv in _caricatori(cs, percorso) if "nullValue" in ld]


DATE_TRUNC_RE = re.compile(r"\bdate_trunc\s*\(", re.IGNORECASE)

# La fine del mese scritta con l'intervallo: un letterale «1 mese - 1 giorno»,
# oppure «1 mese» seguito da «- 1 giorno». Le stesse due espressioni del
# presidio vivo (script/test-mese-di-un-giorno-v1, 19), che coprono anche le
# grafie stampate da PostgreSQL ('1 mon -1 days'::interval).
FINE_MESE_INTERVALLO_RE = (
    re.compile(r"'\s*1\s*mon(th)?s?\s*-\s*1\s*days?\s*'", re.IGNORECASE),
    re.compile(r"'\s*1\s*mon(th)?s?\s*'(\s*::\s*interval)?\s*\)?\s*-\s*(interval\s*)?'\s*1\s*days?\s*'",
               re.IGNORECASE),
)


# Scopo: il codice di un blocco SQL senza commenti e senza la prosa dei
#        COMMENT (letterale o dollar-quote subito dopo IS), ma con i
#        letterali del codice: e' gc.spoglia, che invece li toglie tutti.
#        Serve alle regole che cercano un letterale (un intervallo); le righe
#        restano al loro posto.
def _codice_con_letterali(sql: str) -> str:
    fuori: list[str] = []
    i, n = 0, len(sql)
    while i < n:
        if sql.startswith("--", i):
            fine = sql.find("\n", i)
            i = n if fine < 0 else fine
            continue
        if sql.startswith("/*", i):
            f = gc.fine_commento_blocco(sql, i)
            fuori.append("\n" * sql.count("\n", i, f.pos))
            i = f.pos
            continue
        prosa = gc.IS_PRIMA_RE.search("".join(fuori).rstrip()) is not None
        if sql[i] == "$":
            m = gc.DOLLAR_RE.match(sql, i)
            if m:
                if prosa:
                    dq = gc.dollar_quote(sql, i)
                    assert dq is not None
                    fine = dq[1].pos
                    fuori.append("\n" * sql.count("\n", i, fine))
                    i = fine
                    continue
                fuori.append(m.group(0))
                i = m.end()
                continue
        if sql[i] == "'":
            f = gc.fine_letterale(sql, i)
            fine = f.pos if f.chiuso else n
            fuori.append("\n" * sql.count("\n", i, fine) if prosa else sql[i:fine])
            i = fine
            continue
        m = gc.SPECIALE_RE.search(sql, i + 1)
        fine = n if m is None else m.start()
        fuori.append(sql[i:fine])
        i = fine
    return "".join(fuori)


# Sommare mesi per conto proprio: make_interval(months => …) o un intervallo
# di mesi ('1 month', '12 months', '1 mon'). Le stesse espressioni del
# presidio vivo (script/test-mesi-dal-calendario-v1, 16). La fine del mese
# ('1 month - 1 day') e' l'altra regola: questa non la prende.
MESI_INTERVALLO_RE = (
    re.compile(r"make_interval\s*\([^)]*\bmonths\s*=>", re.IGNORECASE),
    re.compile(r"'\s*[-+]?\d+\s*mon(th)?s?\s*'", re.IGNORECASE),
)


def mesi_intervallo(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not re.search(r"mon", sql, re.IGNORECASE):
            continue
        testo = _codice_con_letterali(sql)
        righe = sql.split("\n")
        for regola in MESI_INTERVALLO_RE:
            for m in regola.finditer(testo):
                riga = testo.count("\n", 0, m.start()) + 1
                fuori.append((f"sql, riga ~{riga}: mesi sommati con un interval — n mesi dopo un "
                              "giorno e' script.fn_mesi_dopo, i mesi di un tratto "
                              "script.fn_mesi_del_tratto; un istante passa prima da "
                              "script.fn_giorno_operativo (linee-guida-sql §11.10)",
                              righe[riga - 1].strip()[:150] if riga <= len(righe) else ""))
    return fuori


def fine_mese_intervallo(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not re.search(r"mon", sql, re.IGNORECASE):
            continue
        testo = _codice_con_letterali(sql)
        righe = sql.split("\n")
        for regola in FINE_MESE_INTERVALLO_RE:
            for m in regola.finditer(testo):
                riga = testo.count("\n", 0, m.start()) + 1
                fuori.append((f"sql, riga ~{riga}: la fine del mese scritta come «1 mese - 1 giorno» — "
                              "e' script.fn_fine_mese_di, anche quando il primo del mese arriva da "
                              "una variabile (linee-guida-sql §11.10)",
                              righe[riga - 1].strip()[:150] if riga <= len(righe) else ""))
    return fuori


def date_trunc_nel_codice(cs: dict, _percorso: Path) -> list[Violazione]:
    fuori = []
    for _sezione, sql in gc.blocchi_sql(cs):
        if not DATE_TRUNC_RE.search(sql):
            continue
        # Commenti, letterali e prosa dei COMMENT tolti: resta la sola chiamata
        # nel codice. Il primo argomento ('month', 'day'…) e' un letterale e
        # sparisce con gli altri, quindi la regola guarda ogni unita'.
        testo = gc.spoglia(sql, prosa_dopo_is=True)
        righe = sql.split("\n")
        for m in DATE_TRUNC_RE.finditer(testo):
            riga = testo.count("\n", 0, m.start()) + 1
            fuori.append((f"sql, riga ~{riga}: date_trunc nel codice — il mese di un giorno e' "
                          "script.fn_mese_di, la fine del mese script.fn_fine_mese_di; un "
                          "istante passa prima da script.fn_giorno_operativo",
                          righe[riga - 1].strip()[:150] if riga <= len(righe) else ""))
    return fuori


# (nome, regola, inizio del perimetro; None = tutta la storia)
REGOLE_CHANGESET: list[tuple[str, Callable[[dict, Path], list[Violazione]], tuple[int, int] | None]] = [
    ("sqlcheck-booleano", sqlcheck_booleano, None),
    ("punto-e-virgola", punto_e_virgola, None),
    ("begin-atomic-da-solo", begin_atomic_da_solo, None),
    ("nullvalue-ignorato", nullvalue_ignorato, None),
    # Storia intera: il registro e' nato con tutte le tabelle gia' seminate per id.
    ("seed-id-non-iscritto", seed_id_non_iscritto, None),
    ("csv-id-sopra-soglia", csv_id_sopra_soglia, None),
    # ⚠️ Due regole partono da oggi: changelog mergiati le violano, e le revisioni
    #   successive degli stessi oggetti le hanno gia' corrette.
    ("log-cinque-argomenti", log_cinque_argomenti, (20261112, 1)),
    ("unique-ignorato", unique_ignorato, (20261112, 1)),
    # ⚠️ Anche queste due partono da oggi, per lo stesso motivo.
    ("jsonb-punto-di-domanda", jsonb_punto_di_domanda, (20261112, 31)),
    ("django-alla-create", django_alla_create, (20261112, 31)),
    # ⚠️ Parte dal primo changeSet dopo i due BB (20261114-82, -83): le viste e le
    #   funzioni vive le ritirano i giri di brief-db-mese-di-un-giorno, e i
    #   changelog mergiati non si toccano.
    ("date-trunc", date_trunc_nel_codice, (20261114, 84)),
    # ⚠️ Parte dal giro 5 di brief-db-mese-di-un-giorno (20261115-59), che ritira
    #   l'ultima copia viva; 20261115-18 la porta ancora, ed e' mergiato.
    ("fine-mese-intervallo", fine_mese_intervallo, (20261115, 59)),
    # ⚠️ Parte dal giro 6 (20261115-62), che ritira l'ultima aritmetica dei
    #   mesi viva (fn_canone_periodi, -64); i changelog mergiati la portano.
    ("mesi-intervallo", mesi_intervallo, (20261115, 62)),
    # ⚠️ Parte dal primo changeSet dopo D-7 (Tid 2026-11-29): i changelog
    #   mergiati non si toccano; i corpi vivi li ha corretti la bonifica
    #   (brief-db-tx-id-dei-guard, chiusa il 2026-12-04).
    ("log-tx-id-della-riga", log_tx_id_della_riga, (20261128, 34)),
    # ⚠️ Parte da 20261204-12, che corregge i primi chiamanti (D-TG-2 di
    #   brief-db-tx-id-dei-guard): gli altri vivi li ha corretti il 20261204-16,
    #   e i changelog mergiati non si toccano.
    ("involucro-tx-id-della-riga", involucro_tx_id_della_riga, (20261204, 12)),
]

# type-perso e id-senza-type partono da oggi: la storia ne ha centinaia.
INIZIO_TYPE_PERSO = (20261112, 31)


# Scopo: l'ordine di applicazione di un changelog: data, numero, nome.
def _ordine(percorso: Path) -> tuple[int, int, str]:
    m = gc.FILENAME_RE.match(percorso.name)
    return (int(m.group(1)), int(m.group(2)), percorso.name) if m else (0, 0, percorso.name)


# ── Regole sui file ─────────────────────────────────────────────────────


SEGNAPOSTO_RE = re.compile(r"%(.?)")


def messaggi_segnaposto(percorso: Path) -> list[Violazione]:
    testo = percorso.read_text(encoding="utf-8")
    fuori: list[Violazione] = []
    visti: dict[str, int] = {}
    for n, riga in enumerate(csv.DictReader(io.StringIO(testo)), start=2):
        ident = (riga.get("id") or "").strip()
        if ident:
            if ident in visti:
                fuori.append((f"riga {n}: id {ident} ripetuto (gia' a riga {visti[ident]})",
                              riga.get("codice") or ""))
            else:
                visti[ident] = n
        messaggio = riga.get("messaggio") or ""
        i = 0
        while i < len(messaggio):
            if messaggio[i] == "%":
                seguito = messaggio[i + 1:i + 2]
                if seguito in ("s", "%"):
                    i += 2
                    continue
                fuori.append((f"riga {n}: segnaposto «%{seguito}» non valido per format()",
                              f"{riga.get('codice')}: {messaggio[:120]}"))
                break
            i += 1
    return fuori


def csv_fine_riga_misti(percorso: Path) -> list[Violazione]:
    righe = percorso.read_bytes().split(b"\n")
    if righe and righe[-1] == b"":
        righe.pop()
    crlf = [n for n, r in enumerate(righe, start=1) if r.endswith(b"\r")]
    if not crlf or len(crlf) == len(righe):
        return []
    return [(f"{len(crlf)} righe su {len(righe)} finiscono in \\r\\n, la prima e' la {crlf[0]}",
             "fine riga di un file solo: csv.writer va aperto con lineterminator='\\n'")]


PGAGENT_RE = re.compile(r"\bpgagent\.\w+", re.IGNORECASE)
RUNNER_OWNER_RE = re.compile(r"^--\s*pgtap-runner:\s*owner\s*$", re.MULTILINE)


def pgtap_pgagent_owner(percorso: Path) -> list[Violazione]:
    testo = percorso.read_text(encoding="utf-8")
    if not PGAGENT_RE.search(testo):
        return []
    codice = gc.spoglia(testo, prosa_dopo_is=True)
    m = PGAGENT_RE.search(codice)
    if not m:
        return []
    testa = "\n".join(testo.split("\n")[:80])
    if RUNNER_OWNER_RE.search(testa):
        return []
    riga = codice.count("\n", 0, m.start()) + 1
    return [(f"riga {riga}: legge {m.group(0)} senza `-- pgtap-runner: owner` nelle prime 80 righe",
             testo.split("\n")[riga - 1].strip()[:150])]


# ── Il giro ─────────────────────────────────────────────────────────────


# Scopo: il motivo dichiarato per `regola` in testa al file (YAML con `#`,
#        pgTAP con `--`), oppure None.
def _dichiarato(testo: str, regola: str) -> str | None:
    return gc.marcatore(testo, regola) or gc.marcatore(
        re.sub(r"^--", "#", testo, flags=re.MULTILINE), regola)


def main() -> int:
    argomenti = sys.argv[1:]
    tutto = "--tutto" in argomenti
    espliciti = [Path(a).resolve() for a in argomenti if a != "--tutto"]

    trovate: list[tuple[str, str, str, str]] = []   # (regola, file, dove, estratto)
    dichiarate: list[tuple[str, str, str, int]] = []
    esaminati = 0

    def registra(regola: str, percorso: Path, viol: list[Violazione]) -> None:
        if not viol:
            return
        rel = gc.rel(percorso)
        motivo = _dichiarato(percorso.read_text(encoding="utf-8", errors="replace"), regola)
        if motivo:
            dichiarate.append((regola, rel, motivo, len(viol)))
            return
        for dove, estratto in viol:
            trovate.append((regola, rel, dove, estratto))

    # I changelog: un perimetro per regola, su un solo giro dei file.
    yaml_espliciti = [p for p in espliciti if p.suffix.lower() in (".yaml", ".yml")]
    if yaml_espliciti or not espliciti:
        # ⭐ Tutta la storia, in ordine di applicazione: type-perso confronta ogni
        #   firma con la revisione precedente della stessa funzione, anche quando
        #   si esaminano solo i file passati.
        storia = sorted(gc.file_changelog(["--tutto"], None), key=_ordine)
        da_esaminare = set(yaml_espliciti) if yaml_espliciti else None
        percorsi = sorted(set(storia) | set(yaml_espliciti), key=_ordine)
        firme: dict[str, Firma] = {}
        nv_visti: set[str] = set()
        for percorso in percorsi:
            m = gc.FILENAME_RE.match(percorso.name)
            chiave = (int(m.group(1)), int(m.group(2))) if m else None
            try:
                changeset = gc.changeset(percorso)
            except yaml.YAMLError as exc:
                print(f"❌ YAML illeggibile: {percorso}\n   {exc}", file=sys.stderr)
                return 1
            in_esame = da_esaminare is None or percorso in da_esaminare
            firme_ora: dict[str, Firma] = {}
            for cs in changeset:
                for _sezione, sql in gc.blocchi_sql(cs):
                    firme_ora.update(_firme(sql))
                    for nome, posizione in _involucri(sql).items():
                        if posizione is None:
                            INVOLUCRI.pop(nome, None)
                        else:
                            INVOLUCRI[nome] = posizione
            if in_esame:
                esaminati += 1
                if yaml_espliciti or tutto or (chiave is not None and chiave >= INIZIO_TYPE_PERSO):
                    registra("type-perso", percorso, type_perso(firme, firme_ora))
                    registra("id-senza-type", percorso, id_senza_type(firme_ora))
            firme.update(firme_ora)
            if not in_esame:
                continue
            viol_nv: list[Violazione] = []
            viol_grafia: list[Violazione] = []
            for cs in changeset:
                viol_nv.extend(cella_vuota_string(cs, percorso))
                viol_grafia.extend(null_grafia(cs, percorso))
            registra("null-grafia", percorso, viol_grafia)
            if percorso.name in CELLA_VUOTA_DEBITO:
                if viol_nv:
                    dichiarate.append(("cella-vuota-string", gc.rel(percorso),
                                       "debito noto, " + CELLA_VUOTA_DEBITO[percorso.name], len(viol_nv)))
                elif not yaml_espliciti:
                    trovate.append(("cella-vuota-string", gc.rel(percorso),
                                    "riga morta di CELLA_VUOTA_DEBITO: il mirror non scrive piu' ''",
                                    "togliere la riga dal registro"))
                nv_visti.add(percorso.name)
            else:
                registra("cella-vuota-string", percorso, viol_nv)
            for nome, regola, inizio in REGOLE_CHANGESET:
                if not (yaml_espliciti or tutto or inizio is None
                        or (chiave is not None and chiave >= inizio)):
                    continue
                viol: list[Violazione] = []
                for cs in changeset:
                    viol.extend(regola(cs, percorso))
                registra(nome, percorso, viol)

    # I file: CSV dei changelog e pgTAP.
    if espliciti:
        csv_file = [p for p in espliciti if p.suffix.lower() == ".csv"]
        pgtap_file = [p for p in espliciti if p.suffix.lower() == ".sql"]
    else:
        csv_file = sorted(gc.BASE.rglob("*.csv"))
        pgtap_file = sorted(PGTAP.rglob("*.sql"))
    for percorso in csv_file:
        esaminati += 1
        registra("csv-fine-riga-misti", percorso, csv_fine_riga_misti(percorso))
        if percorso.name == MESSAGGI.name:
            registra("messaggi-segnaposto", percorso, messaggi_segnaposto(percorso))
    for percorso in pgtap_file:
        esaminati += 1
        registra("pgtap-pgagent-owner", percorso, pgtap_pgagent_owner(percorso))

    for regola, rel, motivo, quante in dichiarate:
        print(f"⚠️  debito dichiarato [{regola}] ({quante}): {rel}\n    motivo: {motivo}")

    if not trovate:
        print(f"✅ guardrail forme dei changeSet: {esaminati} file esaminati, nessuna forma "
              "che muore all'apply")
        return 0

    print(f"❌ {len(trovate)} forme che muoiono all'apply (o che Liquibase ignora)\n",
          file=sys.stderr)
    for regola, rel, dove, estratto in trovate:
        print(f"  [{regola}] {rel}\n      {dove}\n      → {estratto}", file=sys.stderr)
    print(
        "\nOgni regola ha la sua sede, scritta in testa a scripts/guardrail_forme_changeset.py.\n"
        "Un'eccezione vera si dichiara in testa al file:\n"
        "    # <regola>: ammesso — <perche', in chiaro>      (YAML)\n"
        "    -- <regola>: ammesso — <perche', in chiaro>     (pgTAP)",
        file=sys.stderr,
    )
    return 1


if __name__ == "__main__":
    sys.exit(main())
