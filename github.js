const GitHub = {
  cfg() {
    return {
      owner: localStorage.getItem("sh_owner") || "",
      repo: localStorage.getItem("sh_repo") || "",
      branch: localStorage.getItem("sh_branch") || "main",
      token: localStorage.getItem("sh_token") || "",
      pagesBase: localStorage.getItem("sh_pages") || ""
    };
  },

  save(cfg) {
    localStorage.setItem("sh_owner", cfg.owner.trim());
    localStorage.setItem("sh_repo", cfg.repo.trim());
    localStorage.setItem("sh_branch", (cfg.branch || "main").trim());
    localStorage.setItem("sh_token", cfg.token.trim());
    localStorage.setItem("sh_pages", cfg.pagesBase.trim());
  },

  configured() {
    const c = this.cfg();
    return Boolean(c.owner && c.repo && c.token);
  },

  async request(path, options = {}) {
    const c = this.cfg();

    const res = await fetch(`https://api.github.com${path}`, {
      ...options,
      headers: {
        Accept: "application/vnd.github+json",
        Authorization: `Bearer ${c.token}`,
        "X-GitHub-Api-Version": "2022-11-28",
        ...(options.headers || {})
      }
    });

    const text = await res.text();
    let data = null;

    try {
      data = text ? JSON.parse(text) : null;
    } catch {
      data = { raw: text };
    }

    if (!res.ok) {
      const msg = data && data.message
        ? data.message
        : `HTTP ${res.status}`;

      throw new Error(msg);
    }

    return data;
  },

  pagesUrl(slug) {
    const c = this.cfg();
    const base = c.pagesBase.replace(/\/$/, "");

    if (base) {
      return `${base}/scripts/${slug}.lua`;
    }

    return `https://${c.owner}.github.io/${c.repo}/scripts/${slug}.lua`;
  },

  rawUrl(slug) {
    const c = this.cfg();

    return `https://raw.githubusercontent.com/${c.owner}/${c.repo}/${c.branch}/scripts/${slug}.lua`;
  },

  async listScripts() {
    const c = this.cfg();

    try {
      const data = await this.request(
        `/repos/${encodeURIComponent(c.owner)}/${encodeURIComponent(c.repo)}/contents/scripts?ref=${encodeURIComponent(c.branch)}`
      );

      if (!Array.isArray(data)) return [];

      return data
        .filter(file =>
          file.type === "file" &&
          file.name.toLowerCase().endsWith(".lua")
        )
        .map(file => ({
          name: file.name,
          slug: file.name.replace(/\.lua$/i, ""),
          path: file.path,
          sha: file.sha,
          url: file.html_url
        }))
        .sort((a, b) => a.slug.localeCompare(b.slug));
    } catch (err) {
      if (String(err.message).toLowerCase().includes("not found")) {
        return [];
      }

      throw err;
    }
  },

  async getFile(path) {
    const c = this.cfg();
    const safePath = path.split("/").map(encodeURIComponent).join("/");

    const data = await this.request(
      `/repos/${encodeURIComponent(c.owner)}/${encodeURIComponent(c.repo)}/contents/${safePath}?ref=${encodeURIComponent(c.branch)}`
    );

    let content = data.content || "";

    if (data.encoding === "base64") {
      const binary = atob(content.replace(/\n/g, ""));
      const bytes = Uint8Array.from(binary, char => char.charCodeAt(0));
      content = new TextDecoder("utf-8").decode(bytes);
    }

    return {
      sha: data.sha,
      content,
      path: data.path,
      name: data.name
    };
  },

  async putFile(path, content, message, sha) {
    const c = this.cfg();
    const safePath = path.split("/").map(encodeURIComponent).join("/");

    const body = {
      message,
      content: btoa(
        Array.from(
          new TextEncoder().encode(content),
          byte => String.fromCharCode(byte)
        ).join("")
      ),
      branch: c.branch
    };

    if (sha) {
      body.sha = sha;
    }

    return this.request(
      `/repos/${encodeURIComponent(c.owner)}/${encodeURIComponent(c.repo)}/contents/${safePath}`,
      {
        method: "PUT",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify(body)
      }
    );
  },

  async deleteFile(path, sha, message) {
    const c = this.cfg();
    const safePath = path.split("/").map(encodeURIComponent).join("/");

    return this.request(
      `/repos/${encodeURIComponent(c.owner)}/${encodeURIComponent(c.repo)}/contents/${safePath}`,
      {
        method: "DELETE",
        headers: {
          "Content-Type": "application/json"
        },
        body: JSON.stringify({
          message,
          sha,
          branch: c.branch
        })
      }
    );
  }
};
