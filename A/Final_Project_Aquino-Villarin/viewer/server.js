'use strict';

/* ==========================================================================
   Prolog vs. Elixir — Zero-Dependency Live Local Server
   - Serves static assets from viewer/
   - Dynamically scans inputs/, prolog/, and elixir/ on every request
   - Executes real SWI-Prolog & Elixir solvers live and streams JSON results
   - Pushes real-time filesystem updates via Server-Sent Events (/api/events)
   ========================================================================== */

const http = require('node:http');
const fs = require('node:fs');
const path = require('node:path');
const { spawn } = require('node:child_process');

const VIEWER_DIR = __dirname;
const PROJECT_ROOT = path.resolve(VIEWER_DIR, '..');
const INPUTS_DIR = path.join(PROJECT_ROOT, 'inputs');
const PROLOG_DIR = path.join(PROJECT_ROOT, 'prolog');
const ELIXIR_DIR = path.join(PROJECT_ROOT, 'elixir');
const RUNNERS_DIR = path.join(VIEWER_DIR, 'runners');

const HOST = process.env.HOST || '127.0.0.1';
const RAW_PORT = parseInt(getCliArg('--port') || process.env.PORT || '3000', 10);
const PORT = Number.isInteger(RAW_PORT) && RAW_PORT > 0 && RAW_PORT <= 65535 ? RAW_PORT : 3000;
const SOLVER_TIMEOUT_MS = 15000;
const MAX_BODY_BYTES = 256 * 1024;

const MIME_TYPES = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'application/javascript; charset=utf-8',
  '.json': 'application/json; charset=utf-8',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
  '.ico': 'image/x-icon',
};

const CANONICAL_ORDER = ['sudoku', 'grammar', 'mystery'];
const ACCENT_CYCLE = ['purple', 'teal', 'coral'];

const ALGO_LABELS = {
  sudoku: { prolog: 'CLP(FD)', elixir: 'MRV + CP' },
  grammar: { prolog: 'DCG', elixir: 'CPS Parser' },
  mystery: { prolog: 'Generate & Test', elixir: 'Lazy Stream' },
};

function getCliArg(flag) {
  const idx = process.argv.indexOf(flag);
  return idx !== -1 && process.argv[idx + 1] ? process.argv[idx + 1] : null;
}

/* --------------------------------------------------------------------------
   Runtime Discovery (SWI-Prolog, Elixir, Erlang)
   -------------------------------------------------------------------------- */
function findExecutable(names, candidatePaths) {
  const pathEnv = process.env.PATH || process.env.Path || '';
  const sep = process.platform === 'win32' ? ';' : ':';
  for (const dir of pathEnv.split(sep).filter(Boolean)) {
    for (const name of names) {
      const full = path.join(dir, name);
      if (fs.existsSync(full)) return full;
    }
  }
  for (const full of candidatePaths) {
    if (full && fs.existsSync(full)) return full;
  }
  return null;
}

function discoverRuntimes() {
  const localApp = process.env.LOCALAPPDATA || '';
  const userProfile = process.env.USERPROFILE || process.env.HOME || '';

  const swiplPath = findExecutable(
    process.platform === 'win32' ? ['swipl.exe', 'swipl'] : ['swipl'],
    [
      localApp && path.join(localApp, 'Programs', 'swipl', 'bin', 'swipl.exe'),
      'C:\\Program Files\\swipl\\bin\\swipl.exe',
      'C:\\Program Files (x86)\\swipl\\bin\\swipl.exe',
      userProfile && path.join(userProfile, 'scoop', 'shims', 'swipl.exe'),
      'C:\\ProgramData\\chocolatey\\bin\\swipl.exe',
      '/usr/local/bin/swipl',
      '/opt/homebrew/bin/swipl',
      '/usr/bin/swipl',
    ]
  );

  const elixirPath = findExecutable(
    process.platform === 'win32' ? ['elixir.bat', 'elixir.exe', 'elixir'] : ['elixir'],
    [
      localApp && path.join(localApp, 'Programs', 'elixir', 'bin', 'elixir.bat'),
      localApp && path.join(localApp, 'Programs', 'Elixir', 'bin', 'elixir.bat'),
      'C:\\Program Files\\Elixir\\bin\\elixir.bat',
      'C:\\Program Files (x86)\\Elixir\\bin\\elixir.bat',
      userProfile && path.join(userProfile, 'scoop', 'shims', 'elixir.bat'),
      'C:\\ProgramData\\chocolatey\\bin\\elixir.bat',
      '/usr/local/bin/elixir',
      '/opt/homebrew/bin/elixir',
      '/usr/bin/elixir',
    ]
  );

  const erlPath = findExecutable(
    process.platform === 'win32' ? ['erl.exe', 'erl'] : ['erl'],
    [
      localApp && path.join(localApp, 'Programs', 'erlang', 'bin', 'erl.exe'),
      localApp && path.join(localApp, 'Programs', 'Erlang', 'bin', 'erl.exe'),
      'C:\\Program Files\\Erlang OTP\\bin\\erl.exe',
      'C:\\Program Files (x86)\\Erlang OTP\\bin\\erl.exe',
    ]
  );

  const extraDirs = [swiplPath, elixirPath, erlPath]
    .filter(Boolean)
    .map((p) => path.dirname(p));

  const sep = process.platform === 'win32' ? ';' : ':';
  const basePath = process.env.PATH || process.env.Path || '';
  const mergedPath = [...new Set([...extraDirs, ...basePath.split(sep).filter(Boolean)])].join(sep);

  return { swiplPath, elixirPath, erlPath, mergedPath };
}

let RUNTIMES = discoverRuntimes();
let RUNTIME_META = {
  prolog: { available: Boolean(RUNTIMES.swiplPath), version: null, shortVersion: 'SWI' },
  elixir: { available: Boolean(RUNTIMES.elixirPath), version: null, shortVersion: 'Elixir' },
};

function spawnCaptured(cmd, args, { env = {}, stdin = null, cwd = PROJECT_ROOT, timeoutMs = SOLVER_TIMEOUT_MS, shell = false, windowsVerbatimArguments = false } = {}) {
  return new Promise((resolve) => {
    const childEnv = { ...process.env, ...env };
    // Ensure both PATH and Path stay in sync on Windows
    childEnv.PATH = RUNTIMES.mergedPath;
    if (process.platform === 'win32') {
      childEnv.Path = RUNTIMES.mergedPath;
    }

    const t0 = process.hrtime.bigint();
    let stdout = '';
    let stderr = '';
    let timedOut = false;
    let settled = false;

    const child = spawn(cmd, args, {
      cwd,
      env: childEnv,
      shell,
      windowsHide: true,
      windowsVerbatimArguments,
    });

    const timer = setTimeout(() => {
      timedOut = true;
      try {
        if (process.platform === 'win32' && child.pid) {
          spawn('taskkill', ['/pid', String(child.pid), '/T', '/F'], { windowsHide: true, stdio: 'ignore' });
        }
        child.kill('SIGKILL');
      } catch (_) {}
    }, timeoutMs);

    child.stdout.on('data', (chunk) => {
      stdout += chunk.toString('utf8');
    });

    child.stderr.on('data', (chunk) => {
      stderr += chunk.toString('utf8');
    });

    child.on('error', (err) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      const elapsedMs = Number(process.hrtime.bigint() - t0) / 1e6;
      resolve({ code: -1, stdout, stderr: err.message, elapsedMs, timedOut });
    });

    child.on('close', (code) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      const elapsedMs = Number(process.hrtime.bigint() - t0) / 1e6;
      resolve({ code, stdout, stderr, elapsedMs, timedOut });
    });

    if (stdin !== null && stdin !== undefined) {
      child.stdin.write(stdin);
      child.stdin.end();
    } else {
      child.stdin.end();
    }
  });
}

