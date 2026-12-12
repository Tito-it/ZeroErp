// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I permessi sui FIGLI DEL SOGGETTO — indirizzo, contatto, conto
//        bancario — letti da chi non e' il loro drawer: la voce che lo apre
//        (spenta se il figlio e' BLOCCATO), la scheda del padre, e la nascita
//        di un soggetto o di un ruolo, che scrive anche loro e li chiede in
//        scrittura. Ogni risposta negativa e' una FRASE: un pulsante spento
//        dice sempre perche'.
// Note: ⭐ D-SO-1, D-SO-4 e D-SO-12 (brief-db-be-fe-permessi-sotto-oggetti): il
//       padre raggruppa e non limita, il figlio ha il suo livello. Il livello
//       lo decide il DB (`auth.getLivelloOggetto`), qui si traduce soltanto.
//       ⛔ E' un aiuto a video: la porta e' il backend (`model_permission` e
//       `<metodo>_figli_scritti` sulle view). L'elenco dei figli di una nascita
//       e' il gemello di `apps/anagrafiche/oggetti_permesso.py`.
//       ⚠️ Dentro il drawer del figlio si usa `useReadonlyMode`, non questo.
//
// Uso:
//   const { bloccato, motivoBlocco, motivoNascita } = useFigliSoggetto()
//   :disabled="bloccato(READONLY_MODELS.CONTATTO)"
//   :save-disabled="!canSave || (!isEdit && !!motivoNascita)"
//   all'apertura di una nascita: aggiornaPermessi()
// ------------------------------------------------------------

import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { LIVELLO_ACCESSO, READONLY_DOMAINS, READONLY_MODELS } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'

const ETICHETTE = {
  [READONLY_MODELS.CONTATTO]: 'anagrafiche.soggetti.section_contatto',
  [READONLY_MODELS.INDIRIZZO]: 'anagrafiche.soggetti.section_indirizzo',
  [READONLY_MODELS.CONTO_BANCARIO]: 'anagrafiche.conti_bancari.titolo',
}

// I figli che la nascita di un soggetto o di un ruolo scrive col padre.
const FIGLI_DELLA_NASCITA = [READONLY_MODELS.CONTATTO, READONLY_MODELS.INDIRIZZO]

// Scopo: le letture sui figli del soggetto per l'utente collegato.
//   - `bloccato(figlio)`: non lo puo' nemmeno leggere;
//   - `motivoBlocco(figlio)`: la frase, `undefined` se lo legge;
//   - `motivoScrittura(figli)`: la frase se almeno uno di `figli` non e'
//     scrivibile (li nomina), `undefined` se lo sono tutti;
//   - `motivoNascita`: lo stesso, per i figli che una nascita scrive;
//   - `aggiornaPermessi()`: rilegge i livelli dal backend. Lo chiama chi apre
//     una nascita, perche' `motivoNascita` non parta da un livello vecchio
//     (D-SO-17: un livello cambiato a sessione aperta).
export function useFigliSoggetto() {
  const { t } = useI18n()
  const auth = useAuthStore()

  const bloccato = (figlio) => auth.isObjectBlocked(READONLY_DOMAINS.ANAGRAFICHE, figlio)

  const motivoBlocco = (figlio) => (bloccato(figlio)
    ? t('anagrafiche.permessi_figli.bloccato', { figlio: t(ETICHETTE[figlio]) })
    : undefined)

  function motivoScrittura(figli) {
    const mancanti = figli.filter((f) =>
      auth.getLivelloOggetto(READONLY_DOMAINS.ANAGRAFICHE, f) !== LIVELLO_ACCESSO.TUTTO)
    if (!mancanti.length) return undefined
    return t('anagrafiche.permessi_figli.scrittura_mancante', {
      figli: mancanti.map((f) => t(ETICHETTE[f])).join(', '),
    })
  }

  const motivoNascita = computed(() => motivoScrittura(FIGLI_DELLA_NASCITA))

  return {
    bloccato, motivoBlocco, motivoScrittura, motivoNascita,
    aggiornaPermessi: () => auth.aggiornaPermessi(),
  }
}
