function slugify(title) {
  return title
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/ä/g, "ae")
    .replace(/ö/g, "oe")
    .replace(/ü/g, "ue")
    .replace(/ß/g, "ss")
    .replace(/[^a-z0-9]+/g, "-")
    .replace(/^-+|-+$/g, "")
    .slice(0, 80);
}

const state = {
  scripts: [],
  current: null,
  editor: null,
  completionBox: null,
  completions: [],
  completionIndex: 0,
  diagnostics: [],
  diagnosticTimer: null
};

const LUA_COMPLETIONS = [
  "and", "break", "do", "else", "elseif", "end", "false",
  "for", "function", "if", "in", "local", "nil", "not",
  "or", "repeat", "return", "then", "true", "until", "while",
  "assert", "collectgarbage", "error", "getmetatable", "ipairs",
  "load", "next", "pairs", "pcall", "print", "rawequal",
  "rawget", "rawlen", "rawset", "select", "setmetatable",
  "tonumber", "tostring", "type", "unpack", "xpcall",
  "wait", "task.wait", "task.spawn", "task.defer", "task.delay",
  "task.cancel", "spawn", "delay", "tick", "time", "warn",
  "game", "workspace", "script", "shared", "plugin",
  "Instance.new", "Vector3.new", "Vector2.new", "CFrame.new",
  "Color3.new", "Color3.fromRGB", "UDim2.new", "UDim2.fromScale",
  "Enum", "RaycastParams.new", "TweenInfo.new",
  "Players", "LocalPlayer", "Character", "Humanoid",
  "HumanoidRootPart", "PlayerGui", "ReplicatedStorage",
  "ServerStorage", "ServerScriptService", "StarterGui",
  "StarterPlayer", "Workspace", "Lighting", "RunService",
  "UserInputService", "TweenService", "HttpService",
  "CollectionService", "ContextActionService",
  "GetService", "WaitForChild", "FindFirstChild",
  "FindFirstChildOfClass", "FindFirstChildWhichIsA",
  "GetChildren", "GetDescendants", "GetAttribute",
  "SetAttribute", "GetPropertyChangedSignal",
  "Connect", "Once", "Wait", "Disconnect",
  "Fire", "FireServer", "FireClient", "FireAllClients",
  "InvokeServer", "InvokeClient",
  "Destroy", "Clone", "ClearAllChildren",
  "IsA", "IsDescendantOf", "GetFullName",
  "FindService", "GetPlayers", "GetPlayerFromCharacter",
  "MoveTo", "TakeDamage", "ChangeState",
  "Position", "CFrame", "Size", "Transparency",
  "Anchored", "CanCollide", "Name", "Parent",
  "Visible", "Enabled", "Text", "Value",
  "math", "string", "table", "coroutine", "os", "debug",
  "math.abs", "math.ceil", "math.floor", "math.max",
  "math.min", "math.random", "math.sqrt", "math.clamp",
  "string.format", "string.find", "string.gsub",
  "string.lower", "string.upper", "string.sub",
  "table.insert", "table.remove", "table.sort",
  "table.concat", "table.find", "table.clear",
  "typeof", "select", "unpack"
];

function $(id) {
  return document.getElementById(id);
}

function setStatus(msg, kind) {
  const el = $("status");
  if (!el) return;
  el.textContent = msg || "";
  el.className = "status" + (kind ? " " + kind : "");
}

function copyText(text) {
  navigator.clipboard.writeText(text)
    .then(() => setStatus("In die Zwischenablage kopiert.", "ok"))
    .catch(() => setStatus("Kopieren nicht möglich.", "err"));
}

function loadSettingsForm() {
  const c = GitHub.cfg();
  $("cfg-owner").value = c.owner;
  $("cfg-repo").value = c.repo;
  $("cfg-branch").value = c.branch;
  $("cfg-token").value = c.token;
  $("cfg-pages").value = c.pagesBase;
}

function saveSettings() {
  GitHub.save({
    owner: $("cfg-owner").value,
    repo: $("cfg-repo").value,
    branch: $("cfg-branch").value || "main",
    token: $("cfg-token").value,
    pagesBase: $("cfg-pages").value
  });

  $("settings-modal").classList.remove("open");
  setStatus("Einstellungen gespeichert.", "ok");
  refreshList();
}