function quoteWinCmdArg(arg) {
  return `"${String(arg).replace(/"/g, '""')}"`;
}

function runElixir(args, opts = {}) {
  if (!RUNTIMES.elixirPath) {
    return Promise.resolve({ code: -1, stdout: '', stderr: 'Elixir runtime not found', elapsedMs: 0, timedOut: false });
  }
  if (process.platform === 'win32' && RUNTIMES.elixirPath.toLowerCase().endsWith('.bat')) {
    // Wrap entire command in outer quotes for cmd.exe /s so paths with spaces in BOTH elixir.bat and args work reliably
    const cmdLine = `"${quoteWinCmdArg(RUNTIMES.elixirPath)}${args.length ? ` ${args.map(quoteWinCmdArg).join(' ')}` : ''}"`;
    return spawnCaptured('cmd.exe', ['/d', '/s', '/c', cmdLine], { ...opts, windowsVerbatimArguments: true });
  }
  return spawnCaptured(RUNTIMES.elixirPath, args, opts);
}

function runSwipl(args, opts = {}) {
  if (!RUNTIMES.swiplPath) {
    return Promise.resolve({ code: -1, stdout: '', stderr: 'SWI-Prolog runtime not found', elapsedMs: 0, timedOut: false });
  }
  return spawnCaptured(RUNTIMES.swiplPath, args, opts);
}

async function detectRuntimeVersions() {
  RUNTIMES = discoverRuntimes();
  const [prologRes, elixirRes] = await Promise.all([
    RUNTIMES.swiplPath ? runSwipl(['--version'], { timeoutMs: 5000 }) : Promise.resolve(null),
    RUNTIMES.elixirPath ? runElixir(['--version'], { timeoutMs: 8000 }) : Promise.resolve(null),
  ]);

  let prologVer = null;
  let prologShort = 'Unavailable';
  if (prologRes && prologRes.code === 0) {
    const out = `${prologRes.stdout}\n${prologRes.stderr}`;
    const m = out.match(/version\s+([\d.]+)/i);
    prologVer = m ? m[1] : out.trim();
    prologShort = m ? `SWI ${m[1]}` : 'SWI';
  }

  let elixirVer = null;
  let elixirShort = 'Unavailable';
  if (elixirRes && elixirRes.code === 0) {
    const out = `${elixirRes.stdout}\n${elixirRes.stderr}`;
    const m = out.match(/Elixir\s+([\d.]+)/i);
    elixirVer = m ? m[1] : out.trim();
    elixirShort = m ? m[1] : 'Elixir';
  }

  RUNTIME_META = {
    prolog: {
      available: Boolean(prologRes && prologRes.code === 0),
      version: prologVer,
      shortVersion: prologShort,
    },
    elixir: {
      available: Boolean(elixirRes && elixirRes.code === 0),
      version: elixirVer,
      shortVersion: elixirShort,
    },
  };

  return RUNTIME_META;
}

/* --------------------------------------------------------------------------
   Dynamic Input & File Inspection Helpers
   -------------------------------------------------------------------------- */
function safeSubdirName(name) {
  return typeof name === 'string' && /^[a-zA-Z0-9_-]+$/.test(name);
}

function safeTxtFileName(name) {
  if (typeof name !== 'string' || !name.trim()) return false;
  if (name.includes('/') || name.includes('\\') || name.includes('..')) return false;
  return /^[a-zA-Z0-9._-]+\.txt$/i.test(name);
}

function formatDisplayName(stem) {
  return stem
    .replace(/[_-]+/g, ' ')
    .replace(/\b\w/g, (ch) => ch.toUpperCase());
}

function inspectSolverFile(baseDir, problemId, ext) {
  const dir = path.join(baseDir, problemId);
  if (!fs.existsSync(dir) || !fs.statSync(dir).isDirectory()) {
    return { exists: false, implemented: false, file: null, relPath: null, size: 0 };
  }

  const preferred = path.join(dir, `${problemId}${ext}`);
  let target = null;
  if (fs.existsSync(preferred) && fs.statSync(preferred).isFile()) {
    target = preferred;
  } else {
    const files = fs.readdirSync(dir).filter((f) => f.toLowerCase().endsWith(ext)).sort();
    if (files.length) target = path.join(dir, files[0]);
  }

  if (!target) {
    return { exists: false, implemented: false, file: null, relPath: null, size: 0 };
  }

  const content = fs.readFileSync(target, 'utf8');
  const size = Buffer.byteLength(content, 'utf8');
  const implemented = content.trim().length > 0;
  return {
    exists: true,
    implemented,
    file: path.basename(target),
    relPath: path.relative(PROJECT_ROOT, target).replace(/\\/g, '/'),
    size,
  };
}

function stripBom(text) {
  return typeof text === 'string' && text.charCodeAt(0) === 0xfeff ? text.slice(1) : text;
}

