/* ==========================================================================
   Prolog vs. Elixir — Minimalist Interactive Showcase (Sudoku Active)
   Verified outputs & timings sourced from output/prolog & output/elixir
   ========================================================================== */

(() => {
  'use strict';

  /* ------------------------------------------------------------------------
     Verified Shared Sudoku Benchmark Dataset
     ------------------------------------------------------------------------ */
  const SUDOKU_CASES = [
    {
      id: 'easy',
      group: 'Solvable',
      name: 'Easy',
      file: 'easy.txt',
      tag: '30 clues',
      metric: '1.2 ms',
      accent: 'purple',
      kind: 'unique',
      input: [
        [5, 3, 0, 0, 7, 0, 0, 0, 0],
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3],
        [4, 0, 0, 8, 0, 3, 0, 0, 1],
        [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0],
        [0, 0, 0, 4, 1, 9, 0, 0, 5],
        [0, 0, 0, 0, 8, 0, 0, 7, 9],
      ],
      prolog: {
        timeMs: 13.19,
        status: 'PASS',
        ok: true,
        output: 'ok(Solution) · Unique',
        solutions: [
          [
            [5, 3, 4, 6, 7, 8, 9, 1, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [1, 9, 8, 3, 4, 2, 5, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [3, 4, 5, 2, 8, 6, 1, 7, 9],
          ],
        ],
      },
      elixir: {
        timeMs: 1.23,
        status: 'PASS',
        ok: true,
        output: '{:ok, solution} · Unique',
        solutions: [
          [
            [5, 3, 4, 6, 7, 8, 9, 1, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [1, 9, 8, 3, 4, 2, 5, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [3, 4, 5, 2, 8, 6, 1, 7, 9],
          ],
        ],
      },
    },
    {
      id: 'hard',
      group: 'Solvable',
      name: 'Hard',
      file: 'hard.txt',
      tag: '21 clues',
      metric: '33.4 ms',
      accent: 'purple',
      kind: 'unique',
      input: [
        [8, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 3, 6, 0, 0, 0, 0, 0],
        [0, 7, 0, 0, 9, 0, 2, 0, 0],
        [0, 5, 0, 0, 0, 7, 0, 0, 0],
        [0, 0, 0, 0, 4, 5, 7, 0, 0],
        [0, 0, 0, 1, 0, 0, 0, 3, 0],
        [0, 0, 1, 0, 0, 0, 0, 6, 8],
        [0, 0, 8, 5, 0, 0, 0, 1, 0],
        [0, 9, 0, 0, 0, 0, 4, 0, 0],
      ],
      prolog: {
        timeMs: 140.64,
        status: 'PASS',
        ok: true,
        output: 'ok(Solution) · Unique',
        solutions: [
          [
            [8, 1, 2, 7, 5, 3, 6, 4, 9],
            [9, 4, 3, 6, 8, 2, 1, 7, 5],
            [6, 7, 5, 4, 9, 1, 2, 8, 3],
            [1, 5, 4, 2, 3, 7, 8, 9, 6],
            [3, 6, 9, 8, 4, 5, 7, 2, 1],
            [2, 8, 7, 1, 6, 9, 5, 3, 4],
            [5, 2, 1, 9, 7, 4, 3, 6, 8],
            [4, 3, 8, 5, 2, 6, 9, 1, 7],
            [7, 9, 6, 3, 1, 8, 4, 5, 2],
          ],
        ],
      },
      elixir: {
        timeMs: 33.38,
        status: 'PASS',
        ok: true,
        output: '{:ok, solution} · Unique',
        solutions: [
          [
            [8, 1, 2, 7, 5, 3, 6, 4, 9],
            [9, 4, 3, 6, 8, 2, 1, 7, 5],
            [6, 7, 5, 4, 9, 1, 2, 8, 3],
            [1, 5, 4, 2, 3, 7, 8, 9, 6],
            [3, 6, 9, 8, 4, 5, 7, 2, 1],
            [2, 8, 7, 1, 6, 9, 5, 3, 4],
            [5, 2, 1, 9, 7, 4, 3, 6, 8],
            [4, 3, 8, 5, 2, 6, 9, 1, 7],
            [7, 9, 6, 3, 1, 8, 4, 5, 2],
          ],
        ],
      },
    },
    {
      id: 'multiple',
      group: 'Solvable',
      name: 'Multiple',
      file: 'multiple.txt',
      tag: '3+ sols',
      metric: '0.5 ms',
      accent: 'teal',
      kind: 'multiple',
      input: [
        [0, 0, 0, 0, 7, 0, 0, 0, 0],
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3],
        [4, 0, 0, 8, 0, 3, 0, 0, 1],
        [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0],
        [0, 0, 0, 4, 1, 9, 0, 0, 5],
        [0, 0, 0, 0, 8, 0, 0, 0, 0],
      ],
      prolog: {
        timeMs: 18.97,
        status: '3+ Sols',
        ok: true,
        output: 'ok([S1, S2, S3]) · CLP(FD)',
        solutions: [
          [
            [3, 4, 5, 6, 7, 8, 9, 1, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [1, 9, 8, 3, 4, 2, 5, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [5, 3, 4, 2, 8, 6, 1, 7, 9],
          ],
          [
            [5, 3, 4, 6, 7, 8, 9, 1, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [1, 9, 8, 3, 4, 2, 5, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [3, 4, 5, 2, 8, 6, 1, 7, 9],
          ],
        ],
      },
      elixir: {
        timeMs: 0.51,
        status: '3+ Sols',
        ok: true,
        output: '{:ok, [s1, s2, s3]} · MRV',
        solutions: [
          [
            [1, 3, 4, 6, 7, 8, 5, 9, 2],
            [6, 7, 2, 1, 9, 5, 3, 4, 8],
            [5, 9, 8, 3, 4, 2, 1, 6, 7],
            [8, 5, 9, 7, 6, 1, 4, 2, 3],
            [4, 2, 6, 8, 5, 3, 9, 7, 1],
            [7, 1, 3, 9, 2, 4, 8, 5, 6],
            [9, 6, 1, 5, 3, 7, 2, 8, 4],
            [2, 8, 7, 4, 1, 9, 6, 3, 5],
            [3, 4, 5, 2, 8, 6, 7, 1, 9],
          ],
          [
            [3, 4, 1, 6, 7, 8, 9, 5, 2],
            [6, 7, 2, 1, 9, 5, 4, 3, 8],
            [5, 9, 8, 3, 4, 2, 1, 6, 7],
            [8, 1, 9, 7, 6, 4, 5, 2, 3],
            [4, 2, 6, 8, 5, 3, 7, 9, 1],
            [7, 3, 5, 9, 2, 1, 8, 4, 6],
            [1, 6, 4, 5, 3, 7, 2, 8, 9],
            [2, 8, 3, 4, 1, 9, 6, 7, 5],
            [9, 5, 7, 2, 8, 6, 3, 1, 4],
          ],
        ],
      },
    },
    {
      id: 'duplicate',
      group: 'Edge Cases',
      name: 'Duplicate',
      file: 'invalid_duplicate.txt',
      tag: 'Row 1 · 5',
      metric: 'Error',
      accent: 'coral',
      kind: 'error',
      conflicts: [
        [0, 0],
        [0, 2],
      ],
      input: [
        [5, 3, 5, 0, 7, 0, 0, 0, 0],
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
        [8, 0, 0, 0, 6, 0, 0, 0, 3],
        [4, 0, 0, 8, 0, 3, 0, 0, 1],
        [7, 0, 0, 0, 2, 0, 0, 0, 6],
        [0, 6, 0, 0, 0, 0, 2, 8, 0],
        [0, 0, 0, 4, 1, 9, 0, 0, 5],
        [0, 0, 0, 0, 8, 0, 0, 7, 9],
      ],
      prolog: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: 'error(invalid_board(duplicate_clue(row,1,5)))',
      },
      elixir: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: '{:error, {:invalid_board, {:duplicate_clue, :row, 1, 5}}}',
      },
    },
    {
      id: 'unsolvable',
      group: 'Edge Cases',
      name: 'Unsolvable',
      file: 'unsolvable.txt',
      tag: 'No solution',
      metric: 'Error',
      accent: 'coral',
      kind: 'error',
      conflicts: [[0, 0]],
      input: [
        [0, 2, 3, 4, 5, 6, 7, 8, 9],
        [1, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
        [0, 0, 0, 0, 0, 0, 0, 0, 0],
      ],
      prolog: {
        timeMs: null,
        status: 'Unsolvable',
        ok: false,
        output: 'error(unsolvable)',
      },
      elixir: {
        timeMs: null,
        status: 'Unsolvable',
        ok: false,
        output: '{:error, :unsolvable}',
      },
    },
    {
      id: 'malformed',
      group: 'Edge Cases',
      name: 'Malformed',
      file: 'malformed.txt',
      tag: '3 / 9 rows',
      metric: 'Error',
      accent: 'coral',
      kind: 'malformed',
      input: [
        [5, 3, 0, 0, 7, 0, 0, 0, 0],
        [6, 0, 0, 1, 9, 5, 0, 0, 0],
        [0, 9, 8, 0, 0, 0, 0, 6, 0],
      ],
      prolog: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: 'error(invalid_board(wrong_row_count(3)))',
      },
      elixir: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: '{:error, {:invalid_board, {:wrong_row_count, 3}}}',
      },
    },
    {
      id: 'missing',
      group: 'Edge Cases',
      name: 'Missing',
      file: 'nonexistent.txt',
      tag: 'No file',
      metric: 'Error',
      accent: 'coral',
      kind: 'missing',
      input: null,
      prolog: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: 'error(invalid_board(file_not_found(nonexistent.txt)))',
      },
      elixir: {
        timeMs: null,
        status: 'Caught',
        ok: false,
        output: '{:error, {:invalid_board, {:file_not_found, "nonexistent.txt"}}}',
      },
    },
    {
      id: 'custom',
      group: 'Playground',
      name: 'Custom',
      file: 'Click cells · 1–9',
      tag: 'Editable',
      metric: 'Edit',
      accent: 'dark',
      kind: 'custom',
      input: Array.from({ length: 9 }, () => Array(9).fill(0)),
    },
  ];

  /* ------------------------------------------------------------------------
     Application State
     ------------------------------------------------------------------------ */
  const state = {
    problem: 'sudoku',
    caseId: 'easy',
    mode: 'prolog', // 'prolog' | 'elixir' | 'split'
    solved: false,
    solIndex: 0,
    selectedCell: null, // [r, c]
    customGrid: Array.from({ length: 9 }, () => Array(9).fill(0)),
    customResult: null,
  };

  /* ------------------------------------------------------------------------
     DOM Elements
     ------------------------------------------------------------------------ */
  const els = {
    navItems: document.querySelectorAll('.nav-item'),
    problemCards: document.querySelectorAll('.problem-card'),
    sudokuActions: document.getElementById('sudokuActions'),
    solveBtn: document.getElementById('solveBtn'),
    resetBtn: document.getElementById('resetBtn'),
    sudokuView: document.getElementById('sudokuView'),
    emptyView: document.getElementById('emptyView'),
    emptyIconWrap: document.getElementById('emptyIconWrap'),
    emptyIconSvg: document.getElementById('emptyIconSvg'),
    emptyTitle: document.getElementById('emptyTitle'),
    caseTitle: document.getElementById('caseTitle'),
    caseTag: document.getElementById('caseTag'),
    segmentBtns: document.querySelectorAll('.segment-btn'),
    segmentThumb: document.getElementById('segmentThumb'),
    singleBoardFrame: document.getElementById('singleBoardFrame'),
    splitBoardFrame: document.getElementById('splitBoardFrame'),
    mainGrid: document.getElementById('mainGrid'),
    prologSplitGrid: document.getElementById('prologSplitGrid'),
    elixirSplitGrid: document.getElementById('elixirSplitGrid'),
    solutionSwitcher: document.getElementById('solutionSwitcher'),
    solBtns: document.querySelectorAll('.mini-pill'),
    clearCustomBtn: document.getElementById('clearCustomBtn'),
    boardHint: document.getElementById('boardHint'),
    statProlog: document.getElementById('statProlog'),
    statElixir: document.getElementById('statElixir'),
    statDelta: document.getElementById('statDelta'),
    statDeltaLabel: document.getElementById('statDeltaLabel'),
    prologStatus: document.getElementById('prologStatus'),
    elixirStatus: document.getElementById('elixirStatus'),
    prologOutput: document.getElementById('prologOutput'),
    elixirOutput: document.getElementById('elixirOutput'),
    prologBar: document.getElementById('prologBar'),
    elixirBar: document.getElementById('elixirBar'),
    panelTitle: document.getElementById('panelTitle'),
    panelCount: document.getElementById('panelCount'),
    caseGroups: document.getElementById('caseGroups'),
    panelEmpty: document.getElementById('panelEmpty'),
  };

  /* ------------------------------------------------------------------------
     Helpers
     ------------------------------------------------------------------------ */
  const getActiveCase = () => SUDOKU_CASES.find((c) => c.id === state.caseId);

  const cloneGrid = (grid) => grid.map((row) => row.slice());

  const formatMs = (ms) => {
    if (ms === null || ms === undefined) return '—';
    return ms >= 100 ? ms.toFixed(0) : ms.toFixed(1);
  };

  /* Live Client-Side Sudoku Solver (for Custom Playground Mode) */
  function validateCustomGrid(grid) {
    const conflicts = [];
    const checkUnit = (coords) => {
      const seen = new Map();
      for (const [r, c] of coords) {
        const val = grid[r][c];
        if (!val) continue;
        if (seen.has(val)) {
          conflicts.push(seen.get(val), [r, c]);
          return { dup: val };
        }
        seen.set(val, [r, c]);
      }
      return null;
    };

    for (let r = 0; r < 9; r++) {
      const hit = checkUnit(Array.from({ length: 9 }, (_, c) => [r, c]));
      if (hit) return { ok: false, conflicts, kind: 'row', idx: r + 1, val: hit.dup };
    }
    for (let c = 0; c < 9; c++) {
      const hit = checkUnit(Array.from({ length: 9 }, (_, r) => [r, c]));
      if (hit) return { ok: false, conflicts, kind: 'column', idx: c + 1, val: hit.dup };
    }
    for (let br = 0; br < 3; br++) {
      for (let bc = 0; bc < 3; bc++) {
        const coords = [];
        for (let r = br * 3; r < br * 3 + 3; r++) {
          for (let c = bc * 3; c < bc * 3 + 3; c++) coords.push([r, c]);
        }
        const hit = checkUnit(coords);
        if (hit) return { ok: false, conflicts, kind: 'box', idx: br * 3 + bc + 1, val: hit.dup };
      }
    }
    return { ok: true, conflicts: [] };
  }

  function solveCustomGrid(inputGrid, limit = 2) {
    const t0 = performance.now();
    const check = validateCustomGrid(inputGrid);
    if (!check.ok) {
      return {
        ok: false,
        conflicts: check.conflicts,
        elapsedMs: performance.now() - t0,
        prologOutput: `error(invalid_board(duplicate_clue(${check.kind},${check.idx},${check.val})))`,
        elixirOutput: `{:error, {:invalid_board, {:duplicate_clue, :${check.kind}, ${check.idx}, ${check.val}}}}`,
      };
    }

    const board = cloneGrid(inputGrid);
    const solutions = [];
    const deadline = performance.now() + 900;

    function getCandidates(r, c) {
      let mask = 0;
      for (let i = 0; i < 9; i++) {
        if (board[r][i]) mask |= 1 << board[r][i];
        if (board[i][c]) mask |= 1 << board[i][c];
      }
      const br = Math.floor(r / 3) * 3;
      const bc = Math.floor(c / 3) * 3;
      for (let dr = 0; dr < 3; dr++) {
        for (let dc = 0; dc < 3; dc++) {
          const v = board[br + dr][bc + dc];
          if (v) mask |= 1 << v;
        }
      }
      const res = [];
      for (let d = 1; d <= 9; d++) {
        if (!(mask & (1 << d))) res.push(d);
      }
      return res;
    }

    function backtrack() {
      if (solutions.length >= limit || performance.now() > deadline) return;
      let best = null;
      let bestCands = null;

      for (let r = 0; r < 9; r++) {
        for (let c = 0; c < 9; c++) {
          if (board[r][c] !== 0) continue;
          const cands = getCandidates(r, c);
          if (cands.length === 0) return;
          if (!bestCands || cands.length < bestCands.length) {
            best = [r, c];
            bestCands = cands;
            if (cands.length === 1) break;
          }
        }
        if (bestCands && bestCands.length === 1) break;
      }

      if (!best) {
        solutions.push(cloneGrid(board));
        return;
      }

      const [r, c] = best;
      for (const d of bestCands) {
        board[r][c] = d;
        backtrack();
        board[r][c] = 0;
        if (solutions.length >= limit) return;
      }
    }

    backtrack();
    const elapsedMs = Math.max(0.2, performance.now() - t0);

    if (solutions.length === 0) {
      return {
        ok: false,
        conflicts: [],
        elapsedMs,
        prologOutput: 'error(unsolvable)',
        elixirOutput: '{:error, :unsolvable}',
      };
    }

    const unique = solutions.length === 1;
    return {
      ok: true,
      unique,
      solutions,
      elapsedMs,
      prologOutput: unique ? 'ok(Solution) · Unique' : 'ok([S1, S2 | _]) · Multiple',
      elixirOutput: unique ? '{:ok, solution} · Unique' : '{:ok, [s1, s2 | _]} · Multiple',
    };
  }

  /* ------------------------------------------------------------------------
     Render: Right Panel Test Cases
     ------------------------------------------------------------------------ */
  function renderCaseList() {
    const groups = ['Solvable', 'Edge Cases', 'Playground'];
    els.caseGroups.innerHTML = '';

    groups.forEach((groupName) => {
      const items = SUDOKU_CASES.filter((c) => c.group === groupName);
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
        row.className = `case-row${item.id === state.caseId ? ' is-active' : ''}`;
        row.dataset.caseId = item.id;

        row.innerHTML = `
          <span class="case-metric">${item.metric}</span>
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
     Render: Sudoku Grid(s)
     ------------------------------------------------------------------------ */
  function buildGridCells(container, { inputGrid, solvedGrid, lang, conflicts = [], diffSet = null, animate = false, editable = false, malformed = false }) {
    container.innerHTML = '';

    if (inputGrid === null) {
      container.classList.add('is-hidden');
      let placeholder = container.parentElement.querySelector('.missing-board-state');
      if (!placeholder) {
        placeholder = document.createElement('div');
        placeholder.className = 'missing-board-state';
        placeholder.innerHTML = `
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z" />
            <path d="M14 2v6h6" />
            <path d="m9.5 12.5 5 5" />
            <path d="m14.5 12.5-5 5" />
          </svg>
          <span>nonexistent.txt</span>
        `;
        container.parentElement.appendChild(placeholder);
      }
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
      const rowMissing = malformed && r >= inputGrid.length;
      for (let c = 0; c < 9; c++) {
        const cell = document.createElement('div');
        cell.className = 'cell';
        cell.dataset.r = r;
        cell.dataset.c = c;

        if (c === 2 || c === 5) cell.classList.add('box-right');
        if (r === 2 || r === 5) cell.classList.add('box-bottom');

        if (rowMissing) {
          cell.classList.add('is-missing-row');
          container.appendChild(cell);
          continue;
        }

        const clueVal = inputGrid[r][c];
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

        if (!container.classList.contains('is-compact') && selR !== -1) {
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
        if (finalVal) {
          span.textContent = finalVal;
        } else if (conflictSet.has(key)) {
          span.textContent = '×';
        }
        cell.appendChild(span);

        if (animate && isSolvedCell) {
          cell.classList.add('pop-in');
          cell.style.setProperty('--delay', `${(r + c) * 24}ms`);
        }

        if (editable) {
          cell.classList.add('is-editable');
          cell.tabIndex = 0;
          cell.addEventListener('click', () => {
            state.selectedCell = [r, c];
            renderSudokuWorkspace(false);
          });
        } else if (!container.classList.contains('is-compact')) {
          cell.addEventListener('click', () => {
            state.selectedCell = selR === r && selC === c ? null : [r, c];
            renderSudokuWorkspace(false);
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

  /* ------------------------------------------------------------------------
     Render: Sudoku Workspace (Board + Statistics)
     ------------------------------------------------------------------------ */
  function renderSudokuWorkspace(animate = false) {
    const activeCase = getActiveCase();
    const isCustom = activeCase.kind === 'custom';
    const inputGrid = isCustom ? state.customGrid : activeCase.input;

    els.caseTitle.textContent = activeCase.name;
    if (isCustom) {
      const clues = state.customGrid.flat().filter(Boolean).length;
      els.caseTag.textContent = `${clues} clues`;
    } else {
      els.caseTag.textContent = activeCase.tag;
    }

    // Update Solve CTA button text
    els.solveBtn.querySelector('.btn-label').textContent = state.solved ? 'Solved' : 'Solve';

    // Determine solved grids
    let prologSol = null;
    let elixirSol = null;
    let conflicts = activeCase.conflicts || [];

    if (isCustom && !state.solved) {
      const liveCheck = validateCustomGrid(state.customGrid);
      conflicts = liveCheck.conflicts || [];
    }

    if (state.solved) {
      if (isCustom && state.customResult) {
        if (state.customResult.ok) {
          const idx = Math.min(state.solIndex, state.customResult.solutions.length - 1);
          prologSol = state.customResult.solutions[idx];
          elixirSol = state.customResult.solutions[idx];
        } else {
          conflicts = state.customResult.conflicts || [];
        }
      } else if (activeCase.kind === 'unique' || activeCase.kind === 'multiple') {
        const pSols = activeCase.prolog.solutions;
        const eSols = activeCase.elixir.solutions;
        prologSol = pSols[Math.min(state.solIndex, pSols.length - 1)];
        elixirSol = eSols[Math.min(state.solIndex, eSols.length - 1)];
      }
    }

    // Segment thumb position
    const modeIndex = { prolog: 0, elixir: 1, split: 2 }[state.mode];
    els.segmentThumb.style.transform = `translateX(${modeIndex * 100}%)`;
    els.segmentBtns.forEach((btn) => {
      const active = btn.dataset.mode === state.mode;
      btn.classList.toggle('is-active', active);
      btn.setAttribute('aria-selected', String(active));
    });

    // Render Single vs Split
    const showSplit = state.mode === 'split' && activeCase.kind !== 'missing';
    els.singleBoardFrame.classList.toggle('is-hidden', showSplit);
    els.splitBoardFrame.classList.toggle('is-hidden', !showSplit);

    const diffSet =
      state.solved && prologSol && elixirSol ? computeDiffSet(prologSol, elixirSol) : null;
    let activeSingleDiff = null;

    if (showSplit) {
      buildGridCells(els.prologSplitGrid, {
        inputGrid,
        solvedGrid: prologSol,
        lang: 'prolog',
        conflicts: state.solved ? conflicts : [],
        diffSet,
        animate,
        malformed: activeCase.kind === 'malformed',
      });
      buildGridCells(els.elixirSplitGrid, {
        inputGrid,
        solvedGrid: elixirSol,
        lang: 'elixir',
        conflicts: state.solved ? conflicts : [],
        diffSet,
        animate,
        malformed: activeCase.kind === 'malformed',
      });
    } else {
      const lang = state.mode === 'elixir' ? 'elixir' : 'prolog';
      const activeSol = lang === 'elixir' ? elixirSol : prologSol;
      const altSol =
        activeCase.kind === 'multiple' && state.solved
          ? activeCase[lang].solutions[state.solIndex === 0 ? 1 : 0]
          : null;
      activeSingleDiff = altSol ? computeDiffSet(activeSol, altSol) : null;

      buildGridCells(els.mainGrid, {
        inputGrid,
        solvedGrid: activeSol,
        lang,
        conflicts: state.solved || activeCase.kind === 'error' || isCustom ? conflicts : [],
        diffSet: activeSingleDiff,
        animate,
        editable: isCustom && !state.solved,
        malformed: activeCase.kind === 'malformed',
      });
    }

    // Contextual footer controls
    const hasMultiple =
      state.solved &&
      (activeCase.kind === 'multiple' ||
        (isCustom && state.customResult && state.customResult.ok && state.customResult.solutions.length > 1));

    els.solutionSwitcher.classList.toggle('is-hidden', !hasMultiple);
    els.solBtns.forEach((btn) => {
      btn.classList.toggle('is-active', Number(btn.dataset.sol) === state.solIndex);
    });

    els.clearCustomBtn.classList.toggle('is-hidden', !isCustom);

    if (isCustom && !state.solved) {
      els.boardHint.textContent = 'Type 1–9 · Backspace clears';
    } else if (showSplit && diffSet && diffSet.size > 0) {
      els.boardHint.textContent = `${diffSet.size} cells differ`;
    } else if (!showSplit && activeSingleDiff && activeSingleDiff.size > 0) {
      els.boardHint.textContent = `${activeSingleDiff.size} cells differ`;
    } else {
      els.boardHint.textContent = '';
    }

    // Render Statistics & Comparison Cards
    renderStatistics(activeCase, animate);
  }

  function animateMetric(el, target, unit, decimals = 1) {
    const start = performance.now();
    const duration = 420;
    function frame(now) {
      const t = Math.min(1, (now - start) / duration);
      const eased = 1 - Math.pow(1 - t, 3);
      const val = (target * eased).toFixed(decimals);
      el.innerHTML = `${val}<span class="stat-unit">${unit}</span>`;
      if (t < 1) requestAnimationFrame(frame);
    }
    requestAnimationFrame(frame);
  }

  function renderStatistics(activeCase, animate = false) {
    const isCustom = activeCase.kind === 'custom';

    if (isCustom) {
      if (!state.solved || !state.customResult) {
        els.statProlog.innerHTML = '—';
        els.statElixir.innerHTML = '—';
        els.statDelta.innerHTML = 'Live';
        els.statDeltaLabel.textContent = 'Mode';
        setCardMeta('prolog', 'Ready', '', 'Waiting for solve', 0, 'purple');
        setCardMeta('elixir', 'Ready', '', 'Waiting for solve', 0, 'teal');
        return;
      }

      const res = state.customResult;
      const ms = formatMs(res.elapsedMs);
      els.statProlog.innerHTML = `${ms}<span class="stat-unit">ms</span>`;
      els.statElixir.innerHTML = `${ms}<span class="stat-unit">ms</span>`;
      els.statDelta.innerHTML = res.ok ? (res.unique ? '1' : '2+') : 'Err';
      els.statDeltaLabel.textContent = res.ok ? 'Solutions' : 'Status';

      const statusText = res.ok ? (res.unique ? 'PASS' : 'Multiple') : 'Caught';
      const badgeType = res.ok ? 'ok' : 'error';
      setCardMeta('prolog', statusText, badgeType, res.prologOutput, res.ok ? 65 : 100, res.ok ? 'purple' : 'coral');
      setCardMeta('elixir', statusText, badgeType, res.elixirOutput, res.ok ? 65 : 100, res.ok ? 'teal' : 'coral');
      return;
    }

    const p = activeCase.prolog;
    const e = activeCase.elixir;

    if (p.ok && e.ok) {
      const ratio = p.timeMs / e.timeMs;
      if (animate && state.solved) {
        animateMetric(els.statProlog, p.timeMs, 'ms', p.timeMs >= 100 ? 0 : 1);
        animateMetric(els.statElixir, e.timeMs, 'ms', 1);
        animateMetric(els.statDelta, ratio, '×', 1);
      } else {
        els.statProlog.innerHTML = `${formatMs(p.timeMs)}<span class="stat-unit">ms</span>`;
        els.statElixir.innerHTML = `${formatMs(e.timeMs)}<span class="stat-unit">ms</span>`;
        els.statDelta.innerHTML = `${ratio.toFixed(1)}<span class="stat-unit">×</span>`;
      }
      els.statDeltaLabel.textContent = 'Elixir faster';

      const maxTime = Math.max(p.timeMs, e.timeMs);
      const pPct = state.solved ? Math.max(10, (p.timeMs / maxTime) * 100) : 0;
      const ePct = state.solved ? Math.max(6, (e.timeMs / maxTime) * 100) : 0;

      setCardMeta('prolog', state.solved ? p.status : 'Ready', state.solved ? 'ok' : '', p.output, pPct, 'purple');
      setCardMeta('elixir', state.solved ? e.status : 'Ready', state.solved ? 'ok' : '', e.output, ePct, 'teal');
    } else {
      els.statProlog.innerHTML = '—';
      els.statElixir.innerHTML = '—';
      els.statDelta.innerHTML = 'Safe';
      els.statDeltaLabel.textContent = 'Handled';

      const barPct = state.solved ? 100 : 0;
      setCardMeta('prolog', state.solved ? p.status : 'Error', 'error', p.output, barPct, 'coral');
      setCardMeta('elixir', state.solved ? e.status : 'Error', 'error', e.output, barPct, 'coral');
    }
  }

  function setCardMeta(lang, statusText, badgeType, outputText, barPct, barColor) {
    const statusEl = lang === 'prolog' ? els.prologStatus : els.elixirStatus;
    const outputEl = lang === 'prolog' ? els.prologOutput : els.elixirOutput;
    const barEl = lang === 'prolog' ? els.prologBar : els.elixirBar;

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
    barEl.style.width = `${barPct}%`;
  }

  /* ------------------------------------------------------------------------
     Actions & View Switching
     ------------------------------------------------------------------------ */
  function selectProblem(problem) {
    state.problem = problem;

    els.navItems.forEach((btn) => {
      btn.classList.toggle('is-active', btn.dataset.problem === problem);
    });
    els.problemCards.forEach((card) => {
      card.classList.toggle('is-active', card.dataset.problem === problem);
    });

    const isSudoku = problem === 'sudoku';
    els.sudokuActions.classList.toggle('is-muted', !isSudoku);
    els.sudokuView.classList.toggle('is-hidden', !isSudoku);
    els.emptyView.classList.toggle('is-hidden', isSudoku);
    els.caseGroups.classList.toggle('is-hidden', !isSudoku);
    els.panelEmpty.classList.toggle('is-hidden', isSudoku);
    els.panelCount.textContent = isSudoku ? '7' : '0';

    if (!isSudoku) {
      const isGrammar = problem === 'grammar';
      els.emptyTitle.textContent = isGrammar ? 'Grammar' : 'Mystery';
      els.emptyIconWrap.className = `empty-icon-wrap ${isGrammar ? 'theme-teal' : 'theme-coral'}`;
      els.emptyIconSvg.innerHTML = isGrammar
        ? '<path d="M4 7h16" /><path d="M4 12h10" /><path d="M4 17h13" />'
        : '<circle cx="11" cy="11" r="7" /><path d="m20 20-3.5-3.5" />';
    }
  }

  function selectCase(caseId) {
    state.caseId = caseId;
    state.solved = false;
    state.solIndex = 0;
    state.selectedCell = caseId === 'custom' ? [0, 0] : null;
    state.customResult = null;
    renderCaseList();
    renderSudokuWorkspace(false);
  }

  function triggerSolve() {
    if (state.problem !== 'sudoku') return;
    const activeCase = getActiveCase();

    if (activeCase.kind === 'custom') {
      state.customResult = solveCustomGrid(state.customGrid, 2);
      state.solved = true;
      state.solIndex = 0;
      renderSudokuWorkspace(true);
      if (!state.customResult.ok) shakeBoard();
      return;
    }

    state.solved = true;
    renderSudokuWorkspace(true);

    if (activeCase.kind === 'error' || activeCase.kind === 'malformed' || activeCase.kind === 'missing') {
      shakeBoard();
    }
  }

  function resetBoard() {
    if (state.problem !== 'sudoku') return;
    state.solved = false;
    state.solIndex = 0;
    state.customResult = null;
    renderSudokuWorkspace(false);
  }

  function shakeBoard() {
    const frame = state.mode === 'split' ? els.splitBoardFrame : els.singleBoardFrame;
    frame.classList.remove('is-shake');
    void frame.offsetWidth;
    frame.classList.add('is-shake');
  }

  /* ------------------------------------------------------------------------
     Event Listeners
     ------------------------------------------------------------------------ */
  els.navItems.forEach((btn) => {
    btn.addEventListener('click', () => selectProblem(btn.dataset.problem));
  });

  els.problemCards.forEach((card) => {
    card.addEventListener('click', () => selectProblem(card.dataset.problem));
  });

  els.segmentBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      state.mode = btn.dataset.mode;
      renderSudokuWorkspace(false);
    });
  });

  els.solBtns.forEach((btn) => {
    btn.addEventListener('click', () => {
      state.solIndex = Number(btn.dataset.sol);
      renderSudokuWorkspace(true);
    });
  });

  els.solveBtn.addEventListener('click', triggerSolve);
  els.resetBtn.addEventListener('click', resetBoard);

  els.clearCustomBtn.addEventListener('click', () => {
    state.customGrid = Array.from({ length: 9 }, () => Array(9).fill(0));
    state.solved = false;
    state.customResult = null;
    state.selectedCell = [0, 0];
    renderSudokuWorkspace(false);
  });

  // Keyboard editing for Custom Sudoku & quick navigation
  document.addEventListener('keydown', (e) => {
    if (state.problem !== 'sudoku') return;
    const activeCase = getActiveCase();

    if (e.key === 'Enter') {
      triggerSolve();
      return;
    }

    if (!state.selectedCell) return;
    let [r, c] = state.selectedCell;

    if (e.key === 'ArrowUp') {
      e.preventDefault();
      state.selectedCell = [(r + 8) % 9, c];
      renderSudokuWorkspace(false);
      return;
    }
    if (e.key === 'ArrowDown') {
      e.preventDefault();
      state.selectedCell = [(r + 1) % 9, c];
      renderSudokuWorkspace(false);
      return;
    }
    if (e.key === 'ArrowLeft') {
      e.preventDefault();
      state.selectedCell = [r, (c + 8) % 9];
      renderSudokuWorkspace(false);
      return;
    }
    if (e.key === 'ArrowRight') {
      e.preventDefault();
      state.selectedCell = [r, (c + 1) % 9];
      renderSudokuWorkspace(false);
      return;
    }

    if (activeCase.kind === 'custom' && !state.solved) {
      if (/^[1-9]$/.test(e.key)) {
        state.customGrid[r][c] = Number(e.key);
        renderSudokuWorkspace(false);
      } else if (e.key === 'Backspace' || e.key === 'Delete' || e.key === '0') {
        state.customGrid[r][c] = 0;
        renderSudokuWorkspace(false);
      }
    }
  });

  /* ------------------------------------------------------------------------
     Initial Render (cascades Easy solve smoothly after entrance)
     ------------------------------------------------------------------------ */
  renderCaseList();
  renderSudokuWorkspace(false);
  setTimeout(() => {
    if (state.problem === 'sudoku' && state.caseId === 'easy' && !state.solved) {
      triggerSolve();
    }
  }, 380);
})();
