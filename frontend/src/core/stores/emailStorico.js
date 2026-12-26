// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Gli store-lista dello STORICO delle mail (brief-db-email-documenti-
//        stampati, giro FE): le mail di un documento (tutte le sue stampe) e
//        le mail di una controparte. Stessa lista del registro
//        (`config.email_log`, rotta `/core/email/log/`), con un padre.
// Note: ⭐ Il padre e' un FILTRO, non un permesso: le righe che si vedono le
//       decide la RLS (D-4: vedere il documento non da' la sua mail).
//       ⭐ Il documento si dice col CODICE del suo tipo (`SORGENTE_CODES`) e
//       il suo id: la rotta lo traduce (`sorgente_codice` + `sorgente_id`).
//       ⛔ UNO STORE PER ISTANZA (`storePerIstanza`): lo storico vive dentro un
//       dialog o un drawer, e due aperti insieme non si scrivono addosso.
//       ⚠️ Niente floor di data: lo storico di un documento e' tutto.
// ------------------------------------------------------------

import { createListaStore } from './createListaStore'
import { storePerIstanza } from './storePerIstanza'
import { listEmailLog } from '../api/email'

const COMUNE = {
  // Parte piena: sono le mail di QUESTO padre.
  startsEmpty: false,
  // Il piu' recente in cima, se l'operatore sceglie la colonna e non il verso.
  orderDirDefault: 'desc',
}

// Le mail delle stampe di un documento: padre (codice del tipo, id).
export const useEmailStoricoDocumentoStore = storePerIstanza(
  'email-storico-documento',
  (id) => createListaStore(id, {
    ...COMUNE,
    parentField: ['sorgenteCodice', 'sorgenteId'],
    fetchPage: (sorgenteCodice, sorgenteId, params) => listEmailLog({
      ...params, sorgente_codice: sorgenteCodice, sorgente_id: sorgenteId,
    }),
  }),
)

// Le mail di una controparte: padre il suo soggetto-ruolo.
export const useEmailStoricoControparteStore = storePerIstanza(
  'email-storico-controparte',
  (id) => createListaStore(id, {
    ...COMUNE,
    parentField: 'soggettoRuoloId',
    fetchPage: (soggettoRuoloId, params) => listEmailLog({ ...params, soggetto_ruolo_id: soggettoRuoloId }),
  }),
)