function showResult(slug) {
  const pages = GitHub.pagesUrl(slug);
  const raw = GitHub.rawUrl(slug);
  const load = `loadstring(game:HttpGet("${raw}"))()`;

  $("url-pages").textContent = pages;
  $("url-raw").textContent = raw;
  $("url-load").textContent = load;
  $("result").classList.add("show");

  $("copy-pages").onclick = () => copyText(pages);
  $("copy-raw").onclick = () => copyText(raw);
  $("copy-load").onclick = () => copyText(load);
}

async function refreshList() {
  const list = $("script-list");

  if (!GitHub.configured()) {
    list.innerHTML = "";
    const empty = document.createElement("div");
    empty.className = "empty";
    empty.textContent = "Verbinde zuerst dein GitHub-Repository über „Einstellungen“. Danach erscheinen hier alle Dateien aus /scripts.";
    list.appendChild(empty);
    return;
  }

  list.innerHTML = `<div class="empty">Lade Scripts…</div>`;

  try {
    state.scripts = await GitHub.listScripts();

    if (!state.scripts.length) {
      list.innerHTML = `<div class="empty">Noch keine Scripts im Ordner /scripts. Erstelle oben dein erstes Script.</div>`;
      return;
    }

    list.innerHTML = "";

    state.scripts.forEach(s => {
      const btn = document.createElement("button");
      btn.className = "script-item" +
        (state.current && state.current.slug === s.slug ? " active" : "");

      const strong = document.createElement("strong");
      strong.textContent = s.slug;

      const span = document.createElement("span");
      span.textContent = s.name;

      btn.append(strong, span);
      btn.onclick = () => openScript(s);
      list.appendChild(btn);
    });
  } catch (err) {
    list.innerHTML = "";

    const empty = document.createElement("div");
    empty.className = "empty";
    empty.textContent = `Konnte Scripts nicht laden: ${err.message}`;
    list.appendChild(empty);

    setStatus(err.message, "err");
  }
}

async function openScript(item) {
  try {
    setStatus("Lade Script…");

    const file = await GitHub.getFile(item.path);

    state.current = {
      ...item,
      sha: file.sha
    };

    $("title").value = item.slug.replace(/-/g, " ");
    state.editor.setValue(file.content || "");
    state.editor.clearHistory();
    state.editor.focus();

    showResult(item.slug);
    setStatus("Script geladen.", "ok");
    refreshList();
  } catch (err) {
    setStatus(err.message, "err");
  }
}

function newScript() {
  state.current = null;
  $("title").value = "";
  state.editor.setValue('-- Dein Lua-Script\nprint("Hello")\n');
  state.editor.clearHistory();
  state.editor.focus();

  $("result").classList.remove("show");
  setStatus("Neues Script.");
  refreshList();
}

async function saveScript() {
  if (!GitHub.configured()) {
    setStatus("Bitte zuerst GitHub-Einstellungen ausfüllen.", "err");
    $("settings-modal").classList.add("open");
    return;
  }

  const title = $("title").value.trim();
  const code = state.editor.getValue();

  if (!title) {
    return setStatus("Bitte einen Titel angeben.", "err");
  }

  if (!code.trim()) {
    return setStatus("Bitte Lua-Code einfügen.", "err");
  }

  const slug = slugify(title);

  if (!slug) {
    return setStatus("Titel ergibt keinen gültigen Dateinamen.", "err");
  }

  const path = `scripts/${slug}.lua`;

  $("save-btn").disabled = true;
  setStatus("Speichere auf GitHub…");

  try {
    let sha = state.current && state.current.path === path
      ? state.current.sha
      : null;

    if (!sha) {
      const existing = state.scripts.find(s => s.slug === slug);

      if (existing) {
        const file = await GitHub.getFile(existing.path);
        sha = file.sha;
      }
    }

    const msg = sha
      ? `Update script ${slug}`
      : `Create script ${slug}`;

    const res = await GitHub.putFile(path, code, msg, sha);

    state.current = {
      slug,
      name: `${slug}.lua`,
      path,
      sha: res.content.sha
    };

    showResult(slug);
    setStatus("Script gespeichert.", "ok");
    await refreshList();
  } catch (err) {
    setStatus(err.message, "err");
  } finally {
    $("save-btn").disabled = false;
  }
}

