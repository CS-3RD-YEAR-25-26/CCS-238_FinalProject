/* ==========================================================================
   Prolog vs. Elixir — 100% Dynamic Live Showcase Client
   - Discovers problems, input folders, files, and runtimes from /api/project
   - Executes real SWI-Prolog and Elixir code via /api/sudoku/solve,
     /api/grammar/run, and /api/problem/run
   - Auto-syncs on filesystem edits via Server-Sent Events (/api/events)
   ========================================================================== */

(() => {
  'use strict';

  /* ------------------------------------------------------------------------
     Icons by problem type (fallback for any newly added inputs/<folder>/)
     ------------------------------------------------------------------------ */
  const PROBLEM_ICONS = {
    sudoku:
      '<rect x="3" y="3" width="18" height="18" rx="3" /><path d="M9 3v18" /><path d="M15 3v18" /><path d="M3 9h18" /><path d="M3 15h18" />',
    grammar:
      '<path d="M4 19.5A2.5 2.5 0 0 1 6.5 17H20" /><path d="M6.5 2H20v20H6.5A2.5 2.5 0 0 1 4 19.5v-15A2.5 2.5 0 0 1 6.5 2z" /><path d="M8.5 7.5h7" /><path d="M8.5 11.5h4.5" />',
    mystery:
      '<circle cx="11" cy="11" r="7" /><path d="m20.5 20.5-4.35-4.35" />',
    default:
      '<path d="M4 6a2 2 0 0 1 2-2h5l2 2h5a2 2 0 0 1 2 2v10a2 2 0 0 1-2 2H6a2 2 0 0 1-2-2V6z" />',
  };

  const MYSTERY_PRESETS = {
    solved: [
      'suspects: frontend_dev, backend_dev, tester',
      'weapons: npm_update, merge_conflict, database_reset',
      'rooms: cict_lab, boarding_house, library',
      '',
      'same database_reset cict_lab',
      'not tester cict_lab',
      'same frontend_dev npm_update',
      'not frontend_dev library',
      '',
      'culprit: database_reset',
    ].join('\n'),
    partial: [
      'suspects: alice, bob, carol',
      'weapons: wrench, rope, dagger',
      'rooms: kitchen, study, patio',
      '',
      'same alice wrench',
      'not bob study',
      '',
      'culprit: wrench',
    ].join('\n'),
    ambiguous: [
      'suspects: alice, bob, carol',
      'weapons: wrench, rope, dagger',
      'rooms: kitchen, study, patio',
      '',
      'not alice wrench',
      '',
      'culprit: wrench',
    ].join('\n'),
    contradiction: [
      'suspects: frontend_dev, backend_dev, tester',
      'weapons: npm_update, merge_conflict, database_reset',
      'rooms: cict_lab, boarding_house, library',
      '',
      'same frontend_dev npm_update',
      'same npm_update boarding_house',
      'same backend_dev merge_conflict',
      'not backend_dev library',
      'not tester library',
      '',
      'culprit: database_reset',
    ].join('\n'),
    error: [
      'suspects: alice, bob, carol',
      'weapons: wrench, rope, dagger',
      'rooms: kitchen, study, patio',
      '',
      'same alice ghost_room',
      '',
      'culprit: wrench',
    ].join('\n'),
  };

  /* ------------------------------------------------------------------------
     Application State (Zero Hardcoded Benchmarks)
     ------------------------------------------------------------------------ */
  const state = {
    project: null,
    online: false,
    busy: false,
    requestSeq: 0,

    problemId: 'sudoku',
    caseIdByProblem: {},

    // Sudoku view state
    sudokuMode: 'prolog', // 'prolog' | 'elixir' | 'split'
    solIndex: 0,
    selectedCell: null,
    customGrid: Array.from({ length: 9 }, () => Array(9).fill(0)),
    sudokuCache: new Map(), // caseId -> live response from /api/sudoku/solve
    sudokuSolved: new Set(), // caseIds currently displaying solved state

    // Grammar view state
    grammarLang: 'prolog', // 'prolog' | 'elixir'
    grammarFilter: 'all', // 'all' | 'valid' | 'invalid'
    grammarSelectedIndex: 0,
    grammarCustomText: 'the happy cat sleeps in the park',
    grammarCache: new Map(), // caseId -> live response from /api/grammar/run
    lexicon: null,
    lexiconLoading: false,

    // Mystery view state
    mysteryLang: 'prolog', // 'prolog' | 'elixir'
    mysteryCustomText: MYSTERY_PRESETS.solved,
    mysteryCache: new Map(), // caseId -> live response from /api/mystery/run

    // Generic fallback state
    genericCache: new Map(), // `${problemId}:${caseId}` -> live response from /api/problem/run
  };

  /* ------------------------------------------------------------------------
     DOM Elements
     ------------------------------------------------------------------------ */
  const els = {
    navList: document.getElementById('navList'),
    problemCards: document.getElementById('problemCards'),
    prologVersion: document.getElementById('prologVersion'),
    elixirVersion: document.getElementById('elixirVersion'),
    offlineBanner: document.getElementById('offlineBanner'),

    stageActions: document.getElementById('stageActions'),
    refreshBtn: document.getElementById('refreshBtn'),
    resetBtn: document.getElementById('resetBtn'),
    runBtn: document.getElementById('runBtn'),
    runBtnLabel: document.getElementById('runBtnLabel'),
    runSpinner: document.getElementById('runSpinner'),

    // Sudoku elements
    sudokuView: document.getElementById('sudokuView'),
    caseTitle: document.getElementById('caseTitle'),
    caseTag: document.getElementById('caseTag'),
    segmentBtns: document.querySelectorAll('.segment-btn[data-mode]'),
    segmentThumb: document.getElementById('segmentThumb'),
    singleBoardFrame: document.getElementById('singleBoardFrame'),
    splitBoardFrame: document.getElementById('splitBoardFrame'),
    mainGrid: document.getElementById('mainGrid'),
    prologSplitGrid: document.getElementById('prologSplitGrid'),
    elixirSplitGrid: document.getElementById('elixirSplitGrid'),
    solutionSwitcher: document.getElementById('solutionSwitcher'),
    clearCustomBtn: document.getElementById('clearCustomBtn'),
    boardHint: document.getElementById('boardHint'),
    statProlog: document.getElementById('statProlog'),
    statElixir: document.getElementById('statElixir'),
    statDelta: document.getElementById('statDelta'),
    statDeltaLabel: document.getElementById('statDeltaLabel'),
    prologAlgo: document.getElementById('prologAlgo'),
    elixirAlgo: document.getElementById('elixirAlgo'),
    prologStatus: document.getElementById('prologStatus'),
    elixirStatus: document.getElementById('elixirStatus'),
    prologOutput: document.getElementById('prologOutput'),
    elixirOutput: document.getElementById('elixirOutput'),
    prologBar: document.getElementById('prologBar'),
    elixirBar: document.getElementById('elixirBar'),

    // Grammar elements
    grammarView: document.getElementById('grammarView'),
    grammarCaseTitle: document.getElementById('grammarCaseTitle'),
    grammarCaseTag: document.getElementById('grammarCaseTag'),
    grammarLangBtns: document.querySelectorAll('[data-grammar-lang]'),
    grammarLangThumb: document.getElementById('grammarLangThumb'),
    grammarFilters: document.getElementById('grammarFilters'),
    grammarCustomBox: document.getElementById('grammarCustomBox'),
    grammarSentenceInput: document.getElementById('grammarSentenceInput'),
    clearGrammarBtn: document.getElementById('clearGrammarBtn'),
    lexiconBar: document.getElementById('lexiconBar'),
    grammarListCard: document.getElementById('grammarListCard'),
    grammarList: document.getElementById('grammarList'),
    parseInspector: document.getElementById('parseInspector'),
    inspectorLabel: document.getElementById('inspectorLabel'),
    inspectorBadge: document.getElementById('inspectorBadge'),
    parseTreeStage: document.getElementById('parseTreeStage'),
    parseRawTerm: document.getElementById('parseRawTerm'),
    gStatProlog: document.getElementById('gStatProlog'),
    gStatElixir: document.getElementById('gStatElixir'),
    gStatValid: document.getElementById('gStatValid'),
    gStatValidLabel: document.getElementById('gStatValidLabel'),
    gPrologAlgo: document.getElementById('gPrologAlgo'),
    gElixirAlgo: document.getElementById('gElixirAlgo'),
    gPrologStatus: document.getElementById('gPrologStatus'),
    gElixirStatus: document.getElementById('gElixirStatus'),
    gPrologOutput: document.getElementById('gPrologOutput'),
    gElixirOutput: document.getElementById('gElixirOutput'),
    gPrologBar: document.getElementById('gPrologBar'),
    gElixirBar: document.getElementById('gElixirBar'),

    // Mystery elements
    mysteryView: document.getElementById('mysteryView'),
    mysteryCaseTitle: document.getElementById('mysteryCaseTitle'),
    mysteryCaseTag: document.getElementById('mysteryCaseTag'),
    mysteryLangBtns: document.querySelectorAll('[data-mystery-lang]'),
    mysteryLangThumb: document.getElementById('mysteryLangThumb'),
    mysteryCustomBox: document.getElementById('mysteryCustomBox'),
    mysteryPresets: document.getElementById('mysteryPresets'),
    clearMysteryBtn: document.getElementById('clearMysteryBtn'),
    mysteryCaseInput: document.getElementById('mysteryCaseInput'),
    mysteryVerdictTitle: document.getElementById('mysteryVerdictTitle'),
    mysteryVerdictBadge: document.getElementById('mysteryVerdictBadge'),
    mysteryCulpritBanner: document.getElementById('mysteryCulpritBanner'),
    mysteryTableWrap: document.getElementById('mysteryTableWrap'),
    mysteryTableBody: document.getElementById('mysteryTableBody'),
    mysteryRawLine: document.getElementById('mysteryRawLine'),
    mysteryCluesCard: document.getElementById('mysteryCluesCard'),
    mysteryTargetPill: document.getElementById('mysteryTargetPill'),
    mysteryEntities: document.getElementById('mysteryEntities'),
    mysteryCluesList: document.getElementById('mysteryCluesList'),
    myStatProlog: document.getElementById('myStatProlog'),
    myStatElixir: document.getElementById('myStatElixir'),
    myStatParity: document.getElementById('myStatParity'),
    myStatParityLabel: document.getElementById('myStatParityLabel'),
    myPrologAlgo: document.getElementById('myPrologAlgo'),
    myElixirAlgo: document.getElementById('myElixirAlgo'),
    myPrologStatus: document.getElementById('myPrologStatus'),
    myElixirStatus: document.getElementById('myElixirStatus'),
    myPrologOutput: document.getElementById('myPrologOutput'),
    myElixirOutput: document.getElementById('myElixirOutput'),
    myPrologBar: document.getElementById('myPrologBar'),
    myElixirBar: document.getElementById('myElixirBar'),

    // Generic elements
    genericView: document.getElementById('genericView'),
    genericTitle: document.getElementById('genericTitle'),
    genericTag: document.getElementById('genericTag'),
    genericInputLabel: document.getElementById('genericInputLabel'),
    genericInputSize: document.getElementById('genericInputSize'),
    genericInputPreview: document.getElementById('genericInputPreview'),
    genericStatusGrid: document.getElementById('genericStatusGrid'),
    genericOutputs: document.getElementById('genericOutputs'),
    genPrologOutBadge: document.getElementById('genPrologOutBadge'),
    genElixirOutBadge: document.getElementById('genElixirOutBadge'),
    genPrologStdout: document.getElementById('genPrologStdout'),
    genElixirStdout: document.getElementById('genElixirStdout'),
    mStatProlog: document.getElementById('mStatProlog'),
    mStatPrologLabel: document.getElementById('mStatPrologLabel'),
    mStatElixir: document.getElementById('mStatElixir'),
    mStatElixirLabel: document.getElementById('mStatElixirLabel'),
    mStatStatus: document.getElementById('mStatStatus'),
    mStatStatusLabel: document.getElementById('mStatStatusLabel'),
    mPrologAlgo: document.getElementById('mPrologAlgo'),
    mElixirAlgo: document.getElementById('mElixirAlgo'),
    mPrologStatus: document.getElementById('mPrologStatus'),
    mElixirStatus: document.getElementById('mElixirStatus'),
    mPrologOutput: document.getElementById('mPrologOutput'),
    mElixirOutput: document.getElementById('mElixirOutput'),
    mPrologBar: document.getElementById('mPrologBar'),
    mElixirBar: document.getElementById('mElixirBar'),

    // Right Panel
    panelTitle: document.getElementById('panelTitle'),
    panelCount: document.getElementById('panelCount'),
    caseGroups: document.getElementById('caseGroups'),
    panelEmpty: document.getElementById('panelEmpty'),
    panelFolder: document.getElementById('panelFolder'),
    panelSync: document.getElementById('panelSync'),
  };

  /* ------------------------------------------------------------------------
     Helpers
     ------------------------------------------------------------------------ */
  function getActiveProblem() {
    if (!state.project || !state.project.problems.length) return null;
    return state.project.problems.find((p) => p.id === state.problemId) || state.project.problems[0];
  }

  function getActiveCase(problem = getActiveProblem()) {
    if (!problem || !problem.cases.length) return null;
    const savedId = state.caseIdByProblem[problem.id];
    const found = problem.cases.find((c) => c.id === savedId);
    if (found) return found;
    state.caseIdByProblem[problem.id] = problem.cases[0].id;
    return problem.cases[0];
  }

  function formatMs(ms) {
    if (ms === null || ms === undefined || Number.isNaN(ms)) return '—';
    if (ms >= 100) return ms.toFixed(0);
    if (ms >= 1) return ms.toFixed(1);
    return ms.toFixed(2);
  }

  function formatBytes(bytes) {
    if (!bytes) return '0 B';
    if (bytes < 1024) return `${bytes} B`;
    return `${(bytes / 1024).toFixed(1)} KB`;
  }

  function setBusy(isBusy, label) {
    state.busy = isBusy;
    els.runBtn.disabled = isBusy;
    els.runBtn.classList.toggle('is-solving', isBusy);
    els.runSpinner.classList.toggle('is-hidden', !isBusy);
    if (label) els.runBtnLabel.textContent = label;
  }

  function setOnlineStatus(online, label) {
    state.online = online;
    els.offlineBanner.classList.toggle('is-hidden', online);
    if (els.panelSync) {
      els.panelSync.textContent = label || (online ? 'Live' : 'Offline');
      els.panelSync.classList.toggle('is-offline', !online);
    }
  }

  function setCompareCard(statusEl, outputEl, barEl, lang, statusText, badgeType, outputText, barPct, barColor) {
    statusEl.textContent = statusText;
    statusEl.className = 'status-badge';
    if (badgeType === 'ok') {
      statusEl.classList.add(lang === 'prolog' ? 'is-ok-purple' : 'is-ok-teal');
    } else if (badgeType === 'error') {
      statusEl.classList.add('is-error');
    }

    outputEl.textContent = outputText;
    outputEl.title = outputText;

    barEl.className = `speed-fill speed-${barColor}`;
    barEl.style.width = `${Math.max(0, Math.min(100, barPct))}%`;
  }

  function animateMetric(el, target, unit, decimals = 1) {
    if (target === null || target === undefined || Number.isNaN(target)) {
      el.textContent = '—';
      return;
    }
    const start = performance.now();
    const duration = 380;
    function frame(now) {
      const t = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      const val = (target * eased).toFixed(decimals);
      el.innerHTML = `${val}<span class="stat-unit">${unit}</span>`;
      if (t < 1) requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
  }

  /* ------------------------------------------------------------------------
     Client-Side Live Duplicate Highlight (Visual feedback while editing Custom)
     ------------------------------------------------------------------------ */
  function findLiveCustomConflicts(grid) {
    const conflicts = [];
    const checkUnit = (coords) => {
      const seen = new Map();
      for (const [r, c] of coords) {
        const val = grid[r][c];
        if (!val) continue;
        if (seen.has(val)) {
          conflicts.push(seen.get(val), [r, c]);
        } else {
          seen.set(val, [r, c]);
        }
      }
    };
    for (let r = 0; r < 9; r++) checkUnit(Array.from({ length: 9 }, (_, c) => [r, c]));
    for (let c = 0; c < 9; c++) checkUnit(Array.from({ length: 9 }, (_, r) => [r, c]));
    for (let br = 0; br < 3; br++) {
      for (let bc = 0; bc < 3; bc++) {
        const coords = [];
        for (let r = br * 3; r < br * 3 + 3; r++) {
          for (let c = bc * 3; c < bc * 3 + 3; c++) coords.push([r, c]);
        }
        checkUnit(coords);
      }
    }
    return conflicts;
  }

  /* ------------------------------------------------------------------------
     API Communication
     ------------------------------------------------------------------------ */
  async function apiGet(url) {
    const res = await fetch(url, { cache: 'no-store' });
    if (!res.ok) throw new Error(`HTTP ${res.status}`);
    return res.json();
  }

  async function apiPost(url, payload) {
    const res = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(payload),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) throw new Error(data.error || `HTTP ${res.status}`);
    return data;
  }

  async function loadProject({ clearCaches = false, autoRun = false, refreshRuntimes = false } = {}) {
    els.refreshBtn.classList.add('is-spinning');
    try {
      const url = refreshRuntimes ? '/api/project?refreshRuntimes=1' : '/api/project';
      const data = await apiGet(url);
      state.project = data;

      if (clearCaches) {
        state.sudokuCache.clear();
        state.sudokuSolved.clear();
        state.grammarCache.clear();
        state.mysteryCache.clear();
        state.genericCache.clear();
        state.lexicon = null;
      }

      if (!data.problems.some((p) => p.id === state.problemId) && data.problems.length) {
        state.problemId = data.problems[0].id;
      }

      setOnlineStatus(true, 'Live · Auto-sync');
      renderChrome();
      renderActiveWorkspace(false);

      if (autoRun) {
        const prob = getActiveProblem();
        const activeCase = getActiveCase(prob);
        if (prob && prob.id === 'sudoku' && activeCase && activeCase.kind !== 'custom') {
          await runActiveAction();
        } else if (prob && prob.id === 'grammar' && activeCase && activeCase.kind === 'sentences') {
          await runActiveAction();
        } else if (prob && prob.id === 'mystery' && activeCase && activeCase.kind === 'case') {
          await runActiveAction();
        }
      }
    } catch (_) {
      setOnlineStatus(false, 'Server offline');
    } finally {
      setTimeout(() => els.refreshBtn.classList.remove('is-spinning'), 250);
    }
  }

  function connectLiveEvents() {
    if (typeof EventSource === 'undefined' || location.protocol === 'file:') return;
    try {
      const es = new EventSource('/api/events');
      es.onmessage = (evt) => {
        try {
          const msg = JSON.parse(evt.data);
          if (msg.event === 'project_changed') {
            const wasSudokuSolved =
              state.problemId === 'sudoku' &&
              state.sudokuSolved.has(state.caseIdByProblem.sudoku);
            const wasGrammarRun =
              state.problemId === 'grammar' &&
              state.grammarCache.has(state.caseIdByProblem.grammar);
            const wasMysteryRun =
              state.problemId === 'mystery' &&
              state.mysteryCache.has(state.caseIdByProblem.mystery);

            loadProject({ clearCaches: true, autoRun: wasSudokuSolved || wasGrammarRun || wasMysteryRun });
          }
        } catch (_) { }
      };
      es.onerror = () => {
        // EventSource auto-reconnects; keep quiet unless initial load failed
      };
    } catch (_) { }
  }

  /* ------------------------------------------------------------------------
     Render: Sidebar, Runtime Legend, Problem Cards, Right Panel
     ------------------------------------------------------------------------ */
  function renderChrome() {
    if (!state.project) return;
    const { runtimes, problems } = state.project;

    // Runtime versions
    els.prologVersion.textContent = runtimes.prolog.shortVersion || '—';
    els.prologVersion.title = runtimes.prolog.version ? `SWI-Prolog ${runtimes.prolog.version}` : 'SWI-Prolog not detected';
    els.elixirVersion.textContent = runtimes.elixir.shortVersion || '—';
    els.elixirVersion.title = runtimes.elixir.version ? `Elixir ${runtimes.elixir.version}` : 'Elixir not detected';

    // Sidebar nav items
    els.navList.innerHTML = '';
    problems.forEach((prob) => {
      const btn = document.createElement('button');
      btn.type = 'button';
      btn.className = `nav-item${prob.id === state.problemId ? ' is-active' : ''}`;
      btn.dataset.problem = prob.id;
      const iconPath = PROBLEM_ICONS[prob.id] || PROBLEM_ICONS.default;
      btn.innerHTML = `
        <svg class="nav-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          ${iconPath}
        </svg>
        <span>${prob.name}</span>
      `;
      btn.addEventListener('click', () => selectProblem(prob.id));
      els.navList.appendChild(btn);
    });

    // Signature colored problem cards
    els.problemCards.innerHTML = '';
    els.problemCards.style.gridTemplateColumns = `repeat(${Math.min(Math.max(problems.length, 1), 4)}, minmax(0, 1fr))`;
    problems.forEach((prob) => {
      const card = document.createElement('button');
      card.type = 'button';
      card.className = `problem-card card-${prob.accent}${prob.id === state.problemId ? ' is-active' : ''}`;
      card.dataset.problem = prob.id;
      const iconPath = PROBLEM_ICONS[prob.id] || PROBLEM_ICONS.default;
      card.innerHTML = `
        <div class="card-top">
          <svg class="card-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            ${iconPath}
          </svg>
          <span class="card-number">${prob.badge}</span>
        </div>
        <div class="card-body">
          <div class="card-title">${prob.name}</div>
          <div class="card-meta">${prob.cardMetaCount}</div>
        </div>
        <div class="card-progress">
          <div class="card-progress-fill" style="width: ${prob.progress}%"></div>
        </div>
      `;
      card.addEventListener('click', () => selectProblem(prob.id));
      els.problemCards.appendChild(card);
    });

    renderRightPanel();
  }

  function getActiveGrammarEngineResult(liveResult) {
    if (!liveResult) return { lang: state.grammarLang, res: null };
    const preferred = state.grammarLang === 'elixir' ? 'elixir' : 'prolog';
    const fallback = preferred === 'prolog' ? 'elixir' : 'prolog';

    if (liveResult[preferred]?.ok && liveResult[preferred].results?.length) {
      return { lang: preferred, res: liveResult[preferred] };
    }
    if (liveResult[fallback]?.ok && liveResult[fallback].results?.length) {
      return { lang: fallback, res: liveResult[fallback] };
    }
    return { lang: preferred, res: null };
  }

  function getActiveMysteryEngineResult(liveResult) {
    if (!liveResult) return { lang: state.mysteryLang, res: null };
    const preferred = state.mysteryLang === 'elixir' ? 'elixir' : 'prolog';
    const fallback = preferred === 'prolog' ? 'elixir' : 'prolog';

    if (liveResult[preferred]?.ok) {
      return { lang: preferred, res: liveResult[preferred] };
    }
    if (liveResult[fallback]?.ok) {
      return { lang: fallback, res: liveResult[fallback] };
    }
    return { lang: preferred, res: liveResult[preferred] || liveResult[fallback] || null };
  }

  function getDynamicCaseMetric(prob, item) {
    if (prob.id === 'sudoku') {
      const cached = state.sudokuCache.get(item.id);
      if (cached) {
        const pOk = cached.prolog?.ok && cached.prolog.timeMs != null;
        const eOk = cached.elixir?.ok && cached.elixir.timeMs != null;
        if (state.sudokuMode === 'prolog' && pOk) {
          return `${formatMs(cached.prolog.timeMs)} ms`;
        }
        if (state.sudokuMode === 'elixir' && eOk) {
          return `${formatMs(cached.elixir.timeMs)} ms`;
        }
        if (pOk && eOk) {
          return `${formatMs(Math.min(cached.prolog.timeMs, cached.elixir.timeMs))} ms`;
        }
        if (pOk) return `${formatMs(cached.prolog.timeMs)} ms`;
        if (eOk) return `${formatMs(cached.elixir.timeMs)} ms`;
        if (item.kind === 'malformed' || item.kind === 'missing') return item.metric;
        return cached.prolog?.status || cached.elixir?.status || item.metric;
      }
    } else if (prob.id === 'grammar') {
      const cached = state.grammarCache.get(item.id);
      const active = getActiveGrammarEngineResult(cached);
      if (active.res && active.res.ok) {
        return `${active.res.validCount}/${active.res.total} OK`;
      }
    } else if (prob.id === 'mystery') {
      const cached = state.mysteryCache.get(item.id);
      const active = getActiveMysteryEngineResult(cached);
      if (active.res && active.res.ok) {
        const shortMap = {
          SOLVED: 'Solved',
          PARTIAL: 'Partial',
          AMBIGUOUS: 'Ambig.',
          'NO SOLUTION': 'No Sol',
          ERROR: 'Error',
        };
        return shortMap[active.res.status] || active.res.status;
      }
    }
    return item.metric;
  }

  function renderRightPanel() {
    const prob = getActiveProblem();
    if (!prob) return;
    const activeCase = getActiveCase(prob);

    els.panelTitle.textContent = prob.id === 'grammar' ? 'Inputs' : 'Test Cases';
    els.panelCount.textContent = String(prob.realCaseCount);
    els.panelFolder.textContent = `${prob.inputDirRel}/`;

    const hasCases = prob.cases && prob.cases.length > 0;
    els.caseGroups.classList.toggle('is-hidden', !hasCases);
    els.panelEmpty.classList.toggle('is-hidden', hasCases);

    if (!hasCases) {
      els.caseGroups.innerHTML = '';
      return;
    }

    const groupOrder = [];
    prob.cases.forEach((c) => {
      if (!groupOrder.includes(c.group)) groupOrder.push(c.group);
    });

    els.caseGroups.innerHTML = '';
    groupOrder.forEach((groupName) => {
      const items = prob.cases.filter((c) => c.group === groupName);
      if (!items.length) return;

      const groupEl = document.createElement('div');
      groupEl.className = 'case-group';

      const titleEl = document.createElement('div');
      titleEl.className = 'case-group-title';
      titleEl.textContent = groupName;
      groupEl.appendChild(titleEl);

      const listEl = document.createElement('div');
      listEl.className = 'case-list';

      items.forEach((item) => {
        const row = document.createElement('button');
        row.type = 'button';
        row.className = `case-row${activeCase && item.id === activeCase.id ? ' is-active' : ''}`;
        row.dataset.caseId = item.id;

        const metric = getDynamicCaseMetric(prob, item);
        row.innerHTML = `
          <span class="case-metric">${metric}</span>
          <span class="case-bar bar-${item.accent}" aria-hidden="true"></span>
          <span class="case-info">
            <span class="case-file">${item.file}</span>
            <span class="case-name">${item.name}</span>
          </span>
        `;

        row.addEventListener('click', () => selectCase(item.id));
        listEl.appendChild(row);
      });

      groupEl.appendChild(listEl);
      els.caseGroups.appendChild(groupEl);
    });
  }

  /* ------------------------------------------------------------------------
     Render: Active Problem Workspace Router
     ------------------------------------------------------------------------ */
  function renderActiveWorkspace(animate = false) {
    const prob = getActiveProblem();
    if (!prob) return;

    const isSudoku = prob.id === 'sudoku';
    const isGrammar = prob.id === 'grammar';
    const isMystery = prob.id === 'mystery';
    const isGeneric = !isSudoku && !isGrammar && !isMystery;

    els.sudokuView.classList.toggle('is-hidden', !isSudoku);
    els.grammarView.classList.toggle('is-hidden', !isGrammar);
    els.mysteryView.classList.toggle('is-hidden', !isMystery);
    els.genericView.classList.toggle('is-hidden', !isGeneric);

    if (isSudoku) {
      renderSudokuWorkspace(prob, animate);
    } else if (isGrammar) {
      renderGrammarWorkspace(prob, animate);
    } else if (isMystery) {
      renderMysteryWorkspace(prob, animate);
    } else {
      renderGenericWorkspace(prob, animate);
    }
  }

  /* ------------------------------------------------------------------------
     1. Sudoku Workspace
     ------------------------------------------------------------------------ */
  function buildGridCells(container, { inputGrid, solvedGrid, lang, conflicts = [], diffSet = null, animate = false, editable = false, malformed = false, missingFileName = null }) {
    container.innerHTML = '';

    if (inputGrid === null) {
      container.classList.add('is-hidden');
      let placeholder = container.parentElement.querySelector('.missing-board-state');
      if (!placeholder) {
        placeholder = document.createElement('div');
        placeholder.className = 'missing-board-state';
        container.parentElement.appendChild(placeholder);
      }
      placeholder.innerHTML = `
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
          <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
          <path d="M14 2v6h6" />
          <path d="m9.5 12.5 5 5" />
          <path d="m14.5 12.5-5 5" />
        </svg>
        <span>${missingFileName || 'missing.txt'}</span>
      `;
      return;
    }

    container.classList.remove('is-hidden');
    const existingPlaceholder = container.parentElement.querySelector('.missing-board-state');
    if (existingPlaceholder) existingPlaceholder.remove();

    const conflictSet = new Set(conflicts.map(([r, c]) => `${r},${c}`));
    const [selR, selC] = state.selectedCell || [-1, -1];
    const selBoxR = Math.floor(selR / 3);
    const selBoxC = Math.floor(selC / 3);

    for (let r = 0; r < 9; r++) {
      const rowData = Array.isArray(inputGrid[r]) ? inputGrid[r] : null;
      const rowMissing = malformed && !rowData;

      for (let c = 0; c < 9; c++) {
        const cell = document.createElement('div');
        cell.className = 'cell';
        cell.dataset.r = r;
        cell.dataset.c = c;

        if (c === 2 || c === 5) cell.classList.add('box-right');
        if (r === 2 || r === 5) cell.classList.add('box-bottom');

        const cellMissing = rowMissing || (malformed && c >= rowData.length);
        if (cellMissing) {
          cell.classList.add('is-missing-row');
          container.appendChild(cell);
          continue;
        }

        const clueVal = rowData[c];
        const finalVal = solvedGrid ? solvedGrid[r][c] : clueVal;
        const isSolvedCell = Boolean(solvedGrid && clueVal === 0 && finalVal !== 0);
        const key = `${r},${c}`;

        if (clueVal !== 0) {
          cell.classList.add('is-clue');
        } else if (isSolvedCell) {
          cell.classList.add(lang === 'elixir' ? 'is-solved-elixir' : 'is-solved-prolog');
        } else {
          cell.classList.add('is-empty');
        }

        if (diffSet && diffSet.has(key) && isSolvedCell) {
          cell.classList.add('is-diff');
        }

        if (conflictSet.has(key)) {
          cell.classList.add('is-conflict');
        }

        if ((!container.classList.contains('is-compact') || editable) && selR !== -1) {
          const samePeer =
            r === selR ||
            c === selC ||
            (Math.floor(r / 3) === selBoxR && Math.floor(c / 3) === selBoxC);
          if (r === selR && c === selC) {
            cell.classList.add(lang === 'elixir' ? 'is-selected-teal' : 'is-selected');
          } else if (samePeer) {
            cell.classList.add(lang === 'elixir' ? 'is-peer-teal' : 'is-peer');
          }
        }

        const span = document.createElement('span');
        span.className = 'cell-digit';
        if (finalVal !== 0 && finalVal !== undefined) {
          span.textContent = finalVal;
        } else if (conflictSet.has(key)) {
          span.textContent = '×';
        }
        cell.appendChild(span);

        if (animate && isSolvedCell) {
          cell.classList.add('pop-in');
          cell.style.setProperty('--delay', `${(r + c) * 20}ms`);
        }

        if (editable) {
          cell.classList.add('is-editable');
          cell.tabIndex = 0;
          cell.addEventListener('click', () => {
            state.selectedCell = [r, c];
            renderSudokuWorkspace(getActiveProblem(), false);
          });
        } else if (!container.classList.contains('is-compact')) {
          cell.addEventListener('click', () => {
            state.selectedCell = selR === r && selC === c ? null : [r, c];
            renderSudokuWorkspace(getActiveProblem(), false);
          });
        }

        container.appendChild(cell);
      }
    }
  }

  function computeDiffSet(gridA, gridB) {
    if (!gridA || !gridB) return null;
    const diffs = new Set();
    for (let r = 0; r < 9; r++) {
      for (let c = 0; c < 9; c++) {
        if (gridA[r][c] !== gridB[r][c]) diffs.add(`${r},${c}`);
      }
    }
    return diffs;
  }

  function renderSudokuWorkspace(prob, animate = false) {
    const activeCase = getActiveCase(prob);
    if (!activeCase) return;

    const isCustom = activeCase.kind === 'custom';
    const solved = state.sudokuSolved.has(activeCase.id);
    const liveResult = state.sudokuCache.get(activeCase.id) || null;
    const inputGrid = isCustom ? state.customGrid : activeCase.input;

    els.caseTitle.textContent = activeCase.name;
    els.prologAlgo.textContent = prob.prolog.algo;
    els.elixirAlgo.textContent = prob.elixir.algo;

    const clueCount = isCustom
      ? state.customGrid.flat().filter(Boolean).length
      : activeCase.clues;

    if (solved && liveResult) {
      const ref = liveResult.prolog?.ok ? liveResult.prolog : liveResult.elixir;
      if (ref && ref.ok) {
        els.caseTag.textContent = ref.unique
          ? `${clueCount} clues · Unique`
          : `${clueCount} clues · ${ref.solutionCount}${ref.hasMore ? '+' : ''} sols`;
      } else {
        els.caseTag.textContent = isCustom ? `${clueCount} clues` : activeCase.tag;
      }
    } else {
      els.caseTag.textContent = isCustom ? `${clueCount} clues` : activeCase.tag;
    }

    if (!state.busy) {
      els.runBtnLabel.textContent = solved ? 'Re-solve' : 'Solve';
    }

    let prologSol = null;
    let elixirSol = null;
    let conflicts = activeCase.conflicts || [];

    if (isCustom && !solved) {
      conflicts = findLiveCustomConflicts(state.customGrid);
    }

    if (solved && liveResult) {
      if (liveResult.conflicts && liveResult.conflicts.length) {
        conflicts = liveResult.conflicts;
      }
      if (liveResult.prolog?.ok && liveResult.prolog.solutions.length) {
        const pSols = liveResult.prolog.solutions;
        prologSol = pSols[Math.min(state.solIndex, pSols.length - 1)];
      }
      if (liveResult.elixir?.ok && liveResult.elixir.solutions.length) {
        const eSols = liveResult.elixir.solutions;
        elixirSol = eSols[Math.min(state.solIndex, eSols.length - 1)];
      }
    }

    // Segment thumb
    const modeIndex = { prolog: 0, elixir: 1, split: 2 }[state.sudokuMode];
    els.segmentThumb.style.transform = `translateX(${modeIndex * 100}%)`;
    els.segmentBtns.forEach((btn) => {
      const active = btn.dataset.mode === state.sudokuMode;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-selected', String(active));
    });

    const showSplit = state.sudokuMode === 'split' && activeCase.kind !== 'missing';
    els.singleBoardFrame.classList.toggle('is-hidden', showSplit);
    els.splitBoardFrame.classList.toggle('is-hidden', !showSplit);

    const diffSet = solved && prologSol && elixirSol ? computeDiffSet(prologSol, elixirSol) : null;
    let activeSingleDiff = null;

    const showConflicts = solved || activeCase.kind === 'error' || isCustom ? conflicts : [];

    if (showSplit) {
      buildGridCells(els.prologSplitGrid, {
        inputGrid,
        solvedGrid: prologSol,
        lang: 'prolog',
        conflicts: showConflicts,
        diffSet,
        animate,
        editable: isCustom && !solved,
        malformed: activeCase.kind === 'malformed',
        missingFileName: activeCase.file,
      });
      buildGridCells(els.elixirSplitGrid, {
        inputGrid,
        solvedGrid: elixirSol,
        lang: 'elixir',
        conflicts: showConflicts,
        diffSet,
        animate,
        editable: isCustom && !solved,
        malformed: activeCase.kind === 'malformed',
        missingFileName: activeCase.file,
      });
    } else {
      const lang = state.sudokuMode === 'elixir' ? 'elixir' : 'prolog';
      const activeSol = lang === 'elixir' ? elixirSol : prologSol;
      const langRes = liveResult ? liveResult[lang] : null;
      const altSol =
        solved && langRes?.ok && langRes.solutions.length > 1
          ? langRes.solutions[(state.solIndex + 1) % langRes.solutions.length]
          : null;
      activeSingleDiff = altSol ? computeDiffSet(activeSol, altSol) : null;

      buildGridCells(els.mainGrid, {
        inputGrid,
        solvedGrid: activeSol,
        lang,
        conflicts: showConflicts,
        diffSet: activeSingleDiff,
        animate,
        editable: isCustom && !solved,
        malformed: activeCase.kind === 'malformed',
        missingFileName: activeCase.file,
      });
    }

    // Dynamic Solution Switcher (Sol 1 / Sol 2 / Sol 3 based on real count)
    const maxSols = solved && liveResult
      ? Math.max(liveResult.prolog?.solutions?.length || 0, liveResult.elixir?.solutions?.length || 0)
      : 0;
    const hasMultiple = maxSols > 1;
    els.solutionSwitcher.classList.toggle('is-hidden', !hasMultiple);
    if (hasMultiple) {
      els.solutionSwitcher.innerHTML = '';
      for (let i = 0; i < maxSols; i++) {
        const pill = document.createElement('button');
        pill.type = 'button';
        pill.className = `mini-pill${i === state.solIndex ? ' is-active' : ''}`;
        pill.textContent = `Sol ${i + 1}`;
        pill.addEventListener('click', () => {
          state.solIndex = i;
          renderSudokuWorkspace(getActiveProblem(), true);
        });
        els.solutionSwitcher.appendChild(pill);
      }
    }

    els.clearCustomBtn.classList.toggle('is-hidden', !isCustom);

    if (isCustom && !solved) {
      els.boardHint.textContent = 'Type 1–9 · Backspace clears · Enter runs Prolog + Elixir';
    } else if (showSplit && diffSet && diffSet.size > 0) {
      els.boardHint.textContent = `${diffSet.size} cells differ between Prolog & Elixir`;
    } else if (!showSplit && activeSingleDiff && activeSingleDiff.size > 0) {
      els.boardHint.textContent = `${activeSingleDiff.size} cells differ from next solution`;
    } else {
      els.boardHint.textContent = activeCase.description || '';
    }

    renderSudokuStats(activeCase, liveResult, solved, animate);
  }

  function renderSudokuStats(activeCase, liveResult, solved, animate) {
    if (!solved || !liveResult) {
      els.statProlog.textContent = '—';
      els.statElixir.textContent = '—';
      els.statDelta.textContent = 'Live';
      els.statDeltaLabel.textContent = 'Ready';
      setCompareCard(els.prologStatus, els.prologOutput, els.prologBar, 'prolog', 'Ready', '', `inputs/sudoku/${activeCase.kind === 'custom' ? '(custom grid)' : activeCase.file}`, 0, 'purple');
      setCompareCard(els.elixirStatus, els.elixirOutput, els.elixirBar, 'elixir', 'Ready', '', `inputs/sudoku/${activeCase.kind === 'custom' ? '(custom grid)' : activeCase.file}`, 0, 'teal');
      return;
    }

    const p = liveResult.prolog;
    const e = liveResult.elixir;

    if (p.ok && e.ok && p.timeMs != null && e.timeMs != null) {
      const pMs = Math.max(p.timeMs, 0.01);
      const eMs = Math.max(e.timeMs, 0.01);
      const elixirFaster = pMs >= eMs;
      const ratio = elixirFaster ? pMs / eMs : eMs / pMs;
      const isTie = Math.abs(pMs - eMs) < 0.005 || ratio < 1.05;

      if (animate) {
        animateMetric(els.statProlog, p.timeMs, 'ms', p.timeMs >= 100 ? 0 : 1);
        animateMetric(els.statElixir, e.timeMs, 'ms', e.timeMs >= 100 ? 0 : 1);
        animateMetric(els.statDelta, isTie ? 1.0 : ratio, '×', 1);
      } else {
        els.statProlog.innerHTML = `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>`;
        els.statElixir.innerHTML = `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>`;
        els.statDelta.innerHTML = `${(isTie ? 1.0 : ratio).toFixed(1)}<span class="stat-unit">×</span>`;
      }
      els.statDeltaLabel.textContent = isTie ? 'Same speed' : elixirFaster ? 'Elixir faster' : 'Prolog faster';

      const maxTime = Math.max(pMs, eMs);
      const pPct = Math.max(8, (pMs / maxTime) * 100);
      const ePct = Math.max(6, (eMs / maxTime) * 100);

      setCompareCard(els.prologStatus, els.prologOutput, els.prologBar, 'prolog', p.status, 'ok', p.output, pPct, 'purple');
      setCompareCard(els.elixirStatus, els.elixirOutput, els.elixirBar, 'elixir', e.status, 'ok', e.output, ePct, 'teal');
    } else if (!p.ok && !e.ok) {
      els.statProlog.innerHTML = p.timeMs != null ? `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>` : '—';
      els.statElixir.innerHTML = e.timeMs != null ? `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>` : '—';
      els.statDelta.textContent = 'Safe';
      els.statDeltaLabel.textContent = 'Handled';

      setCompareCard(els.prologStatus, els.prologOutput, els.prologBar, 'prolog', p.status || 'Error', 'error', p.output, 100, 'coral');
      setCompareCard(els.elixirStatus, els.elixirOutput, els.elixirBar, 'elixir', e.status || 'Error', 'error', e.output, 100, 'coral');
    } else {
      els.statProlog.innerHTML = p.timeMs != null ? `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>` : '—';
      els.statElixir.innerHTML = e.timeMs != null ? `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>` : '—';
      els.statDelta.textContent = 'Diff';
      els.statDeltaLabel.textContent = 'Result';

      setCompareCard(els.prologStatus, els.prologOutput, els.prologBar, 'prolog', p.status, p.ok ? 'ok' : 'error', p.output, p.ok ? 80 : 100, p.ok ? 'purple' : 'coral');
      setCompareCard(els.elixirStatus, els.elixirOutput, els.elixirBar, 'elixir', e.status, e.ok ? 'ok' : 'error', e.output, e.ok ? 80 : 100, e.ok ? 'teal' : 'coral');
    }
  }

  /* ------------------------------------------------------------------------
     2. Grammar Live Workspace + Interactive Parse Tree Visualizer
     ------------------------------------------------------------------------ */
  function parsePrologTerm(str) {
    let i = 0;
    const len = str.length;

    function skipWs() {
      while (i < len && /\s/.test(str[i])) i++;
    }

    function parseNode() {
      skipWs();
      let name = '';
      while (i < len && !/[\s(),]/.test(str[i])) {
        name += str[i++];
      }
      skipWs();
      if (i < len && str[i] === '(') {
        i++; // '('
        const children = [];
        while (i < len) {
          skipWs();
          if (str[i] === ')') {
            i++;
            break;
          }
          children.push(parseNode());
          skipWs();
          if (str[i] === ',') i++;
        }
        return { label: name, children };
      }
      return { label: name, leaf: true };
    }

    try {
      return parseNode();
    } catch (_) {
      return null;
    }
  }

  function renderTreeDom(node, lang = 'prolog') {
    if (!node) return document.createTextNode('');
    // Lexical leaf like det(the) or n(dog)
    if (node.children && node.children.length === 1 && node.children[0].leaf) {
      const el = document.createElement('div');
      el.className = 'tree-node is-pos';
      el.innerHTML = `<span class="tree-tag">${node.label}</span><span class="tree-word">${node.children[0].label}</span>`;
      return el;
    }

    const el = document.createElement('div');
    el.className = `tree-node is-phrase${lang === 'elixir' ? ' is-elixir' : ''}`;
    const tag = document.createElement('span');
    tag.className = 'tree-tag';
    tag.textContent = node.label;
    el.appendChild(tag);

    if (node.children && node.children.length) {
      const kids = document.createElement('div');
      kids.className = 'tree-children';
      node.children.forEach((child) => kids.appendChild(renderTreeDom(child, lang)));
      el.appendChild(kids);
    }
    return el;
  }

  async function ensureGrammarLexicon() {
    if (state.lexicon || state.lexiconLoading || !state.online) return;
    state.lexiconLoading = true;
    try {
      const data = await apiGet('/api/grammar/lexicon');
      if (data.ok && data.lexicon) {
        state.lexicon = data.lexicon;
        const prob = getActiveProblem();
        if (prob && prob.id === 'grammar') {
          renderLexiconChips();
        }
      }
    } catch (_) {
      // Lexicon will still populate on the next live grammar run
    } finally {
      state.lexiconLoading = false;
    }
  }

  function renderLexiconChips() {
    els.lexiconBar.innerHTML = '';
    if (!state.lexicon) return;

    const groups = [
      ['Det', state.lexicon.determiners],
      ['Adj', state.lexicon.adjectives],
      ['Noun', state.lexicon.nouns],
      ['Verb', state.lexicon.verbs],
      ['Prep', state.lexicon.prepositions],
    ];

    groups.forEach(([label, words]) => {
      if (!words || !words.length) return;
      const row = document.createElement('div');
      row.className = 'lexicon-group';
      const lbl = document.createElement('span');
      lbl.className = 'lexicon-label';
      lbl.textContent = label;
      row.appendChild(lbl);

      words.forEach((w) => {
        const chip = document.createElement('button');
        chip.type = 'button';
        chip.className = 'lex-chip';
        chip.textContent = w;
        chip.addEventListener('click', () => {
          const cur = els.grammarSentenceInput.value.trim();
          els.grammarSentenceInput.value = cur ? `${cur} ${w}` : w;
          state.grammarCustomText = els.grammarSentenceInput.value;
          els.grammarSentenceInput.focus();
        });
        row.appendChild(chip);
      });
      els.lexiconBar.appendChild(row);
    });
  }

  function renderGrammarWorkspace(prob, animate = false) {
    const activeCase = getActiveCase(prob);
    if (!activeCase) return;

    const isCustom = activeCase.kind === 'custom';
    const liveResult = state.grammarCache.get(activeCase.id) || null;

    els.grammarCaseTitle.textContent = activeCase.name;
    els.grammarCaseTag.textContent = isCustom
      ? state.grammarLang === 'elixir'
        ? 'Live CPS'
        : 'Live DCG'
      : activeCase.tag;
    els.gPrologAlgo.textContent = prob.prolog.algo;
    els.gElixirAlgo.textContent = prob.elixir.algo;

    if (!state.busy) {
      els.runBtnLabel.textContent = isCustom ? 'Check' : liveResult ? 'Re-check' : 'Check';
    }

    els.grammarCustomBox.classList.toggle('is-hidden', !isCustom);
    els.grammarFilters.classList.toggle('is-hidden', isCustom);

    if (isCustom) {
      if (els.grammarSentenceInput.value !== state.grammarCustomText) {
        els.grammarSentenceInput.value = state.grammarCustomText;
      }
      renderLexiconChips();
      if (!state.lexicon) ensureGrammarLexicon();
    }

    // Grammar engine toggle (Prolog / Elixir)
    const activeEngine = getActiveGrammarEngineResult(liveResult);
    const displayedLang = activeEngine.lang;
    const gLangIndex = state.grammarLang === 'elixir' ? 1 : 0;
    if (els.grammarLangThumb) {
      els.grammarLangThumb.style.transform = `translateX(${gLangIndex * 100}%)`;
    }
    els.grammarLangBtns.forEach((btn) => {
      const active = btn.dataset.grammarLang === state.grammarLang;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-selected', String(active));
    });

    // Update filter pills
    els.grammarFilters.querySelectorAll('.mini-pill').forEach((btn) => {
      btn.classList.toggle('is-active', btn.dataset.filter === state.grammarFilter);
    });

    // Build rows from active engine (Prolog or Elixir, with automatic fallback) OR raw input lines before first run
    let items = [];
    if (activeEngine.res && activeEngine.res.results && activeEngine.res.results.length) {
      items = activeEngine.res.results;
    } else if (!isCustom && activeCase.lines) {
      items = activeCase.lines.map((line, i) => ({
        index: i + 1,
        sentence: line,
        valid: null,
        tree: null,
        reason: null,
        line: null,
      }));
    }

    const filtered = isCustom
      ? items
      : items.filter((it) => {
        if (state.grammarFilter === 'valid') return it.valid === true;
        if (state.grammarFilter === 'invalid') return it.valid === false;
        return true;
      });

    els.grammarListCard.classList.toggle('is-hidden', isCustom && filtered.length === 0);
    els.grammarList.innerHTML = '';

    if (filtered.length === 0 && !isCustom) {
      els.grammarList.innerHTML = `<div class="panel-empty" style="padding: 20px;">No matching sentences</div>`;
    } else {
      if (state.grammarSelectedIndex >= filtered.length) state.grammarSelectedIndex = 0;
      const okMiniLabel = displayedLang === 'elixir' ? 'CPS OK' : 'DCG OK';
      filtered.forEach((item, idx) => {
        const row = document.createElement('button');
        row.type = 'button';
        row.className = `grammar-row${idx === state.grammarSelectedIndex ? ' is-active' : ''}`;

        const pillClass = item.valid === true ? 'is-valid' : item.valid === false ? 'is-invalid' : 'is-pending';
        const pillText = item.valid === true ? 'VALID' : item.valid === false ? 'INVALID' : `#${item.index}`;
        const mini = item.valid === true ? okMiniLabel : item.valid === false ? item.reason : 'Not run';

        row.innerHTML = `
          <span class="grammar-pill ${pillClass}">${pillText}</span>
          <span class="grammar-sentence">${item.sentence}</span>
          <span class="grammar-reason-mini">${mini}</span>
        `;
        row.addEventListener('click', () => {
          state.grammarSelectedIndex = idx;
          renderGrammarWorkspace(getActiveProblem(), false);
        });
        els.grammarList.appendChild(row);
      });
    }

    // Parse Tree Inspector for selected sentence
    const selected = filtered[state.grammarSelectedIndex] || null;
    const engineLabel = displayedLang === 'elixir' ? 'Elixir' : 'Prolog';
    if (!selected || selected.valid === null) {
      els.inspectorLabel.textContent = 'Parse Tree Inspector';
      els.inspectorBadge.className = 'status-badge';
      els.inspectorBadge.textContent = 'Ready';
      els.parseTreeStage.innerHTML = `<div class="code-preview is-muted">${isCustom ? 'Enter a sentence above and click Check (or press Enter) to parse live with Prolog (grammar.pl) & Elixir (grammar.exs).' : 'Click Check to parse every sentence live with Prolog (grammar.pl) & Elixir (grammar.exs).'}</div>`;
      els.parseRawTerm.classList.add('is-hidden');
    } else if (selected.valid) {
      els.inspectorLabel.textContent = `Parse Tree (${engineLabel}) · "${selected.sentence}"`;
      els.inspectorBadge.className = `status-badge ${displayedLang === 'elixir' ? 'is-ok-teal' : 'is-ok-purple'}`;
      els.inspectorBadge.textContent = 'VALID';
      els.parseTreeStage.innerHTML = '';
      const ast = parsePrologTerm(selected.tree);
      if (ast) {
        els.parseTreeStage.appendChild(renderTreeDom(ast, displayedLang));
      } else {
        els.parseTreeStage.textContent = selected.tree;
      }
      els.parseRawTerm.classList.remove('is-hidden');
      els.parseRawTerm.textContent = selected.tree;
    } else {
      els.inspectorLabel.textContent = `Rejected (${engineLabel}) · "${selected.sentence}"`;
      els.inspectorBadge.className = 'status-badge is-error';
      els.inspectorBadge.textContent = 'INVALID';
      els.parseTreeStage.innerHTML = `<div class="parse-reason-box">Reason: ${selected.reason}</div>`;
      els.parseRawTerm.classList.remove('is-hidden');
      els.parseRawTerm.textContent = selected.line;
    }

    // Grammar Statistics
    const p = liveResult?.prolog;
    const e = liveResult?.elixir;

    const pMs = p?.ok && p.timeMs != null ? Math.max(p.timeMs, 0.005) : null;
    const eMs = e?.ok && e.timeMs != null ? Math.max(e.timeMs, 0.005) : null;
    const maxGrammarMs = pMs && eMs ? Math.max(pMs, eMs) : null;

    if (activeEngine.res && activeEngine.res.ok) {
      const ref = activeEngine.res;
      els.gStatValid.textContent = `${ref.validCount}/${ref.total}`;
      const bothOk = Boolean(p?.ok && e?.ok && e.results?.length === p.results?.length);
      const parity = bothOk && p.results.every((r, i) => r.line === e.results[i]?.line);
      els.gStatValidLabel.textContent = parity ? 'Valid · Parity' : bothOk ? 'Valid · Diff' : 'Valid';
    } else {
      els.gStatValid.textContent = activeCase.lines?.length ? String(activeCase.lines.length) : '—';
      els.gStatValidLabel.textContent = isCustom ? 'Live' : 'Lines';
    }

    if (p && p.ok) {
      if (animate) {
        animateMetric(els.gStatProlog, p.timeMs, 'ms', p.timeMs >= 10 ? 1 : 2);
      } else {
        els.gStatProlog.innerHTML = `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>`;
      }

      const pPct = maxGrammarMs ? Math.max(10, (pMs / maxGrammarMs) * 100) : 100;
      setCompareCard(
        els.gPrologStatus,
        els.gPrologOutput,
        els.gPrologBar,
        'prolog',
        `${p.validCount}/${p.total} Valid`,
        'ok',
        `${prob.prolog.relPath} · ${p.total} checked in ${formatMs(p.timeMs)} ms`,
        pPct,
        'purple'
      );
    } else {
      els.gStatProlog.textContent = '—';
      const pErrText = p && (p.output || p.error);
      setCompareCard(
        els.gPrologStatus,
        els.gPrologOutput,
        els.gPrologBar,
        'prolog',
        prob.prolog.implemented ? (p ? p.status : 'Ready') : 'Pending',
        p && p.implemented && !p.ok ? 'error' : '',
        pErrText || (prob.prolog.implemented ? `${prob.prolog.relPath} (${formatBytes(prob.prolog.size)})` : 'prolog/grammar/grammar.pl is empty'),
        0,
        'purple'
      );
    }

    if (e && e.implemented && e.ok) {
      if (animate) {
        animateMetric(els.gStatElixir, e.timeMs, 'ms', e.timeMs >= 10 ? 1 : 2);
      } else {
        els.gStatElixir.innerHTML = `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>`;
      }
      const ePct = maxGrammarMs ? Math.max(10, (eMs / maxGrammarMs) * 100) : 100;
      setCompareCard(
        els.gElixirStatus,
        els.gElixirOutput,
        els.gElixirBar,
        'elixir',
        `${e.validCount}/${e.total} Valid`,
        'ok',
        `${prob.elixir.relPath} · ${e.total || 0} checked in ${formatMs(e.timeMs)} ms`,
        ePct,
        'teal'
      );
    } else {
      els.gStatElixir.textContent = '—';
      const eErrText = e && (e.output || e.error);
      setCompareCard(
        els.gElixirStatus,
        els.gElixirOutput,
        els.gElixirBar,
        'elixir',
        prob.elixir.implemented ? (e ? e.status : 'Ready') : 'Pending',
        e && e.implemented && !e.ok ? 'error' : '',
        eErrText || (prob.elixir.implemented ? `${prob.elixir.relPath} (${formatBytes(prob.elixir.size)})` : `${prob.elixir.relPath || 'elixir/grammar/grammar.exs'} is empty (0 B)`),
        0,
        'teal'
      );
    }
  }

  /* ------------------------------------------------------------------------
     3. Mystery Live Workspace
     ------------------------------------------------------------------------ */
  function parseMysteryTextClient(raw) {
    const suspects = [];
    const weapons = [];
    const rooms = [];
    const clues = [];
    let targetItem = null;

    for (const rawLine of String(raw || '').split(/\r?\n/)) {
      const line = rawLine.trim();
      if (!line) continue;
      const colonIdx = line.indexOf(':');
      if (colonIdx !== -1) {
        const key = line.slice(0, colonIdx).trim().toLowerCase();
        const parts = line
          .slice(colonIdx + 1)
          .split(',')
          .map((p) => p.trim().toLowerCase())
          .filter(Boolean);
        if (key === 'suspects') suspects.push(...parts);
        else if (key === 'weapons') weapons.push(...parts);
        else if (key === 'rooms') rooms.push(...parts);
        else if (key === 'culprit' && parts.length === 1) targetItem = parts[0];
      } else {
        const words = line.toLowerCase().split(/[ \t]+/).filter(Boolean);
        if (words.length === 3 && (words[0] === 'same' || words[0] === 'not')) {
          clues.push({ type: words[0], a: words[1], b: words[2] });
        }
      }
    }
    return { suspects, weapons, rooms, clues, targetItem };
  }

  function mysteryBadgeType(res) {
    if (!res || !res.ok) return 'error';
    if (res.status === 'SOLVED' || res.status === 'PARTIAL') return 'ok';
    return 'error';
  }

  function renderMysteryWorkspace(prob, animate = false) {
    const activeCase = getActiveCase(prob);
    if (!activeCase) return;

    const isCustom = activeCase.kind === 'custom';
    const liveResult = state.mysteryCache.get(activeCase.id) || null;
    const activeEngine = getActiveMysteryEngineResult(liveResult);
    const displayedLang = activeEngine.lang;
    const activeRes = activeEngine.res;

    els.mysteryCaseTitle.textContent = activeCase.name;
    els.myPrologAlgo.textContent = prob.prolog.algo;
    els.myElixirAlgo.textContent = prob.elixir.algo;

    if (activeRes && activeRes.ok) {
      els.mysteryCaseTag.textContent = activeRes.status;
    } else {
      els.mysteryCaseTag.textContent = activeCase.tag;
    }

    if (!state.busy) {
      els.runBtnLabel.textContent = isCustom ? 'Solve' : liveResult ? 'Re-solve' : 'Solve';
    }

    // Engine toggle thumb
    const mLangIndex = state.mysteryLang === 'elixir' ? 1 : 0;
    if (els.mysteryLangThumb) {
      els.mysteryLangThumb.style.transform = `translateX(${mLangIndex * 100}%)`;
    }
    els.mysteryLangBtns.forEach((btn) => {
      const active = btn.dataset.mysteryLang === state.mysteryLang;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-selected', String(active));
    });

    // Custom case editor visibility
    els.mysteryCustomBox.classList.toggle('is-hidden', !isCustom);
    if (isCustom && els.mysteryCaseInput.value !== state.mysteryCustomText) {
      els.mysteryCaseInput.value = state.mysteryCustomText;
    }

    // Entities & Clues card (live parsed result preferred, else file/custom preview)
    const parsed = (activeRes && activeRes.parsed) || (isCustom ? parseMysteryTextClient(state.mysteryCustomText) : activeCase.parsed);
    els.mysteryEntities.innerHTML = '';
    els.mysteryCluesList.innerHTML = '';

    if (parsed && (parsed.suspects?.length || parsed.weapons?.length || parsed.rooms?.length || parsed.clues?.length)) {
      els.mysteryCluesCard.classList.remove('is-hidden');
      els.mysteryTargetPill.textContent = parsed.targetItem ? `culprit: ${parsed.targetItem}` : 'No target';

      const groups = [
        ['Suspects', parsed.suspects || []],
        ['Weapons', parsed.weapons || []],
        ['Rooms', parsed.rooms || []],
      ];
      groups.forEach(([label, items]) => {
        if (!items.length) return;
        const row = document.createElement('div');
        row.className = 'mystery-entity-row';
        const lbl = document.createElement('span');
        lbl.className = 'mystery-entity-label';
        lbl.textContent = label;
        row.appendChild(lbl);

        items.forEach((name) => {
          const chip = document.createElement('span');
          chip.className = `entity-chip${name === parsed.targetItem ? ' is-target' : ''}`;
          chip.textContent = name;
          row.appendChild(chip);
        });
        els.mysteryEntities.appendChild(row);
      });

      if (parsed.clues && parsed.clues.length) {
        parsed.clues.forEach((clue) => {
          const row = document.createElement('div');
          row.className = 'mystery-clue-row';
          const badge = document.createElement('span');
          badge.className = `clue-badge ${clue.type === 'same' ? 'is-same' : 'is-not'}`;
          badge.textContent = clue.type;
          const pair = document.createElement('span');
          pair.textContent = `${clue.a}  ·  ${clue.b}`;
          row.appendChild(badge);
          row.appendChild(pair);
          els.mysteryCluesList.appendChild(row);
        });
      }
    } else {
      els.mysteryCluesCard.classList.toggle('is-hidden', isCustom);
      els.mysteryTargetPill.textContent = 'Empty';
    }

    // Verdict & Assignment Table
    const engineLabel = displayedLang === 'elixir' ? 'Elixir' : 'Prolog';
    if (!activeRes) {
      els.mysteryVerdictTitle.textContent = 'Deduction Verdict';
      els.mysteryVerdictBadge.className = 'status-badge';
      els.mysteryVerdictBadge.textContent = 'Ready';
      els.mysteryCulpritBanner.className = 'mystery-verdict-banner';
      els.mysteryCulpritBanner.textContent = isCustom
        ? 'Edit the case above or choose a preset, then click Solve (or press Ctrl+Enter).'
        : 'Click Solve to deduce the culprit live with Prolog (mystery.pl) & Elixir (mystery.exs).';
      els.mysteryTableWrap.classList.add('is-hidden');
      els.mysteryRawLine.classList.add('is-hidden');
    } else {
      const st = activeRes.status || 'ERROR';
      const isPositive = st === 'SOLVED' || st === 'PARTIAL';
      els.mysteryVerdictTitle.textContent = `Deduction Verdict (${engineLabel})`;
      els.mysteryVerdictBadge.className = `status-badge ${
        isPositive ? (displayedLang === 'elixir' ? 'is-ok-teal' : 'is-ok-purple') : 'is-error'
      }`;
      els.mysteryVerdictBadge.textContent = st;

      els.mysteryCulpritBanner.className = `mystery-verdict-banner ${
        isPositive ? (displayedLang === 'elixir' ? 'is-solved-teal' : 'is-solved-purple') : 'is-warn'
      }`;
      els.mysteryCulpritBanner.innerHTML = '';

      if (st === 'SOLVED' && activeRes.culprit) {
        els.mysteryCulpritBanner.appendChild(document.createTextNode('Unique solution found — culprit is '));
        const span = document.createElement('span');
        span.className = 'mystery-culprit-name';
        span.textContent = activeRes.culprit;
        els.mysteryCulpritBanner.appendChild(span);
      } else if (st === 'PARTIAL' && activeRes.culprit) {
        els.mysteryCulpritBanner.appendChild(document.createTextNode('Culprit is certain: '));
        const span = document.createElement('span');
        span.className = 'mystery-culprit-name';
        span.textContent = activeRes.culprit;
        els.mysteryCulpritBanner.appendChild(span);
        els.mysteryCulpritBanner.appendChild(document.createTextNode(' — other details are not certain.'));
      } else {
        els.mysteryCulpritBanner.textContent = activeRes.details || activeRes.error || activeRes.output || 'No result';
      }

      const assignments = activeRes.assignments || [];
      if (st === 'SOLVED' && assignments.length) {
        els.mysteryTableWrap.classList.remove('is-hidden');
        els.mysteryTableBody.innerHTML = '';
        assignments.forEach((row) => {
          const tr = document.createElement('tr');
          const isCulprit = row.suspect === activeRes.culprit;
          if (isCulprit) tr.className = 'is-culprit-row';

          const tdS = document.createElement('td');
          tdS.textContent = row.suspect;
          if (isCulprit) {
            const tag = document.createElement('span');
            tag.className = 'culprit-dot-tag';
            tag.textContent = 'Culprit';
            tdS.appendChild(tag);
          }
          const tdW = document.createElement('td');
          tdW.textContent = row.weapon;
          const tdR = document.createElement('td');
          tdR.textContent = row.room;

          tr.appendChild(tdS);
          tr.appendChild(tdW);
          tr.appendChild(tdR);
          els.mysteryTableBody.appendChild(tr);
        });
      } else {
        els.mysteryTableWrap.classList.add('is-hidden');
      }

      if (activeRes.line) {
        els.mysteryRawLine.classList.remove('is-hidden');
        els.mysteryRawLine.textContent = activeRes.line;
      } else {
        els.mysteryRawLine.classList.add('is-hidden');
      }
    }

    // Mystery Statistics
    const p = liveResult?.prolog;
    const e = liveResult?.elixir;
    const pMs = p?.ok && p.timeMs != null ? Math.max(p.timeMs, 0.005) : null;
    const eMs = e?.ok && e.timeMs != null ? Math.max(e.timeMs, 0.005) : null;
    const maxMyMs = pMs && eMs ? Math.max(pMs, eMs) : null;

    if (p?.ok && e?.ok) {
      const parity = p.line === e.line;
      els.myStatParity.textContent = parity ? 'Match' : 'Diff';
      els.myStatParityLabel.textContent = parity ? 'Output Parity' : 'Mismatch';
    } else if (activeRes && activeRes.ok) {
      els.myStatParity.textContent = activeRes.status === 'NO SOLUTION' ? 'None' : activeRes.status;
      els.myStatParityLabel.textContent = engineLabel;
    } else {
      els.myStatParity.textContent = 'Live';
      els.myStatParityLabel.textContent = 'Ready';
    }

    if (p && p.ok) {
      if (animate && p.timeMs != null) {
        animateMetric(els.myStatProlog, p.timeMs, 'ms', p.timeMs >= 10 ? 1 : 2);
      } else {
        els.myStatProlog.innerHTML = p.timeMs != null ? `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>` : '—';
      }
      const pPct = maxMyMs ? Math.max(10, (pMs / maxMyMs) * 100) : 100;
      const pBadge = mysteryBadgeType(p);
      setCompareCard(
        els.myPrologStatus,
        els.myPrologOutput,
        els.myPrologBar,
        'prolog',
        p.status,
        pBadge,
        p.line || p.details || 'OK',
        pPct,
        pBadge === 'ok' ? 'purple' : 'coral'
      );
    } else {
      els.myStatProlog.textContent = '—';
      setCompareCard(
        els.myPrologStatus,
        els.myPrologOutput,
        els.myPrologBar,
        'prolog',
        prob.prolog.implemented ? (p ? p.status : 'Ready') : 'Pending',
        p && p.implemented && !p.ok ? 'error' : '',
        (p && (p.output || p.error)) || (prob.prolog.implemented ? `${prob.prolog.relPath} (${formatBytes(prob.prolog.size)})` : 'prolog/mystery/mystery.pl is empty'),
        0,
        'purple'
      );
    }

    if (e && e.ok) {
      if (animate && e.timeMs != null) {
        animateMetric(els.myStatElixir, e.timeMs, 'ms', e.timeMs >= 10 ? 1 : 2);
      } else {
        els.myStatElixir.innerHTML = e.timeMs != null ? `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>` : '—';
      }
      const ePct = maxMyMs ? Math.max(10, (eMs / maxMyMs) * 100) : 100;
      const eBadge = mysteryBadgeType(e);
      setCompareCard(
        els.myElixirStatus,
        els.myElixirOutput,
        els.myElixirBar,
        'elixir',
        e.status,
        eBadge,
        e.line || e.details || 'OK',
        ePct,
        eBadge === 'ok' ? 'teal' : 'coral'
      );
    } else {
      els.myStatElixir.textContent = '—';
      setCompareCard(
        els.myElixirStatus,
        els.myElixirOutput,
        els.myElixirBar,
        'elixir',
        prob.elixir.implemented ? (e ? e.status : 'Ready') : 'Pending',
        e && e.implemented && !e.ok ? 'error' : '',
        (e && (e.output || e.error)) || (prob.elixir.implemented ? `${prob.elixir.relPath} (${formatBytes(prob.elixir.size)})` : 'elixir/mystery/mystery.exs is empty'),
        0,
        'teal'
      );
    }
  }

  /* ------------------------------------------------------------------------
     4. Generic Dynamic Workspace (for newly added custom problem folders)
     ------------------------------------------------------------------------ */
  function renderGenericWorkspace(prob, animate = false) {
    const activeCase = getActiveCase(prob);
    const cacheKey = `${prob.id}:${activeCase ? activeCase.id : 'none'}`;
    const liveResult = state.genericCache.get(cacheKey) || null;

    els.genericTitle.textContent = activeCase ? activeCase.name : prob.name;
    els.genericTag.textContent = activeCase ? activeCase.tag : prob.statusLabel;
    els.mPrologAlgo.textContent = prob.prolog.algo;
    els.mElixirAlgo.textContent = prob.elixir.algo;

    if (!state.busy) {
      els.runBtnLabel.textContent = 'Run';
    }

    // Input file preview
    if (activeCase) {
      els.genericInputLabel.textContent = `${prob.inputDirRel}/${activeCase.file}`;
      els.genericInputSize.textContent = formatBytes(activeCase.size);
      if (activeCase.content && activeCase.content.trim()) {
        els.genericInputPreview.classList.remove('is-muted');
        els.genericInputPreview.textContent = activeCase.content;
      } else {
        els.genericInputPreview.classList.add('is-muted');
        els.genericInputPreview.textContent = 'Empty input file (0 bytes). Add test data here and this panel updates automatically.';
      }
    } else {
      els.genericInputLabel.textContent = `${prob.inputDirRel}/`;
      els.genericInputSize.textContent = '0 files';
      els.genericInputPreview.classList.add('is-muted');
      els.genericInputPreview.textContent = `No .txt files in ${prob.inputDirRel}/ yet.`;
    }

    // Discovered files status grid
    els.genericStatusGrid.innerHTML = '';
    const statusItems = [
      {
        path: prob.prolog.relPath || `prolog/${prob.id}/${prob.id}.pl`,
        ready: prob.prolog.implemented,
        meta: prob.prolog.implemented ? `Ready · ${formatBytes(prob.prolog.size)}` : 'Empty · Not implemented yet',
      },
      {
        path: prob.elixir.relPath || `elixir/${prob.id}/${prob.id}.exs`,
        ready: prob.elixir.implemented,
        meta: prob.elixir.implemented ? `Ready · ${formatBytes(prob.elixir.size)}` : 'Empty · Not implemented yet',
      },
      {
        path: `${prob.inputDirRel}/`,
        ready: prob.populatedFileCount > 0,
        meta: `${prob.populatedFileCount} of ${prob.fileCount} .txt files populated`,
      },
    ];

    statusItems.forEach((item) => {
      const tile = document.createElement('div');
      tile.className = `file-status-tile${item.ready ? ' is-ready' : ''}`;
      tile.innerHTML = `
        <span class="file-status-path" title="${item.path}">${item.path}</span>
        <span class="file-status-meta">${item.meta}</span>
      `;
      els.genericStatusGrid.appendChild(tile);
    });

    // Execution stdout/stderr outputs
    const showOutputs = Boolean(liveResult && (liveResult.prolog.implemented || liveResult.elixir.implemented));
    els.genericOutputs.classList.toggle('is-hidden', !showOutputs);
    if (showOutputs) {
      els.genPrologOutBadge.textContent = liveResult.prolog.status;
      els.genPrologOutBadge.className = `status-badge ${liveResult.prolog.ok ? 'is-ok-purple' : liveResult.prolog.implemented ? 'is-error' : ''}`;
      els.genPrologStdout.textContent = liveResult.prolog.stdout || liveResult.prolog.stderr || '(no output)';

      els.genElixirOutBadge.textContent = liveResult.elixir.status;
      els.genElixirOutBadge.className = `status-badge ${liveResult.elixir.ok ? 'is-ok-teal' : liveResult.elixir.implemented ? 'is-error' : ''}`;
      els.genElixirStdout.textContent = liveResult.elixir.stdout || liveResult.elixir.stderr || '(no output)';
    }

    // Right stats column
    const p = liveResult?.prolog;
    const e = liveResult?.elixir;

    const pMs = p?.ok && p.timeMs != null ? Math.max(p.timeMs, 0.01) : null;
    const eMs = e?.ok && e.timeMs != null ? Math.max(e.timeMs, 0.01) : null;
    const maxGenMs = pMs && eMs ? Math.max(pMs, eMs) : null;

    if (animate && p?.timeMs != null) {
      animateMetric(els.mStatProlog, p.timeMs, 'ms', p.timeMs >= 100 ? 0 : 1);
    } else {
      els.mStatProlog.innerHTML = p?.timeMs != null ? `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>` : '—';
    }
    if (animate && e?.timeMs != null) {
      animateMetric(els.mStatElixir, e.timeMs, 'ms', e.timeMs >= 100 ? 0 : 1);
    } else {
      els.mStatElixir.innerHTML = e?.timeMs != null ? `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>` : '—';
    }

    if (els.mStatPrologLabel) {
      const pIsWall = p?.timingKind === 'process';
      els.mStatPrologLabel.textContent = pIsWall ? 'Prolog (wall)' : 'Prolog';
      els.mStatPrologLabel.title = pIsWall ? 'End-to-end process wall time (includes interpreter startup)' : 'Reported solver time';
    }
    if (els.mStatElixirLabel) {
      const eIsWall = e?.timingKind === 'process';
      els.mStatElixirLabel.textContent = eIsWall ? 'Elixir (wall)' : 'Elixir';
      els.mStatElixirLabel.title = eIsWall ? 'End-to-end process wall time (includes BEAM VM startup)' : 'Reported solver time';
    }

    els.mStatStatus.textContent = prob.status === 'ready' ? 'Ready' : `${prob.progress}%`;
    els.mStatStatusLabel.textContent = prob.statusLabel;

    const pBarPct = p && p.ok ? (maxGenMs ? Math.max(10, (pMs / maxGenMs) * 100) : 100) : 0;
    const eBarPct = e && e.ok ? (maxGenMs ? Math.max(10, (eMs / maxGenMs) * 100) : 100) : 0;

    setCompareCard(
      els.mPrologStatus,
      els.mPrologOutput,
      els.mPrologBar,
      'prolog',
      p ? p.status : prob.prolog.implemented ? 'Ready' : 'Pending',
      p ? (p.ok ? 'ok' : p.implemented ? 'error' : '') : '',
      p ? p.stdout || p.stderr || 'No output' : prob.prolog.implemented ? prob.prolog.relPath : `prolog/${prob.id}/${prob.id}.pl is empty`,
      pBarPct,
      'purple'
    );

    setCompareCard(
      els.mElixirStatus,
      els.mElixirOutput,
      els.mElixirBar,
      'elixir',
      e ? e.status : prob.elixir.implemented ? 'Ready' : 'Pending',
      e ? (e.ok ? 'ok' : e.implemented ? 'error' : '') : '',
      e ? e.stdout || e.stderr || 'No output' : prob.elixir.implemented ? prob.elixir.relPath : `elixir/${prob.id}/${prob.id}.exs is empty`,
      eBarPct,
      'teal'
    );
  }

  /* ------------------------------------------------------------------------
     Actions: Switch Problem, Switch Case, Live Run, Reset
     ------------------------------------------------------------------------ */
  function selectProblem(problemId) {
    state.problemId = problemId;
    renderChrome();
    renderActiveWorkspace(false);

    const prob = getActiveProblem();
    const activeCase = getActiveCase(prob);
    if (prob && prob.id === 'grammar' && activeCase && activeCase.kind === 'sentences' && !state.grammarCache.has(activeCase.id)) {
      runActiveAction();
    } else if (prob && prob.id === 'mystery' && activeCase && activeCase.kind === 'case' && !state.mysteryCache.has(activeCase.id)) {
      runActiveAction();
    }
  }

  function selectCase(caseId) {
    const prob = getActiveProblem();
    if (!prob) return;
    state.caseIdByProblem[prob.id] = caseId;

    if (prob.id === 'sudoku') {
      state.solIndex = 0;
      state.selectedCell = caseId === 'custom' ? [0, 0] : null;
      state.sudokuSolved.delete(caseId);
    } else if (prob.id === 'grammar') {
      state.grammarSelectedIndex = 0;
    }

    renderRightPanel();
    renderActiveWorkspace(false);

    if (prob.id === 'grammar' && caseId !== 'custom' && !state.grammarCache.has(caseId)) {
      runActiveAction();
    } else if (prob.id === 'mystery' && caseId !== 'custom' && !state.mysteryCache.has(caseId)) {
      runActiveAction();
    }
  }

  function shakeSudokuBoard() {
    const frame = state.sudokuMode === 'split' ? els.splitBoardFrame : els.singleBoardFrame;
    frame.classList.remove('is-shake');
    void frame.offsetWidth;
    frame.classList.add('is-shake');
  }

  function isStillActive(reqProbId, reqCaseId) {
    const curProb = getActiveProblem();
    const curCase = getActiveCase(curProb);
    return Boolean(curProb && curProb.id === reqProbId && (curCase ? curCase.id : null) === reqCaseId);
  }

  async function runActiveAction() {
    if (!state.online) return;
    const prob = getActiveProblem();
    const activeCase = getActiveCase(prob);
    if (!prob) return;

    const reqProbId = prob.id;
    const reqCaseId = activeCase ? activeCase.id : null;
    const reqSeq = ++state.requestSeq;

    if (reqProbId === 'sudoku') {
      if (!activeCase) return;
      setBusy(true, 'Solving…');
      try {
        const payload =
          activeCase.kind === 'custom'
            ? { grid: state.customGrid }
            : { file: activeCase.file };

        const result = await apiPost('/api/sudoku/solve', payload);
        state.sudokuCache.set(reqCaseId, result);
        state.sudokuSolved.add(reqCaseId);

        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          state.solIndex = 0;
          renderRightPanel();
          renderSudokuWorkspace(getActiveProblem(), true);
          if (!result.prolog?.ok && !result.elixir?.ok) {
            shakeSudokuBoard();
          }
        } else if (getActiveProblem()?.id === 'sudoku') {
          renderRightPanel();
        }
      } catch (err) {
        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          setCompareCard(els.prologStatus, els.prologOutput, els.prologBar, 'prolog', 'Error', 'error', err.message, 100, 'coral');
          setCompareCard(els.elixirStatus, els.elixirOutput, els.elixirBar, 'elixir', 'Error', 'error', err.message, 100, 'coral');
        }
      } finally {
        if (reqSeq === state.requestSeq) {
          setBusy(false, isStillActive(reqProbId, reqCaseId) ? 'Re-solve' : undefined);
          if (!isStillActive(reqProbId, reqCaseId)) renderActiveWorkspace(false);
        }
      }
      return;
    }

    if (reqProbId === 'grammar') {
      if (!activeCase) return;
      const isCustom = activeCase.kind === 'custom';
      const sentence = isCustom ? els.grammarSentenceInput.value.trim() : null;
      if (isCustom && !sentence) {
        els.grammarSentenceInput.focus();
        return;
      }
      if (isCustom) state.grammarCustomText = sentence;

      setBusy(true, 'Checking…');
      try {
        const payload = isCustom ? { sentence } : { file: activeCase.file };
        const result = await apiPost('/api/grammar/run', payload);
        const liveLexicon = result.prolog?.lexicon || result.elixir?.lexicon;
        if (liveLexicon) {
          state.lexicon = liveLexicon;
        }
        state.grammarCache.set(reqCaseId, result);

        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          state.grammarSelectedIndex = 0;
          renderRightPanel();
          renderGrammarWorkspace(getActiveProblem(), true);
        } else if (getActiveProblem()?.id === 'grammar') {
          renderRightPanel();
        }
      } catch (err) {
        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          setCompareCard(els.gPrologStatus, els.gPrologOutput, els.gPrologBar, 'prolog', 'Error', 'error', err.message, 100, 'coral');
          setCompareCard(els.gElixirStatus, els.gElixirOutput, els.gElixirBar, 'elixir', 'Error', 'error', err.message, 100, 'coral');
        }
      } finally {
        if (reqSeq === state.requestSeq) {
          setBusy(false, isStillActive(reqProbId, reqCaseId) ? (isCustom ? 'Check' : 'Re-check') : undefined);
          if (!isStillActive(reqProbId, reqCaseId)) renderActiveWorkspace(false);
        }
      }
      return;
    }

    if (reqProbId === 'mystery') {
      if (!activeCase) return;
      const isCustom = activeCase.kind === 'custom';
      const content = isCustom ? els.mysteryCaseInput.value : null;
      if (isCustom && !content.trim()) {
        els.mysteryCaseInput.focus();
        return;
      }
      if (isCustom) state.mysteryCustomText = content;

      setBusy(true, 'Solving…');
      try {
        const payload = isCustom ? { content } : { file: activeCase.file };
        const result = await apiPost('/api/mystery/run', payload);
        state.mysteryCache.set(reqCaseId, result);

        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          renderRightPanel();
          renderMysteryWorkspace(getActiveProblem(), true);
        } else if (getActiveProblem()?.id === 'mystery') {
          renderRightPanel();
        }
      } catch (err) {
        if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
          setCompareCard(els.myPrologStatus, els.myPrologOutput, els.myPrologBar, 'prolog', 'Error', 'error', err.message, 100, 'coral');
          setCompareCard(els.myElixirStatus, els.myElixirOutput, els.myElixirBar, 'elixir', 'Error', 'error', err.message, 100, 'coral');
        }
      } finally {
        if (reqSeq === state.requestSeq) {
          setBusy(false, isStillActive(reqProbId, reqCaseId) ? (isCustom ? 'Solve' : 'Re-solve') : undefined);
          if (!isStillActive(reqProbId, reqCaseId)) renderActiveWorkspace(false);
        }
      }
      return;
    }

    // Generic fallback runner
    setBusy(true, 'Running…');
    try {
      const payload = { problem: reqProbId, ...(activeCase ? { file: activeCase.file } : {}) };
      const result = await apiPost('/api/problem/run', payload);
      state.genericCache.set(`${reqProbId}:${reqCaseId || 'none'}`, result);
      if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
        renderGenericWorkspace(getActiveProblem(), true);
      }
    } catch (err) {
      if (reqSeq === state.requestSeq && isStillActive(reqProbId, reqCaseId)) {
        setCompareCard(els.mPrologStatus, els.mPrologOutput, els.mPrologBar, 'prolog', 'Error', 'error', err.message, 100, 'coral');
        setCompareCard(els.mElixirStatus, els.mElixirOutput, els.mElixirBar, 'elixir', 'Error', 'error', err.message, 100, 'coral');
      }
    } finally {
      if (reqSeq === state.requestSeq) {
        setBusy(false, isStillActive(reqProbId, reqCaseId) ? 'Run' : undefined);
        if (!isStillActive(reqProbId, reqCaseId)) renderActiveWorkspace(false);
      }
    }
  }

  function resetCurrentView() {
    const prob = getActiveProblem();
    const activeCase = getActiveCase(prob);
    if (!prob || !activeCase) return;

    if (prob.id === 'sudoku') {
      state.sudokuSolved.delete(activeCase.id);
      state.solIndex = 0;
      renderRightPanel();
      renderSudokuWorkspace(prob, false);
    } else if (prob.id === 'grammar') {
      state.grammarCache.delete(activeCase.id);
      state.grammarSelectedIndex = 0;
      renderRightPanel();
      renderGrammarWorkspace(prob, false);
    } else if (prob.id === 'mystery') {
      state.mysteryCache.delete(activeCase.id);
      renderRightPanel();
      renderMysteryWorkspace(prob, false);
    } else {
      state.genericCache.delete(`${prob.id}:${activeCase.id}`);
      renderGenericWorkspace(prob, false);
    }
  }

  /* ------------------------------------------------------------------------
     Event Listeners
     ------------------------------------------------------------------------ */
  els.refreshBtn.addEventListener('click', () => {
    loadProject({ clearCaches: true, autoRun: false, refreshRuntimes: true });
  });

  els.runBtn.addEventListener('click', runActiveAction);
  els.resetBtn.addEventListener('click', resetCurrentView);

  els.segmentBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      state.sudokuMode = btn.dataset.mode;
      renderRightPanel();
      renderSudokuWorkspace(getActiveProblem(), false);
    });
  });

  els.clearCustomBtn.addEventListener('click', () => {
    state.customGrid = Array.from({ length: 9 }, () => Array(9).fill(0));
    state.sudokuSolved.delete('custom');
    state.sudokuCache.delete('custom');
    state.selectedCell = [0, 0];
    renderRightPanel();
    renderSudokuWorkspace(getActiveProblem(), false);
  });

  els.grammarLangBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      state.grammarLang = btn.dataset.grammarLang;
      renderRightPanel();
      renderGrammarWorkspace(getActiveProblem(), false);
    });
  });

  els.grammarFilters.querySelectorAll('.mini-pill').forEach((btn) => {
    btn.addEventListener('click', () => {
      state.grammarFilter = btn.dataset.filter;
      state.grammarSelectedIndex = 0;
      renderGrammarWorkspace(getActiveProblem(), false);
    });
  });

  els.grammarSentenceInput.addEventListener('input', (e) => {
    state.grammarCustomText = e.target.value;
  });

  els.grammarSentenceInput.addEventListener('keydown', (e) => {
    if (e.key === 'Enter') {
      e.preventDefault();
      runActiveAction();
    }
  });

  els.clearGrammarBtn.addEventListener('click', () => {
    state.grammarCustomText = '';
    els.grammarSentenceInput.value = '';
    state.grammarCache.delete('custom');
    renderRightPanel();
    renderGrammarWorkspace(getActiveProblem(), false);
    els.grammarSentenceInput.focus();
  });

  els.mysteryLangBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      state.mysteryLang = btn.dataset.mysteryLang;
      renderRightPanel();
      renderMysteryWorkspace(getActiveProblem(), false);
    });
  });

  els.mysteryPresets.querySelectorAll('[data-mystery-preset]').forEach((btn) => {
    btn.addEventListener('click', () => {
      const key = btn.dataset.mysteryPreset;
      if (!MYSTERY_PRESETS[key]) return;
      state.mysteryCustomText = MYSTERY_PRESETS[key];
      els.mysteryCaseInput.value = state.mysteryCustomText;
      state.mysteryCache.delete('custom');
      renderMysteryWorkspace(getActiveProblem(), false);
      runActiveAction();
    });
  });

  els.clearMysteryBtn.addEventListener('click', () => {
    state.mysteryCustomText = '';
    els.mysteryCaseInput.value = '';
    state.mysteryCache.delete('custom');
    renderRightPanel();
    renderMysteryWorkspace(getActiveProblem(), false);
    els.mysteryCaseInput.focus();
  });

  els.mysteryCaseInput.addEventListener('input', (e) => {
    state.mysteryCustomText = e.target.value;
    state.mysteryCache.delete('custom');
    renderMysteryWorkspace(getActiveProblem(), false);
  });

  els.mysteryCaseInput.addEventListener('keydown', (e) => {
    if ((e.ctrlKey || e.metaKey) && e.key === 'Enter') {
      e.preventDefault();
      runActiveAction();
    }
  });

  // Keyboard editing for Custom Sudoku & quick navigation
  document.addEventListener('keydown', (e) => {
    if (document.activeElement === els.grammarSentenceInput || document.activeElement === els.mysteryCaseInput) return;

    const prob = getActiveProblem();
    if (!prob || prob.id !== 'sudoku') return;
    const activeCase = getActiveCase(prob);
    if (!activeCase) return;

    if (e.key === 'Enter') {
      if (e.target && e.target.closest('button, input, textarea, select, a')) return;
      runActiveAction();
      return;
    }

    if (!state.selectedCell) return;
    const [r, c] = state.selectedCell;

    if (e.key === 'ArrowUp') {
      e.preventDefault();
      state.selectedCell = [(r + 8) % 9, c];
      renderSudokuWorkspace(prob, false);
      return;
    }
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      state.selectedCell = [(r + 1) % 9, c];
      renderSudokuWorkspace(prob, false);
      return;
    }
    if (e.key === 'ArrowLeft') {
      e.preventDefault();
      state.selectedCell = [r, (c + 8) % 9];
      renderSudokuWorkspace(prob, false);
      return;
    }
    if (e.key === 'ArrowRight') {
      e.preventDefault();
      state.selectedCell = [r, (c + 1) % 9];
      renderSudokuWorkspace(prob, false);
      return;
    }

    if (activeCase.kind === 'custom' && !state.sudokuSolved.has('custom')) {
      if (/^[1-9]$/.test(e.key)) {
        state.customGrid[r][c] = Number(e.key);
        renderSudokuWorkspace(prob, false);
      } else if (e.key === 'Backspace' || e.key === 'Delete' || e.key === '0') {
        state.customGrid[r][c] = 0;
        renderSudokuWorkspace(prob, false);
      }
    }
  });

  /* ------------------------------------------------------------------------
     Boot
     ------------------------------------------------------------------------ */
  connectLiveEvents();
  loadProject({ clearCaches: true, autoRun: true });
})();