function parseSudokuFileContent(content) {
  const rawLines = stripBom(content).split(/\r?\n/);
  const comments = [];
  const rows = [];

  for (const rawLine of rawLines) {
    const trimmed = rawLine.trim();
    if (!trimmed) continue;
    if (trimmed.startsWith('#')) {
      comments.push(trimmed.replace(/^#+\s*/, ''));
      continue;
    }
    const tokens = trimmed.split(/\s+/).map((tok) => {
      if (tok === '.') return 0;
      if (/^-?\d+$/.test(tok)) return parseInt(tok, 10);
      return tok;
    });
    rows.push(tokens);
  }

  return { comments, rows };
}

function findDuplicateConflicts(grid) {
  const checkUnit = (coords) => {
    const seen = new Map();
    for (const [r, c] of coords) {
      const val = grid[r]?.[c];
      if (!val) continue;
      if (seen.has(val)) {
        return { dup: val, cells: [seen.get(val), [r, c]] };
      }
      seen.set(val, [r, c]);
    }
    return null;
  };

  for (let r = 0; r < 9; r++) {
    const hit = checkUnit(Array.from({ length: 9 }, (_, c) => [r, c]));
    if (hit) return { unit: 'row', index: r + 1, value: hit.dup, conflicts: hit.cells };
  }
  for (let c = 0; c < 9; c++) {
    const hit = checkUnit(Array.from({ length: 9 }, (_, r) => [r, c]));
    if (hit) return { unit: 'column', index: c + 1, value: hit.dup, conflicts: hit.cells };
  }
  for (let br = 0; br < 3; br++) {
    for (let bc = 0; bc < 3; bc++) {
      const coords = [];
      for (let r = br * 3; r < br * 3 + 3; r++) {
        for (let c = bc * 3; c < bc * 3 + 3; c++) coords.push([r, c]);
      }
      const hit = checkUnit(coords);
      if (hit) return { unit: 'box', index: br * 3 + bc + 1, value: hit.dup, conflicts: hit.cells };
    }
  }
  return null;
}

function findZeroCandidateCells(grid) {
  if (!Array.isArray(grid) || grid.length !== 9) return [];
  const dead = [];
  for (let r = 0; r < 9; r++) {
    if (!Array.isArray(grid[r]) || grid[r].length !== 9) return [];
    for (let c = 0; c < 9; c++) {
      if (grid[r][c] !== 0) continue;
      let mask = 0;
      for (let i = 0; i < 9; i++) {
        if (grid[r][i]) mask |= 1 << grid[r][i];
        if (grid[i][c]) mask |= 1 << grid[i][c];
      }
      const br = Math.floor(r / 3) * 3;
      const bc = Math.floor(c / 3) * 3;
      for (let dr = 0; dr < 3; dr++) {
        for (let dc = 0; dc < 3; dc++) {
          const v = grid[br + dr][bc + dc];
          if (v) mask |= 1 << v;
        }
      }
      let hasAny = false;
      for (let d = 1; d <= 9; d++) {
        if (!(mask & (1 << d))) {
          hasAny = true;
          break;
        }
      }
      if (!hasAny) dead.push([r, c]);
    }
  }
  return dead;
}

function inspectSudokuCase(fileName, fullPath) {
  const content = fs.readFileSync(fullPath, 'utf8');
  const { comments, rows } = parseSudokuFileContent(content);
  const stem = path.basename(fileName, path.extname(fileName));
  const id = `file:${fileName}`;
  const name = formatDisplayName(stem);
  const description = comments[0] || '';

  if (rows.length !== 9) {
    return {
      id,
      file: fileName,
      name,
      description,
      group: 'Edge Cases',
      kind: 'malformed',
      accent: 'coral',
      tag: `${rows.length} / 9 rows`,
      metric: 'Malformed',
      input: rows,
      conflicts: [],
      clues: 0,
    };
  }

  for (let r = 0; r < 9; r++) {
    if (rows[r].length !== 9) {
      return {
        id,
        file: fileName,
        name,
        description,
        group: 'Edge Cases',
        kind: 'malformed',
        accent: 'coral',
        tag: `Row ${r + 1} · ${rows[r].length} cols`,
        metric: 'Malformed',
        input: rows,
        conflicts: [],
        clues: 0,
      };
    }
    for (let c = 0; c < 9; c++) {
      const v = rows[r][c];
      if (!Number.isInteger(v) || v < 0 || v > 9) {
        return {
          id,
          file: fileName,
          name,
          description,
          group: 'Edge Cases',
          kind: 'error',
          accent: 'coral',
          tag: `Bad cell (${r + 1},${c + 1})`,
          metric: 'Invalid',
          input: rows,
          conflicts: [[r, c]],
          clues: 0,
        };
      }
    }
  }

  const clues = rows.flat().filter((v) => v >= 1 && v <= 9).length;
  const dup = findDuplicateConflicts(rows);
  if (dup) {
    const unitCap = dup.unit[0].toUpperCase() + dup.unit.slice(1);
    return {
      id,
      file: fileName,
      name,
      description,
      group: 'Edge Cases',
      kind: 'error',
      accent: 'coral',
      tag: `${unitCap} ${dup.index} · ${dup.value}`,
      metric: 'Invalid',
      input: rows,
      conflicts: dup.conflicts,
      clues,
    };
  }

  const deadCells = findZeroCandidateCells(rows);
  if (deadCells.length > 0) {
    return {
      id,
      file: fileName,
      name,
      description,
      group: 'Edge Cases',
      kind: 'error',
      accent: 'coral',
      tag: 'No valid digit',
      metric: 'Unsolvable',
      input: rows,
      conflicts: deadCells,
      clues,
    };
  }

  return {
    id,
    file: fileName,
    name,
    description,
    group: 'Puzzles',
    kind: 'puzzle',
    accent: 'purple',
    tag: `${clues} clues`,
    metric: `${clues} clues`,
    input: rows,
    conflicts: [],
    clues,
  };
}

function scanSudokuCases(inputDir) {
  const files = fs.existsSync(inputDir)
    ? fs.readdirSync(inputDir).filter((f) => f.toLowerCase().endsWith('.txt')).sort((a, b) => a.localeCompare(b))
    : [];

  const cases = files.map((fileName) => inspectSudokuCase(fileName, path.join(inputDir, fileName)));

  // Sort Puzzles before Edge Cases while preserving natural alphabetical order within each group
  const groupRank = { Puzzles: 0, 'Edge Cases': 1 };
  cases.sort((a, b) => {
    const gr = (groupRank[a.group] ?? 9) - (groupRank[b.group] ?? 9);
    if (gr !== 0) return gr;
    return a.file.localeCompare(b.file);
  });

  // Include dynamic missing-file error probe (Test 7 in both sudoku.pl & sudoku.exs)
  if (!files.includes('nonexistent.txt')) {
    cases.push({
      id: 'file:nonexistent.txt',
      file: 'nonexistent.txt',
      name: 'Missing File',
      description: 'Tests file_not_found error handling in both solvers',
      group: 'Edge Cases',
      kind: 'missing',
      accent: 'coral',
      tag: 'No file',
      metric: 'Missing',
      input: null,
      conflicts: [],
      clues: 0,
      virtual: true,
    });
  }

  // Interactive Custom Playground (runs real Prolog & Elixir!)
  cases.push({
    id: 'custom',
    file: 'Click cells · 1–9',
    name: 'Custom',
    description: 'Build any 9×9 board and solve it live in Prolog and Elixir',
    group: 'Playground',
    kind: 'custom',
    accent: 'dark',
    tag: 'Editable',
    metric: 'Live',
    input: Array.from({ length: 9 }, () => Array(9).fill(0)),
    conflicts: [],
    clues: 0,
    virtual: true,
  });

  return { cases, fileCount: files.length, populatedFileCount: files.filter((f) => fs.statSync(path.join(inputDir, f)).size > 0).length };
}

function scanGrammarCases(inputDir) {
  const files = fs.existsSync(inputDir)
    ? fs.readdirSync(inputDir).filter((f) => f.toLowerCase().endsWith('.txt')).sort((a, b) => a.localeCompare(b))
    : [];

  let populatedFileCount = 0;
  const cases = files.map((fileName) => {
    const fullPath = path.join(inputDir, fileName);
    const content = stripBom(fs.readFileSync(fullPath, 'utf8'));
    const lines = content
      .split(/\r?\n/)
      .map((l) => l.trim())
      .filter((l) => l.length > 0);
    if (lines.length > 0) populatedFileCount++;
    const stem = path.basename(fileName, path.extname(fileName));
    return {
      id: `file:${fileName}`,
      file: fileName,
      name: formatDisplayName(stem),
      group: 'Input Files',
      kind: lines.length > 0 ? 'sentences' : 'empty',
      accent: lines.length > 0 ? 'teal' : 'coral',
      tag: lines.length > 0 ? `${lines.length} sentences` : 'Empty',
      metric: `${lines.length} lines`,
      lines,
      size: Buffer.byteLength(content, 'utf8'),
    };
  });

  cases.push({
    id: 'custom',
    file: 'Type any sentence',
    name: 'Custom Sentence',
    group: 'Playground',
    kind: 'custom',
    accent: 'dark',
    tag: 'Live DCG',
    metric: 'Live',
    lines: [],
    virtual: true,
  });

  return { cases, fileCount: files.length, populatedFileCount };
}

function parseMysteryPreview(rawContent) {
  const clean = stripBom(rawContent);
  const suspects = [];
  const weapons = [];
  const rooms = [];
  const clues = [];
  let targetItem = null;

  for (const rawLine of clean.split(/\r?\n/)) {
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

function scanMysteryCases(inputDir) {
  const files = fs.existsSync(inputDir)
    ? fs.readdirSync(inputDir).filter((f) => f.toLowerCase().endsWith('.txt')).sort((a, b) => a.localeCompare(b))
    : [];

  let populatedFileCount = 0;
  const cases = files.map((fileName) => {
    const fullPath = path.join(inputDir, fileName);
    const content = stripBom(fs.readFileSync(fullPath, 'utf8'));
    const size = Buffer.byteLength(content, 'utf8');
    const isPopulated = content.trim().length > 0;
    if (isPopulated) populatedFileCount++;
    const stem = path.basename(fileName, path.extname(fileName));
    const parsed = parseMysteryPreview(content);
    const nSuspects = parsed.suspects.length;
    const nClues = parsed.clues.length;

    return {
      id: `file:${fileName}`,
      file: fileName,
      name: formatDisplayName(stem),
      group: 'Cases',
      kind: isPopulated ? 'case' : 'empty',
      accent: isPopulated ? 'coral' : 'dark',
      tag: isPopulated
        ? nSuspects > 0
          ? `${nSuspects} suspects · ${nClues} clues`
          : `${nClues} clues`
        : 'Empty (0 B)',
      metric: isPopulated ? `${nClues} clues` : 'Empty',
      content,
      parsed,
      size,
    };
  });

  cases.push({
    id: 'custom',
    file: 'Edit clues & solve live',
    name: 'Custom Case',
    group: 'Playground',
    kind: 'custom',
    accent: 'dark',
    tag: 'Live Solver',
    metric: 'Live',
    content: '',
    parsed: null,
    size: 0,
    virtual: true,
  });

  return { cases, fileCount: files.length, populatedFileCount };
}

function scanGenericCases(inputDir) {
  const files = fs.existsSync(inputDir)
    ? fs.readdirSync(inputDir).filter((f) => f.toLowerCase().endsWith('.txt')).sort((a, b) => a.localeCompare(b))
    : [];

  let populatedFileCount = 0;
  const cases = files.map((fileName) => {
    const fullPath = path.join(inputDir, fileName);
    const content = stripBom(fs.readFileSync(fullPath, 'utf8'));
    const lines = content.split(/\r?\n/).filter((l) => l.trim().length > 0);
    const size = Buffer.byteLength(content, 'utf8');
    const isPopulated = content.trim().length > 0;
    if (isPopulated) populatedFileCount++;
    const stem = path.basename(fileName, path.extname(fileName));

    return {
      id: `file:${fileName}`,
      file: fileName,
      name: formatDisplayName(stem),
      group: 'Input Files',
      kind: isPopulated ? 'text' : 'empty',
      accent: isPopulated ? 'coral' : 'dark',
      tag: isPopulated ? `${lines.length} lines` : 'Empty (0 B)',
      metric: isPopulated ? `${lines.length} L` : 'Empty',
      content,
      size,
    };
  });

  return { cases, fileCount: files.length, populatedFileCount };
}

function discoverProblemIds() {
  const set = new Set();
  for (const dir of [INPUTS_DIR, PROLOG_DIR, ELIXIR_DIR]) {
    if (!fs.existsSync(dir)) continue;
    for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
      if (entry.isDirectory() && safeSubdirName(entry.name)) {
        set.add(entry.name);
      }
    }
  }
  const all = Array.from(set);
  all.sort((a, b) => {
    const ia = CANONICAL_ORDER.indexOf(a);
    const ib = CANONICAL_ORDER.indexOf(b);
    if (ia !== -1 && ib !== -1) return ia - ib;
    if (ia !== -1) return -1;
    if (ib !== -1) return 1;
    return a.localeCompare(b);
  });
  return all;
}

function scanProject() {
  const problemIds = discoverProblemIds();

  const problems = problemIds.map((id, idx) => {
    const inputDir = path.join(INPUTS_DIR, id);
    const prologInfo = inspectSolverFile(PROLOG_DIR, id, '.pl');
    const elixirInfo = inspectSolverFile(ELIXIR_DIR, id, '.exs');

    let scanned;
    if (id === 'sudoku') {
      scanned = scanSudokuCases(inputDir);
    } else if (id === 'grammar') {
      scanned = scanGrammarCases(inputDir);
    } else if (id === 'mystery') {
      scanned = scanMysteryCases(inputDir);
    } else {
      scanned = scanGenericCases(inputDir);
    }

    const bothImpl = prologInfo.implemented && elixirInfo.implemented;
    const anyImpl = prologInfo.implemented || elixirInfo.implemented;
    const hasInputs = scanned.populatedFileCount > 0;

    let status = 'pending';
    let statusLabel = 'Pending';
    let progress = 0;

    if (bothImpl && hasInputs) {
      status = 'ready';
      statusLabel = 'Ready';
      progress = 100;
    } else if (bothImpl && !hasInputs) {
      status = 'partial';
      statusLabel = 'No inputs';
      progress = 66;
    } else if (anyImpl && hasInputs) {
      status = 'partial';
      statusLabel = prologInfo.implemented ? 'Prolog Ready' : 'Elixir Ready';
      progress = 50;
    } else if (anyImpl || hasInputs) {
      status = 'partial';
      statusLabel = anyImpl ? (prologInfo.implemented ? 'Prolog Only' : 'Elixir Only') : 'Inputs Only';
      progress = 25;
    }

    const realCaseCount =
      id === 'sudoku'
        ? scanned.cases.filter((c) => c.kind !== 'custom').length
        : id === 'grammar'
          ? scanned.cases.reduce((sum, c) => sum + (c.lines ? c.lines.length : 0), 0)
          : id === 'mystery'
            ? scanned.cases.filter((c) => c.kind !== 'custom').length
            : scanned.populatedFileCount;

    const cardMetaCount =
      id === 'sudoku'
        ? `${realCaseCount} ${realCaseCount === 1 ? 'case' : 'cases'}`
        : id === 'grammar'
          ? `${realCaseCount} ${realCaseCount === 1 ? 'sentence' : 'sentences'}`
          : id === 'mystery'
            ? `${realCaseCount} ${realCaseCount === 1 ? 'case' : 'cases'}`
            : scanned.fileCount > 0
              ? `${scanned.populatedFileCount}/${scanned.fileCount} files`
              : '0 files';

    const algos = ALGO_LABELS[id] || { prolog: 'Prolog', elixir: 'Elixir' };

    return {
      id,
      badge: String(idx + 1).padStart(2, '0'),
      name: formatDisplayName(id),
      accent: ACCENT_CYCLE[idx % ACCENT_CYCLE.length],
      inputDirRel: `inputs/${id}`,
      status,
      statusLabel,
      progress,
      cardMetaCount,
      fileCount: scanned.fileCount,
      populatedFileCount: scanned.populatedFileCount,
      realCaseCount,
      prolog: { ...prologInfo, algo: algos.prolog },
      elixir: { ...elixirInfo, algo: algos.elixir },
      cases: scanned.cases,
    };
  });

  return {
    generatedAt: new Date().toISOString(),
    runtimes: RUNTIME_META,
    problems,
  };
}

/* --------------------------------------------------------------------------
   Live Execution: Sudoku
   -------------------------------------------------------------------------- */
function parseJsonStdout(res, lang) {
  if (res.timedOut) {
    return {
      ok: false,
      timeMs: res.elapsedMs,
      verified: false,
      unique: false,
      hasMore: false,
      solutionCount: 0,
      solutions: [],
      status: 'Timeout',
      output: `${lang} timed out after ${SOLVER_TIMEOUT_MS / 1000}s`,
      rawTerm: 'timeout',
      errorKind: 'timeout',
      errorDetail: null,
    };
  }
  const text = res.stdout.trim();
  // Find the last JSON line in case runtime emitted notices
  const lines = text.split(/\r?\n/).map((l) => l.trim()).filter(Boolean);
  for (let i = lines.length - 1; i >= 0; i--) {
    if (lines[i].startsWith('{') && lines[i].endsWith('}')) {
      try {
        return JSON.parse(lines[i]);
      } catch (_) {}
    }
  }
  return {
    ok: false,
    timeMs: null,
    verified: false,
    unique: false,
    hasMore: false,
    solutionCount: 0,
    solutions: [],
    status: 'Error',
    output: (res.stderr || res.stdout || `${lang} exited with code ${res.code}`).trim().slice(0, 300),
    rawTerm: 'runtime_error',
    errorKind: 'runtime_error',
    errorDetail: null,
  };
}

async function handleSudokuSolve(body) {
  const prologRunner = path.join(RUNNERS_DIR, 'sudoku_runner.pl');
  const elixirRunner = path.join(RUNNERS_DIR, 'sudoku_runner.exs');

  const prologInfo = inspectSolverFile(PROLOG_DIR, 'sudoku', '.pl');
  const elixirInfo = inspectSolverFile(ELIXIR_DIR, 'sudoku', '.exs');

  let mode = 'file';
  let fileName = null;
  let inputGrid = null;
  let stdinPayload = null;

  if (Array.isArray(body.grid)) {
    mode = 'grid';
    if (
      body.grid.length !== 9 ||
      !body.grid.every((row) => Array.isArray(row) && row.length === 9 && row.every((n) => Number.isInteger(n) && n >= 0 && n <= 9))
    ) {
      throw Object.assign(new Error('Custom grid must be a 9x9 matrix of integers 0..9'), { statusCode: 400 });
    }
    inputGrid = body.grid;
    stdinPayload = JSON.stringify(body.grid);
  } else if (typeof body.file === 'string') {
    if (!safeTxtFileName(body.file)) {
      throw Object.assign(new Error('Invalid Sudoku file name'), { statusCode: 400 });
    }
    fileName = body.file;
    const fullPath = path.join(INPUTS_DIR, 'sudoku', fileName);
    if (fs.existsSync(fullPath)) {
      inputGrid = parseSudokuFileContent(fs.readFileSync(fullPath, 'utf8')).rows;
    } else {
      inputGrid = null;
    }
  } else {
    throw Object.assign(new Error('Request must include either "file" or "grid"'), { statusCode: 400 });
  }

  const sharedEnv = {
    VIEWER_MODE: mode,
    SUDOKU_NO_AUTO_RUN: '1',
  };
  if (fileName) sharedEnv.VIEWER_FILE = fileName;

  const [prologRes, elixirRes] = await Promise.all([
    prologInfo.implemented && RUNTIME_META.prolog.available
      ? runSwipl(['-q', '-s', prologRunner, '-g', 'viewer_run', '-t', 'halt'], {
          env: sharedEnv,
          stdin: stdinPayload,
        }).then((r) => parseJsonStdout(r, 'Prolog'))
      : Promise.resolve({
          ok: false,
          available: false,
          timeMs: null,
          solutions: [],
          status: prologInfo.implemented ? 'No Runtime' : 'Pending',
          output: prologInfo.implemented ? 'SWI-Prolog not found' : 'prolog/sudoku/sudoku.pl is empty',
        }),
    elixirInfo.implemented && RUNTIME_META.elixir.available
      ? runElixir([elixirRunner], {
          env: sharedEnv,
          stdin: stdinPayload,
        }).then((r) => parseJsonStdout(r, 'Elixir'))
      : Promise.resolve({
          ok: false,
          available: false,
          timeMs: null,
          solutions: [],
          status: elixirInfo.implemented ? 'No Runtime' : 'Pending',
          output: elixirInfo.implemented ? 'Elixir not found' : 'elixir/sudoku/sudoku.exs is empty',
        }),
  ]);

  // Dynamically compute conflict coordinates for UI highlighting
  let conflicts = [];
  if (Array.isArray(inputGrid) && inputGrid.length === 9) {
    const errKind = prologRes.errorKind || elixirRes.errorKind;
    if (errKind === 'duplicate_clue') {
      const dup = findDuplicateConflicts(inputGrid);
      if (dup) conflicts = dup.conflicts;
    } else if (errKind === 'unsolvable') {
      conflicts = findZeroCandidateCells(inputGrid);
    } else if (errKind === 'invalid_cell_value') {
      const detail = prologRes.errorDetail || elixirRes.errorDetail;
      if (detail && detail.row && detail.col) {
        conflicts = [[detail.row - 1, detail.col - 1]];
      }
    }
  }

  return {
    mode,
    file: fileName,
    input: inputGrid,
    conflicts,
    prolog: { available: prologInfo.implemented && RUNTIME_META.prolog.available, ...prologRes },
    elixir: { available: elixirInfo.implemented && RUNTIME_META.elixir.available, ...elixirRes },
  };
}

/* --------------------------------------------------------------------------
   Live Execution: Grammar
   -------------------------------------------------------------------------- */
async function handleGrammarRun(body) {
  const prologInfo = inspectSolverFile(PROLOG_DIR, 'grammar', '.pl');
  const elixirInfo = inspectSolverFile(ELIXIR_DIR, 'grammar', '.exs');
  const prologRunner = path.join(RUNNERS_DIR, 'grammar_runner.pl');

  let mode = 'file';
  let fileName = null;
  let fullPath = null;
  let sentence = null;

  if (typeof body.sentence === 'string') {
    mode = 'sentence';
    sentence = body.sentence.trim();
    if (!sentence) {
      throw Object.assign(new Error('Sentence cannot be empty'), { statusCode: 400 });
    }
  } else if (typeof body.file === 'string') {
    if (!safeTxtFileName(body.file)) {
      throw Object.assign(new Error('Invalid grammar input file name'), { statusCode: 400 });
    }
    fileName = body.file;
    fullPath = path.join(INPUTS_DIR, 'grammar', fileName);
    if (!fs.existsSync(fullPath)) {
      throw Object.assign(new Error(`File not found: inputs/grammar/${fileName}`), { statusCode: 404 });
    }
  } else {
    throw Object.assign(new Error('Request must include either "file" or "sentence"'), { statusCode: 400 });
  }

  const prologPromise =
    prologInfo.implemented && RUNTIME_META.prolog.available
      ? runSwipl(['-q', '-s', prologRunner, '-g', 'viewer_run', '-t', 'halt'], {
          env: {
            VIEWER_MODE: mode,
            ...(fullPath ? { VIEWER_FILE_PATH: fullPath } : {}),
          },
          stdin: mode === 'sentence' ? `${sentence}\n` : null,
        }).then((r) => {
          const parsed = parseJsonStdout(r, 'Prolog');
          return {
            implemented: true,
            available: true,
            status: parsed.ok ? `${parsed.validCount}/${parsed.total} Valid` : 'Error',
            ...parsed,
            output: parsed.output || parsed.error || '',
          };
        })
      : Promise.resolve({
          implemented: prologInfo.implemented,
          available: RUNTIME_META.prolog.available,
          ok: false,
          status: prologInfo.implemented ? 'No Runtime' : 'Pending',
          output: prologInfo.implemented ? 'SWI-Prolog not found' : 'prolog/grammar/grammar.pl is empty',
          results: [],
          total: 0,
          validCount: 0,
          invalidCount: 0,
          timeMs: null,
        });

  const elixirRunner = path.join(RUNNERS_DIR, 'grammar_runner.exs');

  const elixirPromise =
    elixirInfo.implemented && RUNTIME_META.elixir.available
      ? runElixir([elixirRunner], {
          env: {
            VIEWER_MODE: mode,
            ...(fullPath ? { VIEWER_FILE_PATH: fullPath } : {}),
          },
          stdin: mode === 'sentence' ? `${sentence}\n` : null,
        }).then((r) => {
          const parsed = parseJsonStdout(r, 'Elixir');
          return {
            implemented: true,
            available: true,
            status: parsed.ok ? `${parsed.validCount}/${parsed.total} Valid` : 'Error',
            ...parsed,
            output: parsed.output || parsed.error || '',
          };
        })
      : Promise.resolve({
          implemented: elixirInfo.implemented,
          available: RUNTIME_META.elixir.available,
          ok: false,
          status: elixirInfo.implemented ? 'No Runtime' : 'Pending',
          output: elixirInfo.implemented ? 'Elixir not found' : 'elixir/grammar/grammar.exs is empty',
          results: [],
          total: 0,
          validCount: 0,
          invalidCount: 0,
          timeMs: null,
        });

  const [prolog, elixir] = await Promise.all([prologPromise, elixirPromise]);

  return {
    mode,
    file: fileName,
    sentence,
    prolog,
    elixir,
  };
}

async function handleGrammarLexicon() {
  const prologInfo = inspectSolverFile(PROLOG_DIR, 'grammar', '.pl');
  const elixirInfo = inspectSolverFile(ELIXIR_DIR, 'grammar', '.exs');
  const prologRunner = path.join(RUNNERS_DIR, 'grammar_runner.pl');
  const elixirRunner = path.join(RUNNERS_DIR, 'grammar_runner.exs');

  if (prologInfo.implemented && RUNTIME_META.prolog.available) {
    const res = await runSwipl(['-q', '-s', prologRunner, '-g', 'viewer_run', '-t', 'halt'], {
      env: { VIEWER_MODE: 'lexicon' },
    });
    const parsed = parseJsonStdout(res, 'Prolog');
    if (parsed.ok && parsed.lexicon) {
      return { ok: true, source: 'prolog', lexicon: parsed.lexicon };
    }
  }

  if (elixirInfo.implemented && RUNTIME_META.elixir.available) {
    const res = await runElixir([elixirRunner], {
      env: { VIEWER_MODE: 'lexicon' },
    });
    const parsed = parseJsonStdout(res, 'Elixir');
    if (parsed.ok && parsed.lexicon) {
      return { ok: true, source: 'elixir', lexicon: parsed.lexicon };
    }
  }

  return { ok: false, source: null, lexicon: null };
}

/* --------------------------------------------------------------------------
   Live Execution: Mystery Solver (Dedicated Runners)
   -------------------------------------------------------------------------- */
async function handleMysteryRun(body) {
  const prologInfo = inspectSolverFile(PROLOG_DIR, 'mystery', '.pl');
  const elixirInfo = inspectSolverFile(ELIXIR_DIR, 'mystery', '.exs');
  const prologRunner = path.join(RUNNERS_DIR, 'mystery_runner.pl');
  const elixirRunner = path.join(RUNNERS_DIR, 'mystery_runner.exs');

  let mode = 'file';
  let fileName = null;
  let fullPath = null;
  let content = null;

  if (typeof body.content === 'string') {
    mode = 'custom';
    content = body.content;
    if (!content.trim()) {
      throw Object.assign(new Error('Case text cannot be empty'), { statusCode: 400 });
    }
  } else if (typeof body.file === 'string') {
    if (!safeTxtFileName(body.file)) {
      throw Object.assign(new Error('Invalid mystery input file name'), { statusCode: 400 });
    }
    fileName = body.file;
    fullPath = path.join(INPUTS_DIR, 'mystery', fileName);
    if (!fs.existsSync(fullPath)) {
      throw Object.assign(new Error(`File not found: inputs/mystery/${fileName}`), { statusCode: 404 });
    }
  } else {
    throw Object.assign(new Error('Request must include either "file" or "content"'), { statusCode: 400 });
  }

  const sharedEnv = {
    VIEWER_MODE: mode,
    ...(fullPath ? { VIEWER_FILE_PATH: fullPath } : {}),
  };
  const stdinPayload = mode === 'custom' ? content : null;

  const prologPromise =
    prologInfo.implemented && RUNTIME_META.prolog.available
      ? runSwipl(['-q', '-s', prologRunner, '-g', 'viewer_run', '-t', 'halt'], {
          env: sharedEnv,
          stdin: stdinPayload,
        }).then((r) => {
          const parsed = parseJsonStdout(r, 'Prolog');
          return {
            implemented: true,
            available: true,
            ...parsed,
            output: parsed.line || parsed.output || parsed.error || '',
          };
        })
      : Promise.resolve({
          implemented: prologInfo.implemented,
          available: RUNTIME_META.prolog.available,
          ok: false,
          status: prologInfo.implemented ? 'No Runtime' : 'Pending',
          culprit: null,
          culpritField: '-',
          details: prologInfo.implemented ? 'SWI-Prolog not found' : 'prolog/mystery/mystery.pl is empty',
          line: '',
          assignments: [],
          parsed: null,
          timeMs: null,
          output: prologInfo.implemented ? 'SWI-Prolog not found' : 'prolog/mystery/mystery.pl is empty',
        });

  const elixirPromise =
    elixirInfo.implemented && RUNTIME_META.elixir.available
      ? runElixir([elixirRunner], {
          env: sharedEnv,
          stdin: stdinPayload,
        }).then((r) => {
          const parsed = parseJsonStdout(r, 'Elixir');
          return {
            implemented: true,
            available: true,
            ...parsed,
            output: parsed.line || parsed.output || parsed.error || '',
          };
        })
      : Promise.resolve({
          implemented: elixirInfo.implemented,
          available: RUNTIME_META.elixir.available,
          ok: false,
          status: elixirInfo.implemented ? 'No Runtime' : 'Pending',
          culprit: null,
          culpritField: '-',
          details: elixirInfo.implemented ? 'Elixir not found' : 'elixir/mystery/mystery.exs is empty',
          line: '',
          assignments: [],
          parsed: null,
          timeMs: null,
          output: elixirInfo.implemented ? 'Elixir not found' : 'elixir/mystery/mystery.exs is empty',
        });

  const [prolog, elixir] = await Promise.all([prologPromise, elixirPromise]);

  return {
    mode,
    file: fileName,
    prolog,
    elixir,
  };
}

/* --------------------------------------------------------------------------
   Live Execution: Generic Problem Runner
   -------------------------------------------------------------------------- */
function extractGenericTiming(rawStdout, wallTimeMs) {
  const lines = rawStdout.split(/\r?\n/);
  let internalMs = null;
  const kept = [];

  for (const line of lines) {
    const marker = line.match(/^\s*VIEWER_TIME_MS\s*[:=]\s*([\d.]+)\s*$/i);
    if (marker) {
      const n = parseFloat(marker[1]);
      if (Number.isFinite(n)) internalMs = n;
      continue;
    }
    kept.push(line);
  }

  const cleanStdout = kept.join('\n').trim();
  if (internalMs === null) {
    const elapsedMatch = cleanStdout.match(/\b(?:elapsed|solve\s*time|time)\s*[:=]\s*([\d.]+)\s*ms\b/i);
    if (elapsedMatch) {
      const n = parseFloat(elapsedMatch[1]);
      if (Number.isFinite(n)) internalMs = n;
    }
  }

  return {
    timeMs: internalMs !== null ? internalMs : wallTimeMs,
    wallTimeMs,
    timingKind: internalMs !== null ? 'internal' : 'process',
    cleanStdout,
  };
}

async function handleGenericProblemRun(body) {
  const problem = body.problem;
  if (!safeSubdirName(problem)) {
    throw Object.assign(new Error('Invalid problem folder name'), { statusCode: 400 });
  }

  let fileName = null;
  let fullPath = null;
  let content = '';

  if (typeof body.file === 'string') {
    if (!safeTxtFileName(body.file)) {
      throw Object.assign(new Error('Invalid input file name'), { statusCode: 400 });
    }
    fileName = body.file;
    fullPath = path.join(INPUTS_DIR, problem, fileName);
    if (!fs.existsSync(fullPath)) {
      throw Object.assign(new Error(`File not found: inputs/${problem}/${fileName}`), { statusCode: 404 });
    }
    content = fs.readFileSync(fullPath, 'utf8');
  }

  const prologInfo = inspectSolverFile(PROLOG_DIR, problem, '.pl');
  const elixirInfo = inspectSolverFile(ELIXIR_DIR, problem, '.exs');

  const prologPromise =
    prologInfo.implemented && RUNTIME_META.prolog.available
      ? (async () => {
          const scriptPath = path.join(PROLOG_DIR, problem, prologInfo.file);
          const args = ['-q', scriptPath];
          if (fullPath) args.push(fullPath);
          const res = await runSwipl(args, {});
          const timing = extractGenericTiming(res.stdout, res.elapsedMs);
          return {
            implemented: true,
            available: true,
            ok: res.code === 0 && !res.timedOut,
            status: res.timedOut ? 'Timeout' : res.code === 0 ? 'OK' : 'Error',
            timeMs: timing.timeMs,
            wallTimeMs: timing.wallTimeMs,
            timingKind: timing.timingKind,
            stdout: timing.cleanStdout,
            stderr: res.stderr.trim(),
          };
        })()
      : Promise.resolve({
          implemented: prologInfo.implemented,
          available: RUNTIME_META.prolog.available,
          ok: false,
          status: prologInfo.implemented ? 'No Runtime' : 'Pending',
          timeMs: null,
          wallTimeMs: null,
          timingKind: null,
          stdout: '',
          stderr: prologInfo.implemented
            ? 'SWI-Prolog runtime not found'
            : `prolog/${problem}/${prologInfo.file || `${problem}.pl`} is empty`,
        });

  const elixirPromise =
    elixirInfo.implemented && RUNTIME_META.elixir.available
      ? (async () => {
          const scriptPath = path.join(ELIXIR_DIR, problem, elixirInfo.file);
          const args = [scriptPath];
          if (fullPath) args.push(fullPath);
          const res = await runElixir(args, {});
          const timing = extractGenericTiming(res.stdout, res.elapsedMs);
          return {
            implemented: true,
            available: true,
            ok: res.code === 0 && !res.timedOut,
            status: res.timedOut ? 'Timeout' : res.code === 0 ? 'OK' : 'Error',
            timeMs: timing.timeMs,
            wallTimeMs: timing.wallTimeMs,
            timingKind: timing.timingKind,
            stdout: timing.cleanStdout,
            stderr: res.stderr.trim(),
          };
        })()
      : Promise.resolve({
          implemented: elixirInfo.implemented,
          available: RUNTIME_META.elixir.available,
          ok: false,
          status: elixirInfo.implemented ? 'No Runtime' : 'Pending',
          timeMs: null,
          wallTimeMs: null,
          timingKind: null,
          stdout: '',
          stderr: elixirInfo.implemented
            ? 'Elixir runtime not found'
            : `elixir/${problem}/${elixirInfo.file || `${problem}.exs`} is empty`,
        });

  const [prolog, elixir] = await Promise.all([prologPromise, elixirPromise]);

  return {
    problem,
    file: fileName,
    content,
    prolog,
    elixir,
  };
}

/* --------------------------------------------------------------------------
   Real-Time File Watcher (SSE Push to Browser)
   -------------------------------------------------------------------------- */
const sseClients = new Set();
let watchDebounceTimer = null;

function broadcastProjectChange(reason) {
  if (watchDebounceTimer) clearTimeout(watchDebounceTimer);
  watchDebounceTimer = setTimeout(() => {
    const payload = JSON.stringify({ event: 'project_changed', reason, ts: Date.now() });
    for (const res of sseClients) {
      try {
        res.write(`data: ${payload}\n\n`);
      } catch (_) {
        sseClients.delete(res);
      }
    }
  }, 180);
}

function startWatchers() {
  for (const dir of [INPUTS_DIR, PROLOG_DIR, ELIXIR_DIR]) {
    if (!fs.existsSync(dir)) continue;
    try {
      const watcher = fs.watch(dir, { recursive: true }, (_eventType, filename) => {
        broadcastProjectChange(`${path.basename(dir)}/${filename || ''}`);
      });
      watcher.on('error', () => {});
    } catch (_) {
      // Fallback: client can always click Refresh button
    }
  }
}

/* --------------------------------------------------------------------------
   HTTP Utilities & Request Router
   -------------------------------------------------------------------------- */
function sendJson(res, statusCode, data) {
  const payload = JSON.stringify(data);
  res.writeHead(statusCode, {
    'Content-Type': 'application/json; charset=utf-8',
    'Cache-Control': 'no-store',
  });
  res.end(payload);
}

function readJsonBody(req) {
  return new Promise((resolve, reject) => {
    let total = 0;
    const chunks = [];
    req.on('data', (chunk) => {
      total += chunk.length;
      if (total > MAX_BODY_BYTES) {
        reject(Object.assign(new Error('Request payload too large'), { statusCode: 413 }));
        req.destroy();
        return;
      }
      chunks.push(chunk);
    });
    req.on('end', () => {
      const raw = Buffer.concat(chunks).toString('utf8').trim();
      if (!raw) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch (_) {
        reject(Object.assign(new Error('Invalid JSON body'), { statusCode: 400 }));
      }
    });
    req.on('error', reject);
  });
}

function serveStaticFile(reqPath, res) {
  const normalized = reqPath === '/' ? '/index.html' : reqPath;
  const rel = path.normalize(normalized).replace(/^([/\\])+/, '');
  if (rel.startsWith('..') || rel.startsWith('runners') || rel === 'server.js' || rel === 'package.json') {
    res.writeHead(403, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('Forbidden');
    return;
  }

  const fullPath = path.join(VIEWER_DIR, rel);
  if (!fullPath.startsWith(VIEWER_DIR) || !fs.existsSync(fullPath) || !fs.statSync(fullPath).isFile()) {
    res.writeHead(404, { 'Content-Type': 'text/plain; charset=utf-8' });
    res.end('Not found');
    return;
  }

  const ext = path.extname(fullPath).toLowerCase();
  res.writeHead(200, {
    'Content-Type': MIME_TYPES[ext] || 'application/octet-stream',
    'Cache-Control': 'no-cache',
  });
  fs.createReadStream(fullPath).pipe(res);
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, `http://${HOST}:${PORT}`);
  const pathname = url.pathname;

  try {
    if (req.method === 'GET' && pathname === '/api/project') {
      if (url.searchParams.get('refreshRuntimes') === '1') {
        await detectRuntimeVersions();
      }
      return sendJson(res, 200, scanProject());
    }

    if (req.method === 'GET' && pathname === '/api/events') {
      res.writeHead(200, {
        'Content-Type': 'text/event-stream',
        'Cache-Control': 'no-cache',
        Connection: 'keep-alive',
      });
      res.write(`data: ${JSON.stringify({ event: 'connected', ts: Date.now() })}\n\n`);
      sseClients.add(res);
      req.on('close', () => sseClients.delete(res));
      return;
    }

    if (req.method === 'POST' && pathname === '/api/sudoku/solve') {
      const body = await readJsonBody(req);
      const result = await handleSudokuSolve(body);
      return sendJson(res, 200, result);
    }

    if (req.method === 'GET' && pathname === '/api/grammar/lexicon') {
      const result = await handleGrammarLexicon();
      return sendJson(res, 200, result);
    }

    if (req.method === 'POST' && pathname === '/api/grammar/run') {
      const body = await readJsonBody(req);
      const result = await handleGrammarRun(body);
      return sendJson(res, 200, result);
    }

    if (req.method === 'POST' && pathname === '/api/mystery/run') {
      const body = await readJsonBody(req);
      const result = await handleMysteryRun(body);
      return sendJson(res, 200, result);
    }

    if (req.method === 'POST' && pathname === '/api/problem/run') {
      const body = await readJsonBody(req);
      const result = await handleGenericProblemRun(body);
      return sendJson(res, 200, result);
    }

    if (req.method === 'GET') {
      return serveStaticFile(pathname, res);
    }

    sendJson(res, 405, { error: 'Method not allowed' });
  } catch (err) {
    const code = err.statusCode || 500;
    sendJson(res, code, { error: err.message || 'Internal server error' });
  }
});

async function start() {
  await detectRuntimeVersions();
  startWatchers();

  server.listen(PORT, HOST, () => {
    const summary = scanProject();
    console.log('');
    console.log('==================================================================');
    console.log('  Prolog vs. Elixir — Dynamic Live Showcase Server');
    console.log('==================================================================');
    console.log(`  URL      : http://${HOST}:${PORT}`);
    console.log(`  Prolog   : ${RUNTIME_META.prolog.available ? `SWI-Prolog ${RUNTIME_META.prolog.version}` : 'NOT FOUND'}`);
    console.log(`  Elixir   : ${RUNTIME_META.elixir.available ? `Elixir ${RUNTIME_META.elixir.version}` : 'NOT FOUND'}`);
    console.log('  Problems :');
    for (const p of summary.problems) {
      console.log(`    - [${p.badge}] ${p.name.padEnd(10)} ${p.statusLabel.padEnd(14)} (${p.cardMetaCount}) | prolog:${p.prolog.implemented ? 'yes' : 'no'} elixir:${p.elixir.implemented ? 'yes' : 'no'}`);
    }
    console.log('==================================================================');
    console.log('  Watching inputs/, prolog/, and elixir/ for live changes...');
    console.log('  Press Ctrl+C to stop.');
    console.log('');
  });
}

start();
