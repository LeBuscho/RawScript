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

const SUPABASE_URL = "https://kkuoosntuxrjgfonczvj.supabase.co";
const SUPABASE_KEY = "sb_publishable_cibbBBJx5utnjqpZSOXAjg_f9zjvfxG";

const state = {
  scripts: [],
  current: null,
  editor: null,
  bridge: null,
  bridgeClient: "Nicht verbunden",
  supabase: null,
  realtimeChannel: null
};

function $(id) {
  return document.getElementById(id);
}

function setStatus(msg, kind) {
  const el = $("status");
  if (!el) return;
  el.textContent = msg || "";
  el.className = "status" + (kind ? " " + kind : "");
}

function setElementStatus(id, msg, kind) {
  const el = $(id);
  if (!el) return;
  el.textContent = msg || "";
  if (kind) el.className = "status " + kind;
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
  refreshHub();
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

function createScriptButton(item, container, selected) {
  const btn = document.createElement("button");
  btn.className = "script-item" + (selected ? " active" : "");

  const strong = document.createElement("strong");
  strong.textContent = item.slug;

  const span = document.createElement("span");
  span.textContent = item.name;

  btn.append(strong, span);
  btn.onclick = () => openScript(item);
  container.appendChild(btn);
}

async function refreshList() {
  const list = $("script-list");
  if (!list) return;

  if (!GitHub.configured()) {
    list.innerHTML = `<div class="empty">Verbinde zuerst dein GitHub-Repository über „Einstellungen“. Danach erscheinen hier alle Dateien aus /scripts.</div>`;
    return;
  }

  list.innerHTML = `<div class="empty">Lade Scripts…</div>`;

  try {
    state.scripts = await GitHub.listScripts();

    if (!state.scripts.length) {
      list.innerHTML = `<div class="empty">Noch keine Scripts im Ordner /scripts. Erstelle oben dein erstes Script.</div>`;
      refreshHub();
      return;
    }

    list.innerHTML = "";
    state.scripts.forEach(item => {
      createScriptButton(
        item,
        list,
        state.current && state.current.slug === item.slug
      );
    });

    refreshHub();
  } catch (err) {
    list.innerHTML = `<div class="empty">Konnte Scripts nicht laden: ${err.message}</div>`;
    setStatus(err.message, "err");
  }
}

async function openScript(item) {
  try {
    setStatus("Lade Script…");
    const file = await GitHub.getFile(item.path);

    state.current = { ...item, sha: file.sha };
    $("title").value = item.slug.replace(/-/g, " ");
    state.editor.setValue(file.content || "");

    showResult(item.slug);
    setStatus("Script geladen.", "ok");

    refreshList();
    refreshHub();
  } catch (err) {
    setStatus(err.message, "err");
  }
}

function newScript() {
  state.current = null;
  $("title").value = "";
  state.editor.setValue("-- Dein Lua-Script\nprint(\"Hello\")\n");
  $("result").classList.remove("show");
  setStatus("Neues Script.");
  refreshList();
  refreshHub();
}

async function saveScript() {
  if (!GitHub.configured()) {
    setStatus("Bitte zuerst GitHub-Einstellungen ausfüllen.", "err");
    $("settings-modal").classList.add("open");
    return;
  }

  const title = $("title").value.trim();
  const code = state.editor.getValue();

  if (!title) return setStatus("Bitte einen Titel angeben.", "err");
  if (!code.trim()) return setStatus("Bitte Lua-Code einfügen.", "err");

  const slug = slugify(title);
  if (!slug) return setStatus("Titel ergibt keinen gültigen Dateinamen.", "err");

  const path = `scripts/${slug}.lua`;
  $("save-btn").disabled = true;
  setStatus("Speichere auf GitHub…");

  try {
    let sha = state.current && state.current.path === path
      ? state.current.sha
      : null;

    if (!sha) {
      const existing = state.scripts.find(item => item.slug === slug);
      if (existing) {
        const file = await GitHub.getFile(existing.path);
        sha = file.sha;
      }
    }

    const msg = sha ? `Update script ${slug}` : `Create script ${slug}`;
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
  if (!state.current) return setStatus("Kein Script ausgewählt.", "err");

  if (!confirm(`„${state.current.slug}.lua“ wirklich löschen?`)) return;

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

function showTab(tab) {
  document.querySelectorAll("[data-tab]").forEach(button => {
    button.classList.toggle("active", button.dataset.tab === tab);
  });

  ["editor", "hub", "bridge"].forEach(name => {
    const panel = $(`${name}-tab`);
    if (panel) panel.hidden = name !== tab;
  });

  if (tab === "hub") refreshHub();
}

function getSelectedScriptCode() {
  return state.editor ? state.editor.getValue() : "";
}

async function refreshHub() {
  const list = $("hub-list");
  if (!list) return;

  if (!GitHub.configured()) {
    list.innerHTML = `<div class="empty">Verbinde zuerst dein GitHub-Repository in den Einstellungen.</div>`;
    return;
  }

  try {
    if (!state.scripts.length) {
      state.scripts = await GitHub.listScripts();
    }

    const search = ($("hub-search")?.value || "").toLowerCase();
    const filtered = state.scripts.filter(item =>
      `${item.slug} ${item.name}`.toLowerCase().includes(search)
    );

    $("hub-count").textContent = `${filtered.length} Scripts`;
    list.innerHTML = "";

    if (!filtered.length) {
      list.innerHTML = `<div class="empty">Keine passenden Scripts gefunden.</div>`;
      return;
    }

    filtered.forEach(item => {
      createScriptButton(
        item,
        list,
        state.current && state.current.slug === item.slug
      );
    });

    updateHubDetails();
  } catch (err) {
    list.innerHTML = `<div class="empty">Scripts konnten nicht geladen werden: ${err.message}</div>`;
  }
}

function updateHubDetails() {
  const details = $("hub-details");
  if (!state.current) {
    if (details) details.hidden = true;
    if ($("hub-selected-title")) $("hub-selected-title").textContent = "Kein Script ausgewählt";
    if ($("hub-selected-file")) $("hub-selected-file").textContent = "";
    if ($("hub-code")) $("hub-code").value = "";
    return;
  }

  if (details) details.hidden = false;
  $("hub-selected-title").textContent = state.current.slug;
  $("hub-selected-file").textContent = state.current.name;
  $("hub-code").value = getSelectedScriptCode();
}

async function executeHubScript() {
  if (!state.supabase) {
    setElementStatus("hub-status", "Verbinde zuerst Supabase im Bridge-Tab.", "err");
    return;
  }

  if (!state.current) {
    setElementStatus("hub-status", "Wähle zuerst ein Script aus.", "err");
    return;
  }

  const rawUrl = GitHub.rawUrl(state.current.slug);
  const { error } = await state.supabase
    .from("bridge_messages")
    .insert({
      client_name: "CoolStudios Website",
      message: rawUrl,
      message_type: "execute"
    });

  if (error) {
    setElementStatus("hub-status", error.message, "err");
    return;
  }

  setElementStatus("hub-status", `Execute für ${state.current.name} an Bridge gesendet.`, "ok");
}

async function connectSupabase() {
  if (!window.supabase || !window.supabase.createClient) {
    setElementStatus("bridge-status", "Supabase-Bibliothek fehlt. Bitte das Supabase-Script in index.html einbinden.", "err");
    return;
  }

  if (!SUPABASE_KEY || SUPABASE_KEY === "DEIN_SB_PUBLISHABLE_KEY") {
    setElementStatus("bridge-status", "Bitte zuerst deinen Supabase Publishable Key eintragen.", "err");
    return;
  }

  try {
    state.supabase = window.supabase.createClient(SUPABASE_URL, SUPABASE_KEY);

    if (state.realtimeChannel) {
      await state.supabase.removeChannel(state.realtimeChannel);
    }

    state.realtimeChannel = state.supabase
      .channel("bridge-messages")
      .on(
        "postgres_changes",
        {
          event: "INSERT",
          schema: "public",
          table: "bridge_messages"
        },
        payload => {
          const row = payload.new;
          $("bridge-message-preview").value =
            `${row.client_name}: ${row.message}`.slice(0, 1000);

          if (row.message_type === "status") {
            state.bridgeClient = row.client_name;
            $("bridge-client-name").value = row.client_name;
          }
        }
      )
      .subscribe(status => {
        if (status === "SUBSCRIBED") {
          $("bridge-indicator").classList.add("online");
          $("bridge-indicator").textContent = "Supabase verbunden";
          $("bridge-status-title").textContent = "Realtime verbunden";
          $("bridge-status-text").textContent = SUPABASE_URL;
          $("bridge-status-badge").textContent = "Online";
          setElementStatus("bridge-status", "Supabase Realtime ist verbunden.", "ok");
        } else if (status === "CHANNEL_ERROR" || status === "TIMED_OUT") {
          setElementStatus("bridge-status", "Supabase Realtime-Verbindung fehlgeschlagen.", "err");
        }
      });
  } catch (err) {
    setElementStatus("bridge-status", err.message, "err");
  }
}

async function disconnectBridge() {
  if (state.realtimeChannel && state.supabase) {
    await state.supabase.removeChannel(state.realtimeChannel);
    state.realtimeChannel = null;
  }

  if (state.bridge) {
    state.bridge.close();
    state.bridge = null;
  }

  $("bridge-indicator").classList.remove("online");
  $("bridge-indicator").textContent = "Nicht verbunden";
  $("bridge-status-title").textContent = "Getrennt";
  $("bridge-status-text").textContent = "Keine aktive Verbindung";
  $("bridge-status-badge").textContent = "Offline";
  $("bridge-client-name").value = "";
  setElementStatus("bridge-status", "Verbindung getrennt.");
}

async function sendBridgePreview() {
  if (!state.supabase) {
    setElementStatus("hub-status", "Verbinde zuerst Supabase im Bridge-Tab.", "err");
    return;
  }

  if (!state.current) {
    setElementStatus("hub-status", "Wähle zuerst ein Script aus.", "err");
    return;
  }

  const { error } = await state.supabase
    .from("bridge_messages")
    .insert({
      client_name: "CoolStudios Website",
      message: `Vorschau angefordert: ${state.current.name}`,
      message_type: "preview"
    });

  if (error) {
    setElementStatus("hub-status", error.message, "err");
    return;
  }

  setElementStatus("hub-status", "Script-Vorschau-Anfrage wurde über Supabase gesendet.", "ok");
}

window.addEventListener("DOMContentLoaded", () => {
  state.editor = CodeMirror.fromTextArea($("code"), {
    mode: "lua",
    theme: "material-darker",
    lineNumbers: true,
    indentUnit: 2,
    tabSize: 2,
    lineWrapping: true,
    matchBrackets: true,
    autoCloseBrackets: true,
    extraKeys: {
      "Tab": cm => cm.replaceSelection("  ", "end"),
      "Ctrl-S": () => saveScript(),
      "Cmd-S": () => saveScript()
    }
  });

  $("save-btn").onclick = saveScript;
  $("new-btn").onclick = newScript;
  $("delete-btn").onclick = deleteScript;

  $("settings-btn").onclick = () => {
    loadSettingsForm();
    $("settings-modal").classList.add("open");
  };

  $("settings-save").onclick = saveSettings;
  $("settings-close").onclick = () => $("settings-modal").classList.remove("open");
  $("refresh-btn").onclick = refreshList;

  $("title").addEventListener("input", () => {
    const slug = slugify($("title").value);
    $("slug-preview").textContent = slug ? `${slug}.lua` : "titel.lua";
  });

  document.querySelectorAll("[data-tab]").forEach(button => {
    button.addEventListener("click", () => showTab(button.dataset.tab));
  });

  if ($("hub-search")) {
    $("hub-search").addEventListener("input", refreshHub);
  }

  if ($("hub-refresh-btn")) {
    $("hub-refresh-btn").onclick = async () => {
      state.scripts = [];
      await refreshList();
      await refreshHub();
    };
  }

  if ($("hub-copy-load-btn")) {
    $("hub-copy-load-btn").onclick = () => {
      if (state.current) copyText(`loadstring(game:HttpGet("${GitHub.rawUrl(state.current.slug)}"))()`);
    };
  }

  if ($("hub-copy-raw-btn")) {
    $("hub-copy-raw-btn").onclick = () => {
      if (state.current) copyText(GitHub.rawUrl(state.current.slug));
    };
  }

  if ($("hub-edit-btn")) {
    $("hub-edit-btn").onclick = () => showTab("editor");
  }

  if ($("hub-delete-btn")) {
    $("hub-delete-btn").onclick = deleteScript;
  }

  if ($("hub-run-btn")) {
    $("hub-run-btn").onclick = executeHubScript;
  }

  if ($("hub-execute-btn")) {
    $("hub-execute-btn").onclick = sendBridgePreview;
  }

  if ($("bridge-connect-btn")) {
    $("bridge-connect-btn").onclick = connectSupabase;
  }

  if ($("bridge-disconnect-btn")) {
    $("bridge-disconnect-btn").onclick = disconnectBridge;
  }

  loadSettingsForm();

  if (GitHub.configured()) {
    refreshList();
  } else {
    $("script-list").innerHTML = `<div class="empty">Öffne die Einstellungen und verbinde dein GitHub-Repository, damit Scripts gespeichert und als Raw-Dateien ausgeliefert werden können.</div>`;
  }

  updateHubDetails();
});