async function deleteScript() {
  if (!state.current) {
    return setStatus("Kein Script ausgewählt.", "err");
  }

  if (!confirm(`„${state.current.slug}.lua“ wirklich löschen?`)) {
    return;
  }

  try {
    setStatus("Lösche…");

    await GitHub.deleteFile(
      state.current.path,
      state.current.sha,
      `Delete script ${state.current.slug}`
    );

    newScript();
    await refreshList();
    setStatus("Script gelöscht.", "ok");
  } catch (err) {
    setStatus(err.message, "err");
  }
}

function addEditorStyles() {
  if ($("editor-enhancements-style")) return;

  const style = document.createElement("style");
  style.id = "editor-enhancements-style";
  style.textContent = `
    .CodeMirror {
      height: 100%;
      min-height: 420px;
      font-family: Consolas, Monaco, "Courier New", monospace;
      font-size: 14px;
      line-height: 1.6;
    }

    .CodeMirror-focused .CodeMirror-selected {
      background: rgba(100, 150, 255, 0.25);
    }

    .CodeMirror-matchingbracket {
      color: #8be9fd !important;
      font-weight: bold;
      text-decoration: underline;
    }

    .editor-completion-box {
      position: absolute;
      z-index: 9999;
      display: none;
      min-width: 190px;
      max-width: 300px;
      max-height: 220px;
      overflow-y: auto;
      padding: 5px;
      border: 1px solid #444;
      border-radius: 7px;
      background: #20232b;
      color: #eee;
      box-shadow: 0 8px 24px rgba(0,0,0,.4);
      font: 13px Consolas, Monaco, monospace;
    }

    .editor-completion-item {
      display: block;
      width: 100%;
      padding: 6px 9px;
      border: 0;
      border-radius: 4px;
      background: transparent;
      color: #ddd;
      text-align: left;
      cursor: pointer;
    }

    .editor-completion-item.active,
    .editor-completion-item:hover {
      background: #39445b;
      color: #fff;
    }

    .editor-completion-type {
      float: right;
      margin-left: 12px;
      color: #8b9bb4;
      font-size: 11px;
    }
  `;

  document.head.appendChild(style);
}

function createCompletionBox() {
  const wrapper = state.editor.getWrapperElement();
  wrapper.style.position = "relative";

  const box = document.createElement("div");
  box.className = "editor-completion-box";
  wrapper.appendChild(box);

  state.completionBox = box;
}

function getCurrentWord() {
  const cursor = state.editor.getCursor();
  const line = state.editor.getLine(cursor.line);
  const before = line.slice(0, cursor.ch);
  const match = before.match(/[a-zA-Z_][a-zA-Z0-9_.]*$/);

  if (!match) return null;

  return {
    word: match[0],
    from: {
      line: cursor.line,
      ch: cursor.ch - match[0].length
    },
    to: cursor
  };
}

function getCompletions(prefix) {
  if (!prefix) return [];

  const lower = prefix.toLowerCase();

  return [...new Set(LUA_COMPLETIONS)]
    .filter(item => item.toLowerCase().startsWith(lower))
    .sort((a, b) => {
      const aExact = a.toLowerCase() === lower ? 0 : 1;
      const bExact = b.toLowerCase() === lower ? 0 : 1;
      return aExact - bExact || a.length - b.length;
    })
    .slice(0, 30);
}

function hideCompletions() {
  if (!state.completionBox) return;

  state.completionBox.style.display = "none";
  state.completions = [];
  state.completionIndex = 0;
}

function updateCompletionSelection() {
  if (!state.completionBox) return;

  const items = state.completionBox.querySelectorAll(".editor-completion-item");

  items.forEach((item, index) => {
    item.classList.toggle("active", index === state.completionIndex);

    if (index === state.completionIndex) {
      item.scrollIntoView({ block: "nearest" });
    }
  });
}

function insertCompletion(value) {
  const info = getCurrentWord();

  if (!info) return hideCompletions();

  state.editor.replaceRange(value, info.from, info.to);
  state.editor.setCursor({
    line: info.from.line,
    ch: info.from.ch + value.length
  });

  state.editor.focus();
  hideCompletions();
}

function showCompletions() {
  const info = getCurrentWord();

  if (!info || info.word.length < 2) {
    hideCompletions();
    return;
  }

  const matches = getCompletions(info.word);

  if (!matches.length) {
    hideCompletions();
    return;
  }

  state.completions = matches;
  state.completionIndex = 0;

  const box = state.completionBox;
  box.innerHTML = "";

  matches.forEach((value, index) => {
    const item = document.createElement("button");
    item.type = "button";
    item.className = "editor-completion-item" +
      (index === 0 ? " active" : "");

    const label = document.createElement("span");
    label.textContent = value;

    const type = document.createElement("span");
    type.className = "editor-completion-type";
    type.textContent = value.includes(".") ? "API" : "Lua";

    item.append(label, type);

    item.addEventListener("mousedown", event => {
      event.preventDefault();
      insertCompletion(value);
    });

    box.appendChild(item);
  });

  const cursor = state.editor.getCursor();
  const coords = state.editor.cursorCoords(cursor, "local");

  box.style.left = `${Math.max(0, coords.left)}px`;
  box.style.top = `${coords.bottom + 5}px`;
  box.style.display = "block";
}

function handleEditorKeydown(editor, event) {
  const boxVisible = state.completionBox &&
    state.completionBox.style.display === "block";

  if (boxVisible) {
    if (event.key === "ArrowDown") {
      event.preventDefault();
      state.completionIndex =
        (state.completionIndex + 1) % state.completions.length;
      updateCompletionSelection();
      return;
    }

    if (event.key === "ArrowUp") {
      event.preventDefault();
      state.completionIndex =
        (state.completionIndex - 1 + state.completions.length) %
        state.completions.length;
      updateCompletionSelection();
      return;
    }

    if (event.key === "Enter" || event.key === "Tab") {
      event.preventDefault();
      insertCompletion(state.completions[state.completionIndex]);
      return;
    }

    if (event.key === "Escape") {
      event.preventDefault();
      hideCompletions();
      return;
    }
  }

  if ((event.ctrlKey || event.metaKey) && event.key.toLowerCase() === "s") {
    event.preventDefault();
    saveScript();
    return;
  }

  if (event.ctrlKey && event.code === "Space") {
    event.preventDefault();
    showCompletions();
    return;
  }

  const pairs = {
    "(": ")",
    "[": "]",
    "{": "}",
    '"': '"',
    "'": "'"
  };

  if (pairs[event.key] && !event.ctrlKey && !event.metaKey && !event.altKey) {
    const selection = editor.getSelection();

    if (selection) {
      event.preventDefault();
      editor.replaceSelection(
        event.key + selection + pairs[event.key]
      );
      return;
    }

    event.preventDefault();

    const cursor = editor.getCursor();
    editor.replaceRange(
      event.key + pairs[event.key],
      cursor
    );

    editor.setCursor({
      line: cursor.line,
      ch: cursor.ch + 1
    });

    return;
  }

  if (event.key === "Backspace") {
    const cursor = editor.getCursor();
    const line = editor.getLine(cursor.line);
    const before = line[cursor.ch - 1];
    const after = line[cursor.ch];

    const matching = {
      "(": ")",
      "[": "]",
      "{": "}",
      '"': '"',
      "'": "'"
    };

    if (matching[before] === after) {
      event.preventDefault();

      editor.replaceRange(
        "",
        { line: cursor.line, ch: cursor.ch - 1 },
        { line: cursor.line, ch: cursor.ch + 1 }
      );

      return;
    }
  }

  if (event.key === "Escape") {
    hideCompletions();
  }
}

function runDiagnostics() {
  if (!state.editor) return;

  const code = state.editor.getValue();
  const lines = code.split("\n");
  const stack = [];
  const pairs = {
    "(": ")",
    "[": "]",
    "{": "}"
  };
  const closers = {
    ")": "(",
    "]": "[",
    "}": "{"
  };

  const diagnostics = [];
  let inString = null;
  let escaped = false;

  lines.forEach((line, lineIndex) => {
    let comment = false;

    for (let i = 0; i < line.length; i++) {
      const char = line[i];
      const next = line[i + 1];

      if (comment) break;

      if (inString) {
        if (escaped) {
          escaped = false;
          continue;
        }

        if (char === "\\") {
          escaped = true;
          continue;
        }

        if (char === inString) {
          inString = null;
        }

        continue;
      }

      if (char === "-" && next === "-") {
        comment = true;
        continue;
      }

      if (char === '"' || char === "'") {
        inString = char;
        continue;
      }

      if (pairs[char]) {
        stack.push({
          char,
          line: lineIndex,
          column: i
        });
        continue;
      }

      if (closers[char]) {
        const last = stack.pop();

        if (!last || last.char !== closers[char]) {
          diagnostics.push({
            line: lineIndex,
            column: i,
            message: `Unerwartete Klammer: ${char}`
          });
        }
      }
    }
  });

  stack.forEach(item => {
    diagnostics.push({
      line: item.line,
      column: item.column,
      message: `Nicht geschlossene Klammer: ${item.char}`
    });
  });

  if (inString) {
    diagnostics.push({
      line: Math.max(0, lines.length - 1),
      column: 0,
      message: "Möglicherweise nicht geschlossener String."
    });
  }

  state.diagnostics = diagnostics;

  const gutter = "diagnostics";

  if (state.editor.getOption("gutters").includes(gutter)) {
    state.editor.clearGutter(gutter);

    diagnostics.forEach(item => {
      const marker = document.createElement("span");
      marker.textContent = "●";
      marker.title = item.message;
      marker.style.color = "#ff6464";
      marker.style.fontSize = "10px";

      state.editor.setGutterMarker(item.line, gutter, marker);
    });
  }

  if (diagnostics.length) {
    setStatus(
      `${diagnostics.length} mögliche Syntax-Probleme gefunden.`,
      "err"
    );
  }
}

function scheduleDiagnostics() {
  clearTimeout(state.diagnosticTimer);
  state.diagnosticTimer = setTimeout(runDiagnostics, 700);
}

function setupEditor() {
  addEditorStyles();

  state.editor = CodeMirror.fromTextArea($("code"), {
    mode: "lua",
    theme: "material-darker",
    lineNumbers: true,
    indentUnit: 2,
    tabSize: 2,
    indentWithTabs: false,
    lineWrapping: true,
    matchBrackets: true,
    autoCloseBrackets: false,
    styleActiveLine: true,
    gutters: ["CodeMirror-linenumbers", "diagnostics"],
    extraKeys: {
      "Tab": editor => {
        if (editor.somethingSelected()) {
          editor.indentSelection("add");
        } else {
          editor.replaceSelection("  ", "end");
        }
      },
      "Shift-Tab": editor => editor.indentSelection("subtract"),
      "Ctrl-Space": () => showCompletions(),
      "Cmd-Space": () => showCompletions(),
      "Ctrl-S": () => saveScript(),
      "Cmd-S": () => saveScript()
    }
  });

  createCompletionBox();

  state.editor.on("keydown", handleEditorKeydown);

  state.editor.on("inputRead", (editor, change) => {
    if (!change.text || !change.text.length) return;

    const inserted = change.text.join("");

    if (/^[a-zA-Z0-9_.]+$/.test(inserted)) {
      showCompletions();
    } else {
      hideCompletions();
    }
  });

  state.editor.on("cursorActivity", () => {
    if (state.completionBox &&
        state.completionBox.style.display === "block") {
      const info = getCurrentWord();

      if (!info) {
        hideCompletions();
      }
    }
  });

  state.editor.on("change", scheduleDiagnostics);

  state.editor.on("blur", () => {
    setTimeout(() => {
      if (state.completionBox &&
          !state.completionBox.matches(":hover")) {
        hideCompletions();
      }
    }, 150);
  });

  state.editor.on("focus", () => {
    state.editor.refresh();
  });

  runDiagnostics();
}

window.addEventListener("DOMContentLoaded", () => {
  setupEditor();

  $("save-btn").onclick = saveScript;
  $("new-btn").onclick = newScript;
  $("delete-btn").onclick = deleteScript;

  $("settings-btn").onclick = () => {
    loadSettingsForm();
    $("settings-modal").classList.add("open");
  };

  $("settings-save").onclick = saveSettings;

  $("settings-close").onclick = () => {
    $("settings-modal").classList.remove("open");
  };

  $("refresh-btn").onclick = refreshList;

  $("title").addEventListener("input", () => {
    const slug = slugify($("title").value);
    $("slug-preview").textContent = slug
      ? `${slug}.lua`
      : "titel.lua";
  });

  loadSettingsForm();

  if (GitHub.configured()) {
    refreshList();
  } else {
    $("script-list").innerHTML = `
      <div class="empty">
        Öffne die Einstellungen und verbinde dein GitHub-Repository,
        damit Scripts gespeichert und als Raw-Dateien ausgeliefert
        werden können.
      </div>
    `;
  }
});
